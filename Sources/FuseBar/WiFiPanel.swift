import SwiftUI
import CoreWLAN

struct NearbyNetwork: Identifiable, Equatable {
    enum Security: String { case open, personal, system }
    let id: String
    let name: String
    let signal: Int
    let security: Security
    var connected: Bool
    var signalFraction: Double { Double(WiFiStatus.bars(forRSSI: signal)) / 3 }

    static func ordered(_ networks: [NearbyNetwork]) -> [NearbyNetwork] {
        // Merge access points only when both SSID bytes and security class agree.
        let strongest: [NearbyNetwork] = Dictionary(grouping: networks, by: \.id).values.compactMap { group in
            guard var best = group.max(by: { $0.signal < $1.signal }) else { return nil }
            best.connected = group.contains(where: \.connected)
            return best
        }
        return strongest.sorted {
            if $0.connected != $1.connected { return $0.connected }
            if $0.signal != $1.signal { return $0.signal > $1.signal }
            return $0.id < $1.id
        }
    }
}

enum WiFiScanFailure: Error {
    case interfaceUnavailable, powerOff

    static func message(for error: Error) -> String {
        switch error as? WiFiScanFailure {
        case .interfaceUnavailable: return L("无法访问系统 Wi-Fi 服务，请重新启动 FuseBar 后重试。")
        case .powerOff: return L("Wi-Fi 已关闭，请开启后重新扫描。")
        case nil:
            let error = error as NSError
            return L("扫描未完成（%@ %ld），请重试。", error.domain, error.code)
        }
    }
}

/// Accessed exclusively by the panel's serial worker queue.
private final class WiFiScanCache: @unchecked Sendable {
    var networks: [String: CWNetwork] = [:]
}

@MainActor
final class WiFiPanelStore: ObservableObject {
    @Published private(set) var networks: [NearbyNetwork] = []
    @Published private(set) var busy = false
    @Published private(set) var message = ""
    @Published private(set) var connectingID: String?
    @Published private(set) var failed = false
    private var generation = 0
    private let writePower: @Sendable (Bool) throws -> Bool

    init(preview: Bool = false, writePower: @escaping @Sendable (Bool) throws -> Bool = { enabled in
        guard let interface = CWWiFiClient.shared().interface() else { throw NSError(domain: "FuseBar.WiFi", code: 3) }
        try interface.setPower(enabled)
        return interface.powerOn() == enabled
    }) {
        self.writePower = writePower
        if preview {
            networks = [NearbyNetwork(id: "home", name: "Home Wi-Fi", signal: -48, security: .personal, connected: true),
                        NearbyNetwork(id: "studio", name: "Studio", signal: -64, security: .personal, connected: false),
                        NearbyNetwork(id: "guest", name: "Guest", signal: -78, security: .open, connected: false)]
        }
    }

    func invalidate() {
        generation += 1
        networks = []
        busy = false
        connectingID = nil
        failed = false
        message = ""
        worker.async { [cache] in cache.networks = [:] }
    }

    private let worker = DispatchQueue(label: "com.fusebar.wifi-control", qos: .userInitiated)
    // CWNetwork instances never escape this serial queue.
    private let cache = WiFiScanCache()

    nonisolated private static func security(_ network: CWNetwork) -> NearbyNetwork.Security {
        if network.supportsSecurity(.none) { return .open }
        if [.wpaPersonal, .wpaPersonalMixed, .wpa2Personal, .wpa3Personal, .wpa3Transition]
            .contains(where: { network.supportsSecurity($0) }) { return .personal }
        return .system
    }

    private func beginOperation() -> Int {
        busy = true
        generation += 1
        failed = false
        return generation
    }

    func scan(access: NetworkNameAccess) {
        guard !busy else { return }
        // Use the long-lived manager in StatusStore. A newly created manager can
        // temporarily report notDetermined even after permission was granted.
        guard access == .allowed else {
            networks = []
            message = L("请先允许定位读取网络名称，再点击扫描。不会读取设备位置。")
            return
        }
        let revision = beginOperation()
        message = L("正在扫描附近网络…")
        worker.async { [weak self] in
            guard let self else { return }
            do {
                guard let interface = CWWiFiClient.shared().interface() else { throw WiFiScanFailure.interfaceUnavailable }
                guard interface.powerOn() else { throw WiFiScanFailure.powerOff }
                let found = try interface.scanForNetworks(withName: nil, includeHidden: false)
                var rows: [NearbyNetwork] = []
                var objects: [String: CWNetwork] = [:]
                let currentSSID = interface.ssidData()
                let currentBSSID = interface.bssid()
                for network in found {
                    guard let name = network.ssid, !name.isEmpty, let data = network.ssidData else { continue }
                    let security = Self.security(network)
                    let key = data.base64EncodedString() + ":" + security.rawValue
                    let connected = currentBSSID != nil ? network.bssid == currentBSSID :
                        (data == currentSSID && network.supportsSecurity(interface.security()))
                    let row = NearbyNetwork(id: key, name: name, signal: network.rssiValue, security: security, connected: connected)
                    rows.append(row)
                    if let old = objects[key], old.rssiValue >= network.rssiValue { continue }
                    objects[key] = network
                }
                self.cache.networks = objects
                let ordered = NearbyNetwork.ordered(rows)
                Task { @MainActor in
                    guard self.generation == revision else { return }
                    self.networks = ordered
                    self.busy = false
                    self.message = ordered.isEmpty ? L("未找到可显示的网络。检查 Wi-Fi、定位服务或使用系统设置。") : ""
                }
            } catch {
                self.cache.networks = [:]
                Task { @MainActor in
                    guard self.generation == revision else { return }
                    self.networks = []
                    self.busy = false
                    self.failed = true
                    self.message = WiFiScanFailure.message(for: error)
                }
            }
        }
    }

    func connect(_ network: NearbyNetwork, password: String, access: NetworkNameAccess, completed: @escaping @MainActor (Bool) -> Void) {
        guard !busy, access == .allowed, !network.connected, network.security != .system else { return }
        let revision = beginOperation()
        connectingID = network.id
        message = L("正在连接…")
        worker.async { [weak self] in
            guard let self else { return }
            let message: String
            var connected = false
            do {
                guard let interface = CWWiFiClient.shared().interface(), interface.powerOn(),
                      let target = self.cache.networks[network.id] else { throw NSError(domain: "FuseBar.WiFi", code: 2) }
                try interface.associate(to: target, password: network.security == .open ? nil : password)
                connected = interface.ssidData() == target.ssidData && target.supportsSecurity(interface.security())
                message = connected ? L("已关联网络；互联网可用性请在使用时确认。") : L("系统尚未确认关联，请刷新状态。")
            } catch {
                message = L("连接未完成。请检查密码和网络，或使用系统 Wi-Fi 设置。")
            }
            Task { @MainActor in
                guard self.generation == revision else { return }
                self.message = connected ? "" : message
                self.failed = !connected
                self.markConnected { connected && $0 == network.id }
                self.connectingID = nil
                self.busy = false
                self.reconcileConnection()
                completed(connected)
            }
        }
    }

    private func markConnected(_ matches: (String) -> Bool) {
        var updated = networks
        for index in updated.indices { updated[index].connected = matches(updated[index].id) }
        networks = updated
    }

    /// Refresh association markers without scanning or discarding the user's list.
    func reconcileConnection() {
        guard !busy, !networks.isEmpty else { return }
        let revision = generation
        worker.async { [weak self] in
            guard let self else { return }
            let interface = CWWiFiClient.shared().interface()
            let ssid = interface?.ssidData()
            let security = interface?.security()
            let connectedIDs = Set(self.cache.networks.compactMap { id, network -> String? in
                guard interface?.powerOn() == true, let ssid, let security,
                      network.ssidData == ssid, network.supportsSecurity(security) else { return nil }
                return id
            })
            Task { @MainActor in
                guard self.generation == revision, !self.busy else { return }
                self.markConnected(connectedIDs.contains)
            }
        }
    }

    func setPower(_ enabled: Bool, completed: @escaping @MainActor () -> Void) {
        guard !busy else { return }
        let revision = beginOperation()
        worker.async { [weak self, writePower] in
            let message: String
            var confirmed = false
            do {
                confirmed = try writePower(enabled)
                message = confirmed ? "" : L("系统尚未确认 Wi-Fi 电源状态。")
            } catch { message = L("无法改变 Wi-Fi 电源，请使用系统设置。") }
            Task { @MainActor in
                guard let self, self.generation == revision else { return }
                self.networks = []
                self.message = message
                self.failed = !confirmed
                self.busy = false
                completed()
            }
        }
    }
}

struct WiFiPanel: View {
    @ObservedObject var store: StatusStore
    let preview: Bool
    let isSubmenu: Bool
    @StateObject private var controller: WiFiPanelStore
    @State private var selected: NearbyNetwork?
    @State private var password = ""
    @State private var confirmPowerOff = false
    @State private var expanded = true
    @FocusState private var passwordFocused: Bool

    init(store: StatusStore, preview: Bool = false, isSubmenu: Bool = false, controller: WiFiPanelStore? = nil) {
        self.store = store
        self.preview = preview
        self.isSubmenu = isSubmenu
        _controller = StateObject(wrappedValue: controller ?? WiFiPanelStore(preview: preview))
    }

    private var wifi: WiFiStatus { store.snapshot.wifi }
    private var powered: Bool { wifi.connection == .connected || wifi.connection == .disconnected }
    private var allowed: Bool { preview || store.networkNameAccess == .allowed }

    var body: some View {
        VStack(spacing: 0) {
            SystemMenuHeader(title: "Wi-Fi", closesSubmenu: isSubmenu) {
                if controller.busy && !powered { ProgressView().controlSize(.small) }
                Toggle("Wi-Fi", isOn: Binding(get: { powered }, set: { enabled in
                    if enabled { controller.setPower(true) { store.refresh() } }
                    else { clearSelection(); confirmPowerOff = true }
                })).labelsHidden().toggleStyle(.switch).controlSize(.small)
                    .accessibilityLabel("Wi-Fi")
                    .disabled(controller.busy || (wifi.connection != .off && !powered))
            }
            if wifi.connection == .connected {
                HStack(spacing: 10) {
                    DeviceMenuIcon(symbol: StatusSymbols.wifi(wifi), selected: true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(wifi.name ?? L("已连接 · 网络名称暂不可用")).font(.system(size: 13, weight: .medium))
                            .lineLimit(1).truncationMode(.tail)
                        Text(wifi.pathUnavailable ? L("已连接 · 系统报告网络不可用") : wifi.hotspotStyle ? L("热点 / 按流量计费网络 · 已连接") : L("已连接"))
                            .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                    }
                    Spacer(minLength: 8)
                    Image(systemName: "checkmark").font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color.accentColor).accessibilityHidden(true)
                }.padding(10).background(Color.accentColor.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                    .padding(.horizontal, 12).padding(.top, 12).padding(.bottom, 8).help(wifi.detail)
            } else {
                MenuNotice(text: wifi.detail).padding(.top, 4)
            }
            if confirmPowerOff {
                VStack(alignment: .leading, spacing: 10) {
                    Text(L("关闭 Wi-Fi 会中断当前无线网络。"))
                        .font(.system(size: 13, weight: .semibold)).fixedSize(horizontal: false, vertical: true)
                    HStack {
                        Button(L("取消")) { confirmPowerOff = false }.keyboardShortcut(.cancelAction)
                        Spacer()
                        Button(L("关闭 Wi-Fi"), role: .destructive) {
                            guard confirmPowerOff, powered, !controller.busy else { return }
                            confirmPowerOff = false
                            controller.setPower(false) { store.refresh() }
                        }.disabled(controller.busy || !powered)
                    }
                }.padding(12).background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 8))
                    .padding(.horizontal, 12).padding(.vertical, 4)
            } else if powered {
                if !allowed {
                    MenuNotice(text: L("需要定位权限以显示附近网络；不会读取设备位置。"))
                    HStack {
                        Button(store.networkNameAccess == .blocked ? L("检查定位权限") : L("允许网络名称")) {
                            store.requestNetworkName()
                        }.buttonStyle(.borderedProminent)
                            .disabled(store.networkNameAccess == .unknown)
                        Spacer(minLength: 0)
                    }.padding(.horizontal, 16).padding(.bottom, 12)
                } else {
                    networkList
                }
            }
            if let selected { joinForm(selected) }
            if !controller.message.isEmpty && ((powered && allowed) || controller.failed) {
                MenuNotice(text: controller.message, error: controller.failed)
            }
            SystemMenuFooter(title: L("打开 Wi-Fi 设置…"), destination: .wifi)
        }
        .onAppear { scanIfReady() }
        .onChange(of: store.networkNameAccess) { _, _ in
            if allowed { scanIfReady() } else { clearSelection(); controller.invalidate() }
        }
        .onChange(of: store.snapshot.wifi) { _, _ in
            if !preview { controller.reconcileConnection() }
        }
        .onChange(of: powered) { _, value in
            if value { scanIfReady() } else { confirmPowerOff = false; clearSelection(); controller.invalidate() }
        }
        .onDisappear { confirmPowerOff = false; clearSelection(); if !preview { controller.invalidate() } }
    }

    private var networkList: some View {
        VStack(spacing: 0) {
            Divider().padding(.horizontal, 16)
            HStack(spacing: 8) {
                Button { expanded.toggle() } label: {
                    HStack(spacing: 6) {
                        Image(systemName: expanded ? "chevron.down" : "chevron.right")
                            .font(.system(size: 10, weight: .semibold)).accessibilityHidden(true)
                        Text(L("其他网络")).font(.system(size: 12, weight: .semibold))
                    }.foregroundStyle(.primary)
                        .padding(.horizontal, 8).padding(.vertical, 6)
                        .contentShape(Rectangle())
                }.buttonStyle(MenuButtonStyle())
                Spacer(minLength: 8)
                if controller.busy { ProgressView().controlSize(.small) }
                MenuRefreshButton(title: L("扫描"), disabled: controller.busy || selected != nil) {
                    controller.scan(access: store.networkNameAccess)
                }
            }.padding(.horizontal, 8).padding(.vertical, 4)
            if expanded {
                let others = controller.networks.filter { !$0.connected }
                if !others.isEmpty {
                    DeviceMenuList(items: others, rowHeight: 40, cap: selected == nil ? 228 : 114) { network in
                        MenuListRow(action: {
                                        if network.security == .system { SettingsDestination.wifi.open() }
                                        else { password = ""; selected = network; passwordFocused = true }
                                    },
                            selected: selected?.id == network.id,
                            disabled: controller.busy,
                            verticalPadding: 8,
                            leading: {
                                Image(systemName: "wifi", variableValue: network.signalFraction)
                                    .font(.system(size: 15)).foregroundStyle(.primary)
                                    .frame(width: 28, height: 22).accessibilityHidden(true)
                            },
                            title: { Text(network.name).font(.system(size: 13)).lineLimit(1).truncationMode(.tail) },
                            trailing: {
                                HStack(spacing: 6) {
                                    if controller.connectingID == network.id { ProgressView().controlSize(.small) }
                                    else if network.security == .system {
                                        Image(systemName: "arrow.up.forward").font(.system(size: 11, weight: .medium))
                                            .foregroundStyle(.secondary).accessibilityHidden(true)
                                    }
                                    if network.security != .open {
                                        Image(systemName: "lock.fill").font(.system(size: 10))
                                            .foregroundStyle(.secondary).accessibilityHidden(true)
                                    }
                                }
                            })
                            .help(network.name)
                            .accessibilityValue(network.security == .open ? L("此网络未加密。") : network.security == .system ? L("企业或其他认证 · 系统设置") : L("需要密码"))
                    }
                }
            }
        }
    }

    private func joinForm(_ network: NearbyNetwork) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L("连接到 %@？", network.name)).font(.system(size: 13, weight: .semibold))
                .lineLimit(2).fixedSize(horizontal: false, vertical: true)
            if network.security == .personal {
                VStack(alignment: .leading, spacing: 4) {
                    Text(L("网络密码")).font(.caption).foregroundStyle(.secondary)
                    SecureField(L("网络密码（不保存）"), text: $password).textFieldStyle(.roundedBorder)
                        .focused($passwordFocused).onSubmit { join(network) }
                }
            } else { Text(L("此网络未加密。")).font(.caption).foregroundStyle(.secondary) }
            HStack {
                Button(L("取消")) { clearSelection() }.disabled(controller.busy)
                Spacer()
                Button(L("连接")) { join(network) }
                    .buttonStyle(.borderedProminent)
                    .disabled(controller.busy || (network.security == .personal && password.isEmpty))
            }
        }.padding(12).background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 8))
            .padding(.horizontal, 12).padding(.vertical, 4)
    }

    private func join(_ network: NearbyNetwork) {
        guard !controller.busy, network.security != .personal || !password.isEmpty else { return }
        controller.connect(network, password: password, access: store.networkNameAccess) { connected in
            store.refresh()
            if connected { clearSelection() } else { passwordFocused = true }
        }
        password = ""
    }

    private func clearSelection() { selected = nil; password = ""; passwordFocused = false }
    private func scanIfReady() {
        guard !preview, powered, allowed else { return }
        controller.scan(access: store.networkNameAccess)
    }
}
