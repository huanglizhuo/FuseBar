import SwiftUI
import Combine

struct PopoverView: View {
    @ObservedObject var store: StatusStore
    @ObservedObject private var inputSources: InputSourceStore
    private let onSelectInputSource: ((String) -> Void)?
    @StateObject private var shelf: ApplicationShelf
    @AppStorage("codingLayout") private var codingLayout = false
    @StateObject private var projects: CodingProjects
    @FocusState private var searchFocused: Bool
    @State private var searchIndex = 0
    @State private var commandHeld = false
    @ObservedObject private var submenu = SideSubmenu.shared
    @StateObject private var files: FileShortcuts
    @StateObject private var bluetooth: BluetoothPanelStore
    @FocusState private var focusedStatus: Page?
    @FocusState private var focusedSource: String?
    private let focusSearch: Bool
    @State private var appQuery = ""
    @State private var frozenApplications: [ShelfApplication]?
    @State private var page: Page = .status
    @StateObject private var volumeEdit = VolumeEditModel()
    @AppStorage("onboardingComplete") private var onboardingComplete = false
    /// True when this presentation opened because onboarding has not been seen yet.
    /// The durable flag is written on first appearance so even an Esc-dismiss counts.
    @State private var onboardingDue: Bool
    /// Read once each time the popover opens; the energy panel keeps its own reading current.
    @State private var systemWatts: Double?
    private let preview: Bool
    private let isSubmenu: Bool
    private let onOpenApplication: ((URL) -> Void)?
    private let onSwitchApplication: ((ShelfApplication) -> Void)?
    private let onQuickAction: ((QuickAction) -> Void)?
    private let onOpenSettings: ((SettingsTab) -> Void)?
    private let searchKeys: SearchKeys?
    enum Page: String, Hashable { case battery, status, guide, sound, wifi, bluetooth, files, inputSources, keepAwake, energy }

    init(store: StatusStore, initialPage: Page = .status, preview: Bool = false, initialQuery: String = "", isSubmenu: Bool = false, focusSearch: Bool = false, onSelectInputSource: ((String) -> Void)? = nil, onQuickAction: ((QuickAction) -> Void)? = nil, onOpenApplication: ((URL) -> Void)? = nil, onOpenSettings: ((SettingsTab) -> Void)? = nil, onSwitchApplication: ((ShelfApplication) -> Void)? = nil, searchKeys: SearchKeys? = nil, shelf: ApplicationShelf? = nil) {
        _shelf = StateObject(wrappedValue: shelf ?? ApplicationShelf.shared)
        _projects = StateObject(wrappedValue: CodingProjects(defaults: store.defaults))
        _files = StateObject(wrappedValue: FileShortcuts(defaults: store.defaults))
        _bluetooth = StateObject(wrappedValue: preview ? BluetoothPanelStore(preview: true) : .shared)
        self.focusSearch = focusSearch
        self.onSelectInputSource = onSelectInputSource
        let sources = preview ? InputSourceStore(defaults: store.defaults) : InputSourceStore.shared
        if preview { sources.refresh() }
        _inputSources = ObservedObject(wrappedValue: sources)
        _codingLayout = AppStorage(wrappedValue: false, "codingLayout", store: store.defaults)
        self.store = store
        self.preview = preview
        self.isSubmenu = isSubmenu
        self.onQuickAction = onQuickAction
        self.onOpenApplication = onOpenApplication
        self.onSwitchApplication = onSwitchApplication
        self.onOpenSettings = onOpenSettings
        self.searchKeys = searchKeys
        _page = State(initialValue: initialPage)
        _appQuery = State(initialValue: initialQuery)
        _onboardingComplete = AppStorage(wrappedValue: false, "onboardingComplete", store: store.defaults)
        _onboardingDue = State(initialValue: !store.defaults.bool(forKey: "onboardingComplete"))
    }

    var body: some View {
        Group {
            if isSubmenu { submenuContent }
            else { mainContent }
        }
        // The system focus halo paints wide horizontal bands above and below any
        // focused menu row; MenuButtonStyle already draws the selection outline.
        .focusEffectDisabled()
    }

    private func openSubmenu(_ destination: Page, anchor: String? = nil) {
        SideSubmenu.shared.toggle(anchor ?? destination.rawValue, content: AnyView(
            PopoverView(store: store, initialPage: destination, preview: preview, isSubmenu: true,
                        onSelectInputSource: onSelectInputSource, onQuickAction: onQuickAction,
                        onOpenApplication: onOpenApplication, shelf: shelf)))
    }

    private var submenuContent: some View {
        VStack(spacing: 0) {
            switch page {
            case .battery: batterySubmenu
            case .wifi: WiFiPanel(store: store, preview: preview, isSubmenu: isSubmenu)
            case .sound: SoundPanel(store: store, preview: preview, isSubmenu: isSubmenu)
            case .bluetooth: BluetoothPanel(store: store, preview: preview, isSubmenu: isSubmenu)
            case .keepAwake: KeepAwakePanel(awake: store.keepAwake, isSubmenu: isSubmenu)
            case .energy: EnergyPanel(shelf: shelf, preview: preview, isSubmenu: isSubmenu) { confirmForceQuit($0) }
            case .inputSources: inputSourceList
            default: EmptyView()
            }
        }
        .frame(width: 276)
        .onKeyPress(.leftArrow) {
            guard page != .wifi && page != .sound && page != .keepAwake else { return .ignored }
            SideSubmenu.shared.close(restoreParent: true); return .handled
        }
        .background(.regularMaterial).environment(\.locale, L10n.locale)
    }

    private var batterySubmenu: some View {
        VStack(spacing: 0) {
            SystemMenuHeader(title: L("电池"), closesSubmenu: isSubmenu) { EmptyView() }
            HStack(spacing: 12) {
                StatusIcon(name: StatusSymbols.battery(store.snapshot.battery), size: 22, weight: .medium)
                    .foregroundStyle(store.snapshot.battery.low ? Color.orange : Color.accentColor)
                    .frame(width: 44, height: 44)
                    .background(Color.accentColor.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(store.snapshot.battery.availability == .available ? "\(store.snapshot.battery.level)%" : L("电池状态未知"))
                        .font(.system(size: 20, weight: .semibold)).monospacedDigit()
                    Text(batteryPowerSummary).font(.system(size: 12)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }.padding(.horizontal, 16).padding(.vertical, 10)
            TimelineView(.periodic(from: .now, by: 30)) { _ in
                let details = preview ? BatteryDetails(minutesToEmpty: 312) : SystemReader.batteryDetails()
                VStack(spacing: 8) {
                    if let estimate = details.estimate(store.snapshot.battery) {
                        batteryInfoRow(icon: "clock", text: estimate)
                    }
                    batteryInfoRow(icon: "bolt.circle", text: details.lowPowerMode ? L("低电量模式已开启") : L("低电量模式未开启"))
                }.padding(.horizontal, 16).padding(.top, 2).padding(.bottom, 12)
            }
            if let error = store.errorMessage { MenuNotice(text: error, error: true) }
            SystemMenuFooter(title: L("打开电池系统设置"), destination: .battery)
        }
    }

    private var batteryPowerSummary: String {
        let battery = store.snapshot.battery
        let detail = battery.detail
        let prefix = "\(min(100, max(0, battery.level)))% · "
        return battery.availability == .available && detail.hasPrefix(prefix) ? String(detail.dropFirst(prefix.count)) : detail
    }

    private func batteryInfoRow(icon: String, text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 12)).foregroundStyle(.secondary)
                .frame(width: 16).accessibilityHidden(true)
            Text(text).font(.system(size: 12)).foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }

    private var showingGuide: Bool { page == .guide || (!preview && onboardingDue) }
    private var showingFiles: Bool { !showingGuide && page == .files }
    private var showFooter: Bool { !showingGuide && !showingFiles }

    private var mainContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            if showingGuide || showingFiles {
                HStack(spacing: 10) {
                    Button {
                        if showingGuide && !preview && onboardingDue { finishGuide() } else { page = .status }
                    } label: {
                        Label(L("返回"), systemImage: "chevron.left")
                            .fixedSize().padding(.horizontal, 8).padding(.vertical, 4).contentShape(Rectangle())
                    }
                    .buttonStyle(MenuButtonStyle())
                    .keyboardShortcut("[", modifiers: .command)
                    .accessibilityLabel(L("返回首页"))
                    Text(showingGuide ? L("使用指南") : L("文件与文件夹"))
                        .font(.headline).lineLimit(1)
                    Spacer(minLength: 4)
                }
                .font(.system(size: 12)).foregroundStyle(.primary)
                .padding(.horizontal, 16).padding(.vertical, 11)
                Divider()
            } else {
                HStack(spacing: 8) {
                    OrbView(snapshot: store.snapshot, preferences: store.preferences, batteryRingTint: true).frame(width: 20, height: 20)
                        .accessibilityHidden(true)
                    Text("FuseBar").font(.system(size: 14, weight: .semibold))
                    Spacer(minLength: 4)
                    Button { page = .guide } label: {
                        Image(systemName: "questionmark.circle").font(.system(size: 13, weight: .medium)).frame(width: 24, height: 24)
                    }.buttonStyle(MenuButtonStyle()).help(L("图标说明与使用引导"))
                        .accessibilityLabel(L("图标说明与使用引导"))
                }.padding(.horizontal, 16).padding(.vertical, 10)
                Divider()
            }
            if showingGuide {
                guide
                    .onAppear { if !preview && onboardingDue { onboardingComplete = true } }
            } else if showingFiles {
                FileShortcutsView()
            } else {
                VStack(spacing: 0) {
                    runningApplications
                    searchField
                    if !appQuery.isEmpty { searchResults }
                    else if codingLayout { codingHome }
                    else { status }
                }
            }
            if let error = store.errorMessage {
                HStack(alignment: .top, spacing: 7) {
                    Image(systemName: "exclamationmark.circle").font(.caption).foregroundStyle(.orange)
                    Text(error).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Button { store.errorMessage = nil } label: { Image(systemName: "xmark.circle.fill").font(.caption) }
                        .buttonStyle(.plain).accessibilityLabel(L("关闭错误提示"))
                }.padding(.horizontal, 18).padding(.bottom, 12)
            }
            if showFooter {
                Divider()
                ZStack {
                    HStack {
                        Button { onOpenSettings?(.general) } label: {
                            Image(systemName: "gearshape").frame(width: 28, height: 28)
                        }.keyboardShortcut(",", modifiers: .command)
                            .help(L("设置…")).accessibilityLabel(L("设置…"))
                        Spacer()
                        Button { NSApplication.shared.terminate(nil) } label: {
                            Image(systemName: "power").frame(width: 28, height: 28)
                        }.keyboardShortcut("q").help(L("退出")).accessibilityLabel(L("退出"))
                    }
                    footerActions
                }.footerButtonChrome().padding(.horizontal, 14).padding(.vertical, 8)
            }
        }
        .frame(width: 300)
        .background(.regularMaterial)
        .environment(\.locale, L10n.locale)
        .onAppear {
            volumeEdit.sync(store.snapshot.sound)
            store.refresh()
            if !preview {
                frozenApplications = liveApplications; shelf.refresh(); shelf.discoverApplications()
                bluetooth.refresh(state: store.snapshot.bluetooth.state)
            }
            if !preview || focusSearch { DispatchQueue.main.async { searchFocused = true } }
            commandHeld = searchKeys?.commandHeld ?? false
            searchKeys?.handler = { page == .status && handleSearchKey($0) }
            searchKeys?.activateSlot = { slot in
                if page == .status, let app = ApplicationShelfModel.slot(slot, in: displayedApplications) { onSwitchApplication?(app) }
            }
        }
        .onReceive(searchKeys?.$commandHeld.eraseToAnyPublisher() ?? Just(false).eraseToAnyPublisher()) { commandHeld = $0 }
        .onDisappear { searchKeys?.handler = nil; searchKeys?.activateSlot = nil }
        .onChange(of: page) { _, newPage in
            SideSubmenu.shared.close(); appQuery = ""; searchFocused = false; files.reload()
            // Home always comes back ready to type, as it does when the panel opens.
            if newPage == .status { DispatchQueue.main.async { searchFocused = true } }
            // Navigating away from the onboarding guide ends the guided first run.
            if newPage != .guide { onboardingDue = false }
        }
        .onChange(of: files.error) { _, error in if let error { store.errorMessage = error } }
        .onKeyPress(.leftArrow) {
            guard page != .status && page != .wifi && page != .sound else { return .ignored }
            page = .status
            return .handled
        }
        .onChange(of: codingLayout) { _, _ in SideSubmenu.shared.close() }
        .onChange(of: appQuery) { _, _ in SideSubmenu.shared.close() }
        .onChange(of: store.snapshot.sound) { _, sound in
            if !volumeEdit.editing { volumeEdit.sync(sound) }
        }
        .onChange(of: store.snapshot.bluetooth) { _, status in if !preview { bluetooth.refresh(state: status.state) } }
    }

    private var footerActions: some View {
        HStack(spacing: 6) {
            ForEach(QuickAction.allCases, id: \.self) { action in
                Button { onQuickAction?(action) } label: {
                    StatusIcon(name: action.symbol, size: 14, weight: .medium).frame(width: 28, height: 28)
                }.help(action.title).accessibilityLabel(action.title)
                    .disabled(!preview && onQuickAction == nil)
            }
            Button { page = .files } label: {
                Image(systemName: "folder").frame(width: 28, height: 28)
            }.help(L("文件夹")).accessibilityLabel(L("文件夹"))
        }
    }

    private var inputSourcePicker: some View {
        let source = inputSources.current
        return submenuRow(.inputSources, title: L("输入源"), detail: source?.name ?? L("输入源未知"),
                          help: source?.name ?? L("切换输入源")) {
            if let source { InputSourceGlyph(source: source) }
            else { StatusIcon(name: "keyboard", size: 14, weight: .medium).foregroundStyle(.primary) }
        }.accessibilityLabel(L("输入源") + ": " + (source?.name ?? L("输入源未知")))
    }

    private var inputSourceList: some View {
        VStack(spacing: 0) {
            SystemMenuHeader(title: L("输入源"), closesSubmenu: isSubmenu) { EmptyView() }
            if let error = store.errorMessage { MenuNotice(text: error, error: true) }
            ScrollView {
                VStack(spacing: 4) {
                    if inputSources.sources.isEmpty {
                        Text(L("暂无可用输入源")).font(.caption).foregroundStyle(.secondary)
                            .frame(height: 32).padding(.leading, 10)
                    }
                    ForEach(inputSources.sources) { source in
                        Button { onSelectInputSource?(source.id) } label: {
                            HStack(spacing: 10) {
                                InputSourceGlyph(source: source).frame(width: 20, height: 20)
                                Text(source.name).font(.system(size: 13)).lineLimit(1).truncationMode(.tail)
                                Spacer(minLength: 6)
                                if source.id == inputSources.currentID {
                                    Image(systemName: "checkmark").font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(.primary).accessibilityHidden(true)
                                }
                            }.padding(.horizontal, 10).padding(.vertical, 8)
                                .frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
                        }.buttonStyle(MenuButtonStyle(selected: source.id == inputSources.currentID))
                            .focusable().focused($focusedSource, equals: source.id)
                            .onKeyPress(.downArrow) { moveSourceFocus(source.id, offset: 1); return .handled }
                            .onKeyPress(.upArrow) { moveSourceFocus(source.id, offset: -1); return .handled }
                            .onKeyPress(.return) { onSelectInputSource?(source.id); return .handled }
                            .disabled(!preview && onSelectInputSource == nil)
                    }
                }.padding(.horizontal, 8)
            }.frame(height: menuListHeight(count: inputSources.sources.count, rowHeight: 40, cap: 240))
        }.onAppear {
            if !preview {
                inputSources.refresh()
                DispatchQueue.main.async { focusedSource = inputSources.currentID ?? inputSources.sources.first?.id }
            }
        }
    }

    private func moveSourceFocus(_ id: String, offset: Int) {
        guard let index = inputSources.sources.firstIndex(where: { $0.id == id }) else { return }
        focusedSource = inputSources.sources[min(max(0, index + offset), inputSources.sources.count - 1)].id
    }

    private var searchEntries: [MenuSearchEntry] {
        let apps = shelf.searchable.compactMap { app -> MenuSearchEntry? in
            guard let url = app.url else { return nil }
            // The file and bundle names find localized apps by English name: Terminal → 终端, vscode.
            return MenuSearchEntry(id: "app:" + app.id, title: app.name, category: L("应用"), symbol: "app", destination: .application(url),
                                   aliases: [url.deletingPathExtension().lastPathComponent, app.id.components(separatedBy: ".").last ?? ""])
        }
        // Devices and sources name the action Return performs, so a result never surprises.
        let outputs = store.audioOutputs.map { output in
            MenuSearchEntry(id: "output:" + output.id, title: output.name,
                            category: L("声音") + " · " + (output.selected ? L("当前输出") : output.bluetoothAddress == nil ? L("切换输出") : L("连接输出")),
                            symbol: output.symbol, destination: .audioOutput(output.id))
        }
        let sources = inputSources.sources.map { source in
            MenuSearchEntry(id: "source:" + source.id, title: source.name,
                            category: source.id == inputSources.currentID ? L("当前输入源") : L("切换输入源"),
                            symbol: "keyboard", destination: .inputSource(source.id))
        }
        let devices = bluetooth.devices.map { device in
            MenuSearchEntry(id: "bluetooth:" + device.id, title: device.name, category: L("蓝牙") + " · " + (device.connected ? L("断开") : L("连接")),
                            symbol: device.symbol, destination: .bluetoothDevice(device.id))
        }
        let projectEntries = projects.items.map {
            MenuSearchEntry(id: "project:" + $0.id.uuidString, title: $0.name, category: L("项目"), symbol: "hammer", destination: .project($0.id))
        }
        let shortcuts = files.items.map {
            MenuSearchEntry(id: "file:" + $0.id.uuidString, title: $0.name, category: L("文件与文件夹"), symbol: "doc.on.doc", destination: .file($0.id))
        }
        let panes = SettingsDestination.searchable.map {
            MenuSearchEntry(id: "settings:" + $0.destination.rawValue, title: $0.title, category: L("系统设置"), symbol: $0.symbol,
                            destination: .settings($0.destination), aliases: [$0.keyword])
        }
        let actions: [(String, String, String)] = [
            ("battery", L("电池"), "battery.100percent"), ("wifi", "Wi-Fi", "wifi"),
            ("sound", L("声音输出"), "speaker.wave.2"), ("bluetooth", L("蓝牙"), StatusSymbols.bluetooth),
            ("inputSources", L("输入源"), "keyboard"), ("energy", L("能耗"), StatusSymbols.energy), ("settings", L("设置…"), "gearshape"),
            ("files", L("文件与文件夹"), "folder"), ("projects", L("项目工作台"), "hammer"),
            ("applications", L("应用启动器"), "square.grid.3x3"), ("windows", L("所有窗口"), "rectangle.3.group")]
        let awake = store.keepAwake.status == nil
            ? [MenuSearchEntry(id: "action:awakeStart", title: L("保持唤醒"), category: L("操作"), symbol: StatusSymbols.keepAwake, destination: .action("awakeStart"), aliases: ["keep awake", "caffeinate"]),
               MenuSearchEntry(id: "action:awakeHour", title: L("保持唤醒 1 小时"), category: L("操作"), symbol: StatusSymbols.keepAwake, destination: .action("awakeHour"), aliases: ["keep awake", "caffeinate"])]
            : [MenuSearchEntry(id: "action:awakeStop", title: L("停止保持唤醒"), category: L("操作"), symbol: StatusSymbols.keepAwake, destination: .action("awakeStop"), aliases: ["stop keep awake", "caffeinate"])]
        return apps + outputs + sources + devices + projectEntries + shortcuts + panes + awake + actions.map {
            // The English key keeps actions findable in every interface language ("sound" → 声音输出).
            MenuSearchEntry(id: "action:" + $0.0, title: $0.1, category: L("操作"), symbol: $0.2, destination: .action($0.0), aliases: [$0.0])
        }
    }
    private var searchMatches: [MenuSearchEntry] {
        MenuSearchModel.results(searchEntries, query: appQuery)
    }
    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary).accessibilityHidden(true)
            TextField(L("搜索应用、设备与设置…"), text: $appQuery)
                .textFieldStyle(.plain)
                .font(.system(size: 12.5))
                .focused($searchFocused)
                .accessibilityLabel(L("搜索应用、设备与设置…"))
                .onChange(of: appQuery) { _, _ in
                    searchIndex = 0
                    if !preview { shelf.discoverApplications() }
                }
                .onSubmit { _ = handleSearchKey(.open) }
                .onKeyPress(.downArrow) {
                    if appQuery.isEmpty { searchFocused = false; focusedStatus = .battery }
                    else { searchIndex = min(searchIndex + 1, max(0, searchMatches.count - 1)) }
                    return .handled
                }
                .onKeyPress(.upArrow) { searchIndex = max(0, searchIndex - 1); return .handled }
            if !appQuery.isEmpty {
                Button {
                    appQuery = ""; searchIndex = 0; searchFocused = true
                    DispatchQueue.main.async { searchFocused = true }
                } label: {
                    Image(systemName: "xmark.circle.fill").font(.system(size: 12))
                        .foregroundStyle(.secondary).frame(width: 20, height: 20)
                }.buttonStyle(.plain).help(L("清除")).accessibilityLabel(L("清除"))
            }
        }
        .padding(.horizontal, 10).frame(height: 30)
        .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(searchFocused ? Color.accentColor : Color.primary.opacity(0.12), lineWidth: searchFocused ? 1.5 : 1))
        .padding(.horizontal, 16).padding(.vertical, 8)
    }

    /// ↑/↓ move through the results and Return opens the selection, even while an input method is
    /// composing. Without results the keys stay with the field, so the input method can still use them.
    private func handleSearchKey(_ key: SearchKeys.Key) -> Bool {
        guard !appQuery.isEmpty else { return false }
        let matches = searchMatches
        guard !matches.isEmpty else { return false }
        switch key {
        case .up: searchIndex = max(0, searchIndex - 1)
        case .down: searchIndex = min(searchIndex + 1, matches.count - 1)
        case .open: if matches.indices.contains(searchIndex) { performSearchEntry(matches[searchIndex]) }
        }
        return true
    }

    private func performSearchEntry(_ entry: MenuSearchEntry) {
        switch entry.destination {
        case .application(let url): onOpenApplication?(url)
        case .file(let id):
            if let item = files.items.first(where: { $0.id == id }) { files.open(item) }
        case .audioOutput(let id):
            // Select first: the submenu's own refresh must not claim the audio queue before the switch.
            if let output = store.audioOutputs.first(where: { $0.id == id }), !output.selected { store.selectAudioOutput(output) }
            openSubmenu(.sound, anchor: searchAnchor(entry))
        case .bluetoothDevice(let id):
            if let device = bluetooth.devices.first(where: { $0.id == id }) {
                bluetooth.setConnected(device, connected: !device.connected, state: store.snapshot.bluetooth.state) {
                    store.refresh(); store.refreshAudioOutputs()
                }
            }
            // The submenu shares the store, so it shows the row's progress and verified result.
            openSubmenu(.bluetooth, anchor: searchAnchor(entry))
        case .inputSource(let id): onSelectInputSource?(id)
        case .project(let id):
            guard let project = projects.items.first(where: { $0.id == id }) else { return }
            projects.selectedID = id
            projects.open(project)
        case .settings(let destination): destination.open()
        case .action(let id):
            if let destination = Page(rawValue: id), destination == .energy || Self.codingStatusPages.contains(destination) {
                openSubmenu(destination, anchor: searchAnchor(entry))
                return
            }
            searchFocused = false
            appQuery = ""
            switch id {
            case "settings": onOpenSettings?(.general)
            case "files": page = .files
            case "projects": onOpenSettings?(.projects)
            case "awakeStart": store.keepAwake.start(.indefinite)
            case "awakeHour": store.keepAwake.start(.h1)
            case "awakeStop": store.keepAwake.stop()
            case "applications": onQuickAction?(.applications)
            case "windows": onQuickAction?(.allWindows)
            default: break
            }
        }
    }

    private func searchAnchor(_ entry: MenuSearchEntry) -> String {
        "search:" + entry.id.replacingOccurrences(of: "action:", with: "")
    }

    private func searchResultButton(_ entry: MenuSearchEntry, index: Int) -> some View {
        let anchor = searchAnchor(entry)
        return Button { performSearchEntry(entry) } label: {
            HStack(spacing: 8) {
                Group {
                    if case .application(let url) = entry.destination {
                        ApplicationIcon(url: url).frame(width: 20, height: 20)
                    } else if case .inputSource(let id) = entry.destination, let source = inputSources.sources.first(where: { $0.id == id }) {
                        InputSourceGlyph(source: source).frame(width: 20, height: 20)
                    } else {
                        StatusIcon(name: entry.symbol, size: 15, weight: .medium).frame(width: 20, height: 20)
                    }
                }.frame(width: 20, height: 20)
                Text(entry.title).font(.system(size: 12.5)).lineLimit(1).truncationMode(.tail)
                Spacer(minLength: 8)
                Text(entry.category).font(.caption).foregroundStyle(.secondary)
                    .lineLimit(1).fixedSize(horizontal: true, vertical: false)
            }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 8).padding(.vertical, 5).contentShape(Rectangle())
        }.buttonStyle(MenuButtonStyle(selected: index == searchIndex || submenu.selection == anchor))
            .padding(.horizontal, 8)
            .background(SideSubmenuAnchor(id: anchor))
            .onKeyPress(.rightArrow) { performSearchEntry(entry); return .handled }
            .help(entry.title + " · " + entry.category).accessibilityLabel(entry.title + "，" + entry.category)
            .accessibilityValue(index == searchIndex ? L("已选择") : "")
    }

    private var searchResults: some View {
        let matches = searchMatches
        return VStack(alignment: .leading, spacing: 6) {
            if matches.isEmpty {
                VStack(spacing: 6) {
                    Image(systemName: "magnifyingglass").font(.system(size: 18)).foregroundStyle(.tertiary)
                        .accessibilityHidden(true)
                    Text(L("没有匹配结果")).font(.system(size: 12, weight: .medium)).foregroundStyle(.secondary)
                    Text(L("试试应用名、设备名或系统设置关键词")).font(.caption).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity).frame(height: 84)
            } else {
                ScrollViewReader { reader in
                    ScrollView {
                        LazyVStack(spacing: 2) {
                            ForEach(Array(matches.enumerated()), id: \.element.id) { index, entry in
                                searchResultButton(entry, index: index).id(index)
                            }
                        }
                    }.frame(height: menuListHeight(count: matches.count, rowHeight: 36, cap: 220))
                    .onChange(of: searchIndex) { _, index in reader.scrollTo(index) }
                }
                Text(L("↑↓ 选择 · Return 打开")).font(.caption).foregroundStyle(.secondary)
                    .padding(.horizontal, 18)
            }
        }.padding(.bottom, 10)
    }

    private func codingButton(_ page: Page, help: String, @ViewBuilder label: () -> some View) -> some View {
        Button { openSubmenu(page) } label: { label().frame(maxWidth: .infinity, minHeight: 20) }
            .help(help).background(SideSubmenuAnchor(id: page.rawValue))
            .buttonStyle(MenuButtonStyle(selected: submenu.selection == page.rawValue, inset: 6))
            .menuRowFocus(page, focus: $focusedStatus, open: { openSubmenu($0) }, move: moveStatusFocus)
    }

    private var codingHome: some View {
        VStack(spacing: 0) {
            HStack(spacing: 4) {
                codingButton(.battery, help: store.snapshot.battery.detail) {
                    HStack(spacing: 4) {
                        StatusIcon(name: StatusSymbols.battery(store.snapshot.battery), size: 14, weight: .medium)
                        Text(store.snapshot.battery.availability == .available ? "\(store.snapshot.battery.level)%" : "—")
                            .font(.system(size: 11, weight: .medium)).monospacedDigit().lineLimit(1).fixedSize()
                    }
                }.accessibilityLabel(L("电池") + ": " + store.snapshot.battery.detail)
                codingButton(.wifi, help: store.snapshot.wifi.detail) {
                    StatusIcon(name: StatusSymbols.wifi(store.snapshot.wifi), size: 15, weight: .medium)
                }.accessibilityLabel("Wi-Fi")
                codingButton(.sound, help: store.snapshot.sound.detail) {
                    StatusIcon(name: StatusSymbols.sound(store.snapshot.sound), size: 15, weight: .medium)
                }.accessibilityLabel(L("声音"))
                codingButton(.bluetooth, help: store.snapshot.bluetooth.detail) {
                    StatusIcon(name: StatusSymbols.bluetooth, size: 15, weight: .medium)
                }.accessibilityLabel(L("蓝牙"))
                codingButton(.inputSources, help: L("切换输入源")) {
                    if let current = inputSources.current { InputSourceGlyph(source: current).frame(width: 16, height: 16) }
                    else { StatusIcon(name: "keyboard", size: 15, weight: .medium) }
                }.accessibilityLabel(L("输入源"))
            }.controlSize(.small).foregroundStyle(.primary).padding(.horizontal, 12).padding(.bottom, 10)
            Divider()
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(L("项目工作台")).font(.system(size: 11, weight: .semibold)).foregroundStyle(.secondary)
                    Spacer()
                    Button { onOpenSettings?(.projects) } label: {
                        Image(systemName: "pencil").font(.system(size: 12, weight: .medium)).frame(width: 28, height: 28)
                    }.buttonStyle(MenuButtonStyle()).help(L("项目工作台"))
                        .accessibilityLabel(L("项目工作台"))
                }
                if let current = projects.current {
                    Picker(L("当前项目"), selection: $projects.selectedID) {
                        ForEach(projects.items) { project in Text(project.name).tag(Optional(project.id)) }
                    }.font(.system(size: 12))
                    HStack(spacing: 8) {
                        Button { projects.openFolder(current) } label: {
                            Text(current.opener.map(CodingProject.openerName) ?? L("目录"))
                                .font(.system(size: 12)).lineLimit(1).truncationMode(.tail)
                                .frame(maxWidth: .infinity)
                        }.disabled(current.folder == nil)
                        Button { projects.openWeb(current.preview) } label: {
                            Text(L("预览")).font(.system(size: 12)).lineLimit(1).frame(maxWidth: .infinity)
                        }.disabled(current.preview.isEmpty)
                        Button { projects.openWeb(current.repository) } label: {
                            Text(L("仓库")).font(.system(size: 12)).lineLimit(1).frame(maxWidth: .infinity)
                        }.disabled(current.repository.isEmpty)
                    }.controlSize(.small)
                } else {
                    Button(L("添加项目入口")) { onOpenSettings?(.projects) }
                }
                if let error = projects.error {
                    Text(error).font(.caption).foregroundStyle(.red).fixedSize(horizontal: false, vertical: true)
                }
            }.padding(16)
        }
    }

    private var status: some View {
        VStack(spacing: 0) {
            statusRow(L("电池"), detail: store.snapshot.battery.availability == .available ? "\(store.snapshot.battery.level)%" + (store.snapshot.battery.charging ? " · " + L("正在充电") : store.snapshot.battery.low ? " · " + L("电量较低") : "") : store.snapshot.battery.detail, symbol: StatusSymbols.battery(store.snapshot.battery), destination: .battery)
            statusRow("Wi-Fi", detail: store.snapshot.wifi.connection == .connected ? (store.snapshot.wifi.name ?? store.snapshot.wifi.detail) : store.snapshot.wifi.detail, symbol: StatusSymbols.wifi(store.snapshot.wifi), destination: .wifi)
            if store.snapshot.wifi.shouldOfferNameAuthorization(store.networkNameAccess) {
                VStack(alignment: .leading, spacing: 5) {
                    Button(store.networkNameAccess == .blocked ? L("检查定位权限…") : L("显示网络名称…")) { store.requestNetworkName() }
                        .buttonStyle(.bordered).controlSize(.small).font(.caption)
                    Text(L("需 macOS 定位授权；不会采集位置。"))
                        .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }.frame(maxWidth: .infinity, alignment: .leading).padding(.leading, 50).padding(.trailing, 14).padding(.bottom, 8)
            }
            statusRow(L("蓝牙"), detail: store.snapshot.bluetooth.detail,
                      symbol: store.snapshot.bluetooth.state == .off ? StatusSymbols.bluetoothOff : StatusSymbols.bluetooth,
                      destination: .bluetooth)
            if store.snapshot.bluetooth.state == .permissionRequired {
                Button(L("允许读取蓝牙状态")) { store.enableBluetooth() }
                    .buttonStyle(.bordered).controlSize(.small).font(.caption)
                    .padding(.leading, 50).padding(.bottom, 8)
            } else if store.snapshot.bluetooth.state == .denied {
                Button(L("打开蓝牙隐私设置")) { SettingsDestination.privacy.open() }
                    .buttonStyle(.bordered).controlSize(.small).font(.caption)
                    .padding(.leading, 50).padding(.bottom, 8)
            }
            inputSourcePicker
            statusRow(L("保持唤醒"), detail: store.snapshot.keepAwake?.until ?? L("已关闭"), symbol: StatusSymbols.keepAwake, destination: .keepAwake)
            statusRow(L("能耗"), detail: energyDetail, symbol: StatusSymbols.energy, destination: .energy)
                .task { if !preview { systemWatts = SystemReader.systemWatts() } }
            statusRow(L("声音"), detail: store.snapshot.sound.available ? store.snapshot.sound.deviceName : store.snapshot.sound.detail, symbol: StatusSymbols.sound(store.snapshot.sound), destination: .sound)
            HStack(spacing: 10) {
                MuteButton(sound: store.snapshot.sound, store: store,
                           iconFont: .system(size: 13, weight: .medium), iconSize: 26)
                    .frame(width: 26, height: 26)
                Slider(value: volumeEdit.binding(sound: store.snapshot.sound, store: store), in: 0...1,
                       onEditingChanged: { volumeEdit.setEditing($0, sound: store.snapshot.sound, store: store) })
                    .frame(minWidth: 80)
                    .disabled(store.audioBusy || !store.snapshot.sound.canSetVolume)
                    .accessibilityLabel(L("输出音量"))
                    .accessibilityValue("\(volumePercent(volumeEdit.volume))%")
                Text(volumeReadout).font(.system(size: 12)).monospacedDigit().foregroundStyle(.secondary)
                    .frame(width: 34, alignment: .trailing)
            }.padding(.leading, 12).padding(.trailing, 16).padding(.vertical, 4)
            if store.snapshot.sound.muted == true {
                MutedNotice().padding(.horizontal, 18).padding(.top, 2).padding(.bottom, 8)
            }
        }
    }

    private var volumeReadout: String {
        guard store.snapshot.sound.available, let volume = store.snapshot.sound.volume, volume.isFinite else { return "—" }
        return "\(volumePercent(volumeEdit.volume))%"
    }

    private var liveApplications: [ShelfApplication] {
        ApplicationShelfModel.home(running: shelf.running, recentIDs: shelf.recentIDs, frontmostID: shelf.frontmostID)
    }

    /// Positions freeze while the panel is open: launches append, quits close the gap.
    private var displayedApplications: [ShelfApplication] {
        frozenApplications.map { ApplicationShelfModel.stable(previous: $0, current: liveApplications) } ?? liveApplications
    }

    private var runningApplications: some View {
        let apps = displayedApplications
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(L("运行中的应用")).font(.system(size: 11, weight: .medium)).foregroundStyle(.secondary)
                Spacer()
                Text("⌘1–9").font(.system(size: 11)).foregroundStyle(.secondary)
                    .help(L("按 ⌘1–9 切换应用，菜单保持打开，Esc 关闭；搜索时按 ↑↓ 选择，Return 打开"))
            }
            if apps.isEmpty {
                Text(L("暂无运行中的应用")).font(.caption).foregroundStyle(.secondary)
            } else {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 6), spacing: 4) {
                    ForEach(Array(apps.prefix(12).enumerated()), id: \.element.id) { index, app in
                        Button { onSwitchApplication?(app) } label: {
                            VStack(spacing: 3) {
                                Group {
                                    if let url = app.url {
                                        ApplicationIcon(url: url).frame(width: 28, height: 28)
                                    } else { Image(systemName: "app.dashed").font(.system(size: 22)).frame(width: 28, height: 28) }
                                }.frame(width: 28, height: 28)
                                Circle().fill(app.running ? Color.secondary : Color.clear).frame(width: 3.5, height: 3.5)
                            }.frame(width: 38, height: 38)
                                .background(shelf.frontmostID == app.id ? Color.accentColor.opacity(0.16) : .clear, in: RoundedRectangle(cornerRadius: 7))
                                .overlay(alignment: .topTrailing) {
                                    if index < 9, commandHeld {
                                        Text("\(index + 1)").font(.system(size: 10, weight: .bold))
                                            .padding(2).background(.regularMaterial, in: RoundedRectangle(cornerRadius: 3))
                                    }
                                }.contentShape(Rectangle())
                        }.buttonStyle(MenuButtonStyle())
                            .keyboardShortcut(index < 9 ? KeyboardShortcut(KeyEquivalent(Character("\(index + 1)")), modifiers: .command) : nil)
                            .help(index < 9 ? "\(app.name)  ⌘\(index + 1)" : app.name).accessibilityLabel(L("打开 %@", app.name))
                            .accessibilityValue(shelf.frontmostID == app.id ? L("当前应用") : L("正在运行"))
                            .contextMenu { applicationMenu(app) }
                            .disabled(app.url == nil || (!preview && onSwitchApplication == nil))
                    }
                }
            }
        }.frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 16).padding(.vertical, 8)
    }

    @ViewBuilder private func applicationMenu(_ app: ShelfApplication) -> some View {
            if app.running {
                Button(L("隐藏应用")) { store.errorMessage = shelf.setHidden(true, app: app) }
                Button(L("显示应用")) { store.errorMessage = shelf.setHidden(false, app: app) }
                Button(L("退出应用")) { store.errorMessage = shelf.terminate(app) }
                Divider()
                Button(L("强制退出…"), role: .destructive) { confirmForceQuit(app) }
                Divider()
            }
            Button(L("在 Finder 中显示")) {
                if let url = app.url { NSWorkspace.shared.activateFileViewerSelecting([url]) }
            }.disabled(app.url == nil)
    }

    func confirmForceQuit(_ app: ShelfApplication,
                          runAlert: ((NSAlert) -> NSApplication.ModalResponse)? = nil,
                          terminate: ((ShelfApplication) -> String?)? = nil) {
        guard confirmDestructive(title: L("强制退出“%@”？", app.name),
                                 detail: L("未存储的更改可能会丢失。请先尝试正常退出应用。"),
                                 action: L("强制退出"), runAlert: runAlert) else { return }
        if let terminate { store.errorMessage = terminate(app) }
        else { store.errorMessage = shelf.terminate(app, force: true) }
    }

    private func statusRow(_ title: String, detail: String, symbol: String, destination: Page) -> some View {
        let help = fullStatusDetail(destination)
        return submenuRow(destination, title: title, detail: detail, help: help) {
            StatusIcon(name: symbol, size: 14, weight: .medium).foregroundStyle(.primary)
        }.accessibilityLabel(title + ": " + help)
    }

    private func submenuRow(_ destination: Page, title: String, detail: String, help: String,
                            @ViewBuilder icon: () -> some View) -> some View {
        Button { openSubmenu(destination) } label: {
            HStack(spacing: 10) {
                icon().frame(width: 20, height: 20)
                Text(title).font(.system(size: 12.5, weight: .medium))
                    .lineLimit(1).truncationMode(.tail).fixedSize(horizontal: true, vertical: false)
                Spacer(minLength: 8)
                if statusWarning(destination) {
                    Image(systemName: "exclamationmark.circle").font(.system(size: 11)).foregroundStyle(.orange)
                        .accessibilityHidden(true)
                }
                Text(detail).font(.system(size: 12)).foregroundStyle(.secondary)
                    .lineLimit(1).truncationMode(.tail)
                Image(systemName: "chevron.right").font(.system(size: 10, weight: .semibold)).foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }.padding(.horizontal, 10).frame(height: 36).contentShape(Rectangle())
        }.buttonStyle(MenuButtonStyle(selected: submenu.selection == destination.rawValue))
            .padding(.horizontal, 8).help(help)
            .background(SideSubmenuAnchor(id: destination.rawValue))
            .menuRowFocus(destination, focus: $focusedStatus, open: { openSubmenu($0) }, move: moveStatusFocus)
    }

    private func fullStatusDetail(_ destination: Page) -> String {
        switch destination {
        case .battery: return store.snapshot.battery.detail
        case .wifi: return store.snapshot.wifi.detail
        case .bluetooth: return store.snapshot.bluetooth.detail
        case .keepAwake: return store.snapshot.keepAwake?.until ?? L("已关闭")
        case .energy: return energyDetail
        default: return store.snapshot.sound.detail
        }
    }

    private var energyDetail: String { systemWatts.map(EnergyPanel.watts) ?? L("按 App 查看") }

    private static let codingStatusPages: [Page] = [.battery, .wifi, .sound, .bluetooth, .inputSources]

    private func moveStatusFocus(from current: Page, offset: Int) {
        let order: [Page] = codingLayout ? Self.codingStatusPages : [.battery, .wifi, .bluetooth, .inputSources, .keepAwake, .energy, .sound]
        guard let index = order.firstIndex(of: current) else { return }
        let next = index + offset
        if next < 0 { searchFocused = true }
        else { focusedStatus = order[min(next, order.count - 1)] }
    }
    private func statusWarning(_ destination: Page) -> Bool {
        switch destination {
        case .battery: return store.snapshot.battery.low
        case .wifi: return store.snapshot.wifi.connection == .disconnected || store.snapshot.wifi.pathUnavailable
        default: return false
        }
    }

    private var guide: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(L("把屏幕留给代码。")).font(.system(size: 19, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
                OrbMorphHero(snapshot: .hero, preview: preview)
                    .frame(height: 40)
                    .frame(maxWidth: .infinity).accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(L("保留重要状态，收起重复图标。")).font(.system(size: 13, weight: .semibold))
                Text(L("前往系统设置的“菜单栏”或“控制中心”，手动隐藏 Wi-Fi、蓝牙、声音和电池图标。先试用，再决定隐藏哪些。"))
                    .font(.system(size: 12)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                Button(L("打开菜单栏设置")) { SettingsDestination.menuBar.open() }
                    .buttonStyle(.bordered).controlSize(.small)
            }.padding(.horizontal, 10).padding(.vertical, 8).frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 6) {
                ShortcutSettingsView(showsHeader: true)
            }.padding(.horizontal, 10).padding(.vertical, 8).frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 6) {
                Text(L("直接输入即可搜索")).font(.system(size: 13, weight: .semibold))
                Text(L("输入应用名（支持拼音）、设备名（如 AirPods）或系统设置（如“显示器”），按回车执行。⌘1–⌘9 打开前 9 个应用。"))
                    .font(.system(size: 12)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }.padding(.horizontal, 10).padding(.vertical, 8).frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 8))
            HStack {
                Spacer()
                Button(L("开始使用")) { finishGuide() }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.borderedProminent)
            }.padding(.top, 2)
        }.padding(.horizontal, 16).padding(.vertical, 10)
    }

    /// The first-run guide is drawn over `.status`, so assigning the page alone would not leave it.
    private func finishGuide() {
        onboardingDue = false
        page = .status
        DispatchQueue.main.async { searchFocused = true }
    }
}

/// Search navigation keys, taken by the app's event monitor before the field editor: a composing
/// pinyin input method would otherwise claim ↑/↓/Return for its candidate window.
@MainActor final class SearchKeys: ObservableObject {
    @Published var commandHeld = false
    /// Activates running-apps grid slot 0...8 (⌘1–9); set by the home page while it is on screen.
    var activateSlot: ((Int) -> Void)?
    enum Key { case up, down, open }
    var handler: ((Key) -> Bool)?

    static func key(for event: NSEvent) -> Key? {
        guard event.modifierFlags.intersection([.command, .control, .option, .shift]).isEmpty else { return nil }
        switch event.keyCode {
        case 126: return .up
        case 125: return .down
        case 36, 76: return .open // Return and keypad Enter
        default: return nil
        }
    }
}

private extension View {
    /// Shared chrome for the bar of footer icon buttons.
    func footerButtonChrome() -> some View {
        buttonStyle(MenuButtonStyle()).font(.system(size: 14, weight: .medium)).foregroundStyle(.primary)
    }

    /// Standard keyboard navigation for status rows: → and Return open the row's
    /// submenu; ↑ and ↓ move focus through the status rows in layout order.
    func menuRowFocus(_ page: PopoverView.Page, focus: FocusState<PopoverView.Page?>.Binding,
                      open: @escaping (PopoverView.Page) -> Void,
                      move: @escaping (PopoverView.Page, Int) -> Void) -> some View {
        focusable().focused(focus, equals: page)
            .onKeyPress(.rightArrow) { open(page); return .handled }
            .onKeyPress(.return) { open(page); return .handled }
            .onKeyPress(.downArrow) { move(page, 1); return .handled }
            .onKeyPress(.upArrow) { move(page, -1); return .handled }
    }
}

struct OrbGallery: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text(L("FuseBar / 状态图谱")).font(.system(size: 24, weight: .semibold))
            Text(L("相同几何，真实尺寸与放大视图。图谱使用模拟状态，不读取或改变系统设置。"))
                .font(.system(size: 12)).foregroundStyle(.secondary)
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(140)), count: 4), spacing: 24) {
                ForEach(StatusSnapshot.scenarios, id: \.0) { title, snapshot in
                    VStack(spacing: 12) {
                        OrbView(snapshot: snapshot, batteryRingTint: true).frame(width: 66, height: 66)
                        OrbView(snapshot: snapshot, batteryRingTint: true).frame(width: 18, height: 18)
                        Text(title).font(.system(size: 12))
                    }.frame(width: 140, height: 145)
                }
            }
        }.padding(32).background(Color(nsColor: .windowBackgroundColor))
    }
}

struct InterfaceGallery: View {
    @ObservedObject var store: StatusStore
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text(L("FuseBar / 按需展开")).font(.system(size: 26, weight: .semibold))
            Text(L("首次使用 → 状态详情 → 偏好设置 · 以下均为模拟状态预览"))
                .font(.system(size: 13)).foregroundStyle(.secondary)
            HStack(alignment: .top, spacing: 24) {
                ForEach([PopoverView.Page.guide, .status], id: \.self) { page in
                    PopoverView(store: store, initialPage: page, preview: true)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(.primary.opacity(0.08)))
                }
                SettingsView(store: store, preview: true)
            }
        }.padding(32).background(Color(nsColor: .windowBackgroundColor))
    }
}
