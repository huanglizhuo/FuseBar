import AppKit
import ServiceManagement
import SwiftUI

enum SettingsTab: Hashable { case general, projects }

/// Settings live in a regular window: more room than the menu panel, which stays short.
struct SettingsView: View {
    @ObservedObject var store: StatusStore
    @ObservedObject private var inputSources = InputSourceStore.shared
    @ObservedObject private var shortcut = GlobalShortcut.shared
    @StateObject private var projects: CodingProjects
    @AppStorage("codingLayout") private var codingLayout = false
    @State private var tab: SettingsTab
    private let preview: Bool

    init(store: StatusStore, tab: SettingsTab = .general, preview: Bool = false) {
        self.store = store
        self.preview = preview
        _projects = StateObject(wrappedValue: CodingProjects(defaults: store.defaults))
        _codingLayout = AppStorage(wrappedValue: false, "codingLayout", store: store.defaults)
        _tab = State(initialValue: tab)
    }

    var body: some View {
        VStack(spacing: 0) {
            Picker(selection: $tab) {
                Text(L("通用")).tag(SettingsTab.general)
                Text(L("项目工作台")).tag(SettingsTab.projects)
            } label: { EmptyView() }
                .pickerStyle(.segmented)
                .labelsHidden()
                .padding(.horizontal, 20).padding(.vertical, 14)
            Divider()
            Group {
                switch tab {
                case .general: general
                case .projects: ProjectEditorView(projects: projects)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .frame(minWidth: 500, idealWidth: 540, maxWidth: 680, minHeight: 560, idealHeight: 700, maxHeight: 900)
        .environment(\.locale, L10n.locale)
        .onAppear { if !preview { store.refreshLoginStatus() } }
    }

    private var version: String { Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? L("开发版") }

    private var general: some View {
        Form {
            Section {
                Picker(L("默认中心图标"), selection: $store.preferences.center) {
                    Text(L("网络连接")).tag(CenterIndicator.network)
                    Text(L("声音输出")).tag(CenterIndicator.sound)
                }
                Toggle(L("中心常驻输入法图标"), isOn: $inputSources.alwaysShow)
                Text(L("切换输入源后显示图标 2 秒，再恢复所选中心图标；开启常驻输入法时优先显示输入法。"))
                    .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                Toggle(L("电池 · 外环"), isOn: $store.preferences.battery)
                Toggle(L("电量百分比数字"), isOn: $store.preferences.batteryNumber)
                    .disabled(!store.preferences.battery)
                Toggle(L("低电量显示红色电量数字和感叹号"), isOn: $store.preferences.lowBatteryIcon)
                    .disabled(!store.preferences.battery)
                Toggle(L("网络状态与提醒"), isOn: $store.preferences.wifi)
                Toggle(L("声音状态与音量"), isOn: $store.preferences.sound)
                Picker(L("底部显示"), selection: $store.preferences.bottomIndicator) {
                    Text(L("状态提醒与音量四点")).tag(BottomIndicator.status)
                    Text(L("音量百分比数字")).tag(BottomIndicator.volumeLevel)
                }
                Toggle(L("悬停摘要包含蓝牙状态"), isOn: $store.preferences.bluetooth)
                Button(L("打开菜单栏设置")) { SettingsDestination.menuBar.open() }.controlSize(.small)
            } header: {
                Text(L("圆环与菜单栏"))
            } footer: {
                Text(L("底部四点约对应 25%、50%、75%、100% 音量，有重要提醒时改为显示提醒；电量数字显示在外环顶部缺口，电量过低时菜单栏显示红色提醒。"))
            }

            Section {
                Toggle(L("编码布局：优先显示应用和项目"), isOn: $codingLayout)
                Button { tab = .projects } label: {
                    HStack {
                        Text(L("项目工作台"))
                        Spacer()
                        Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
                            .accessibilityHidden(true)
                    }.contentShape(Rectangle())
                }.buttonStyle(.plain)
                ShortcutSettingsView()
                Button(L("Dock 自动隐藏设置 ↗")) { SettingsDestination.desktop.open() }.controlSize(.small)
                Text(L("在系统设置中开启自动隐藏 Dock，为代码和预览腾出空间；也可在那里恢复。"))
                    .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            } header: {
                Text(L("快捷操作与工作台"))
            }

            Section {
                Toggle(L("登录时启动"), isOn: Binding(get: { store.loginEnabled }, set: { store.setLoginEnabled($0) }))
                if store.loginNeedsApproval {
                    Button(L("在系统设置中批准登录启动")) { SMAppService.openSystemSettingsLoginItems() }.font(.caption)
                }
                diagnostics
                HStack(spacing: 20) {
                    Link(L("隐私政策"), destination: URL(string: "https://github.com/huanglizhuo/FuseBar/blob/main/docs/PRIVACY.md")!)
                    Link(L("帮助与反馈"), destination: URL(string: "https://github.com/huanglizhuo/FuseBar/issues")!)
                    Spacer()
                }.font(.caption)
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(L("FuseBar %@ · 免费\n声音变化即时监听；其他状态约每 3 秒更新。", version))
                        .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    if !Distribution.isAppStore {
                        // Store builds update through the App Store. Others get a link, never a background check.
                        Link(L("查看最新版本 ↗"), destination: URL(string: "https://github.com/huanglizhuo/FuseBar/releases/latest")!)
                            .font(.caption).fixedSize()
                    }
                }
            } header: {
                Text(L("通用与隐私"))
            }
        }
        .formStyle(.grouped)
        .toggleStyle(.switch)
        .font(.system(size: 12))
    }

    private var diagnostics: some View {
        DisclosureGroup(L("诊断信息")) {
            let report = store.diagnostics(inputSources: inputSources.sources.count, shortcutSet: shortcut.combination != nil,
                                           codingLayout: codingLayout)
            VStack(alignment: .leading, spacing: 8) {
                Text(report).font(.system(size: 11, design: .monospaced)).textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button(L("复制诊断信息")) {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(report, forType: .string)
                }.controlSize(.small)
                Text(L("不含 Wi-Fi、设备、文件或项目名称；最近错误仅标记是否存在，原文保留在应用内。"))
                    .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }.padding(.top, 6)
        }
    }
}

enum Distribution {
    /// Mac App Store installs carry a receipt; Developer ID and local builds do not.
    static var isAppStore: Bool {
        FileManager.default.fileExists(atPath: Bundle.main.bundleURL.appendingPathComponent("Contents/_MASReceipt/receipt").path)
    }
    static var architecture: String {
        #if arch(arm64)
        return "arm64"
        #else
        return "x86_64"
        #endif
    }
}

extension StatusStore {
    /// De-identified support summary: states and counts only, never network, device, file or project names.
    func diagnostics(inputSources: Int, shortcutSet: Bool, codingLayout: Bool) -> String {
        let info = Bundle.main.infoDictionary
        let battery = snapshot.battery, wifi = snapshot.wifi, sound = snapshot.sound
        return [
            "FuseBar \(info?["CFBundleShortVersionString"] as? String ?? "?") (\(info?["CFBundleVersion"] as? String ?? "?")) · \(Distribution.isAppStore ? "App Store" : "Developer ID or local build")",
            "\(ProcessInfo.processInfo.operatingSystemVersionString) · \(Distribution.architecture) · \(L10n.language)",
            "Battery: \(battery.availability), \(battery.level)%, charging \(battery.charging), external power \(battery.externalPower)",
            "Wi-Fi: \(wifi.connection), name \(wifi.name == nil ? "unavailable" : "withheld"), bars \(wifi.bars), hotspot \(wifi.hotspotStyle), path unavailable \(wifi.pathUnavailable), name access \(networkNameAccess)",
            "Bluetooth: \(snapshot.bluetooth.state), connected devices \(snapshot.bluetooth.devices.count)",
            "Sound: available \(sound.available), volume control \(sound.canSetVolume), mute control \(sound.canSetMute), outputs \(audioOutputs.count)",
            "Input sources \(inputSources) · quick-open shortcut \(shortcutSet ? "set" : "not set") · \(codingLayout ? "coding" : "status") layout",
            "Login item: \(loginEnabled ? "enabled" : loginNeedsApproval ? "needs approval" : "off")",
            "Last error: \(errorMessage == nil ? "none" : "present (details withheld)")"
        ].joined(separator: "\n")
    }
}

/// Escape and ⌘W close the window; an accessory app has no File menu to provide ⌘W.
final class SettingsWindow: NSWindow {
    init() {
        super.init(contentRect: NSRect(x: 0, y: 0, width: 540, height: 700),
                   styleMask: [.titled, .closable, .resizable, .miniaturizable], backing: .buffered, defer: false)
        title = L("FuseBar 设置")
        contentMinSize = NSSize(width: 500, height: 560)
        isReleasedWhenClosed = false
    }
    override func cancelOperation(_ sender: Any?) { performClose(nil) }
    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        if event.modifierFlags.intersection(.deviceIndependentFlagsMask) == .command, event.charactersIgnoringModifiers == "w" {
            performClose(nil)
            return true
        }
        return super.performKeyEquivalent(with: event)
    }
}
