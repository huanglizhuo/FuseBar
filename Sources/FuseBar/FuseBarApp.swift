import AppKit
import Combine
import SwiftUI

private enum StatusItemIcon: Equatable {
    case orb(OrbPresentation)
    case lowBattery(Int)
}

@main
enum Main {
    static func main() {
        // Before anything reads UserDefaults: AppDelegate's stores do so as they are created.
        SandboxMigration.run()
        FuseBarApp.main()
    }
}

struct FuseBarApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    var body: some Scene { Settings { EmptyView() } }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSPopoverDelegate, NSWindowDelegate {
    private var item: NSStatusItem?
    private var renderedIcon: StatusItemIcon?
    private var displayedCriticalLevel: Int?
    private let popover: NSPopover
    private let sideSubmenu: SideSubmenu

    override init() {
        popover = NSPopover()
        sideSubmenu = .shared
        super.init()
    }

    init(popover: NSPopover, sideSubmenu: SideSubmenu? = nil) {
        self.sideSubmenu = sideSubmenu ?? .shared
        self.popover = popover
        super.init()
    }
    private var store: StatusStore?
    private let inputSources = InputSourceStore.shared
    private var inputSelection: Task<Void, Never>?
    private var subscriptions = Set<AnyCancellable>()
    private var outsideClickMonitor: Any?
    private var localEventMonitor: Any?
    private var previousApplication: NSRunningApplication?
    private var deactivateObserver: NSObjectProtocol?
    private var activateObserver: NSObjectProtocol?
    /// The app a grid switch just asked to activate; its takeover of focus is not a dismissal.
    private var gridSwitch: (id: String, until: Date)?
    private var settingsWindow: NSWindow?
    let searchKeys = SearchKeys()
    /// Injectable for tests; production samples live workspace and window state.
    var isPermissionAlertShowing: () -> Bool = {
        AppDelegate.permissionAlertShowing(
            frontmostBundleID: NSWorkspace.shared.frontmostApplication?.bundleIdentifier,
            onScreenOwnerNames: AppDelegate.onScreenWindowOwnerNames())
    }
    /// Injectable for tests; production reads the live frontmost application.
    var frontmostBundleID: () -> String? = { NSWorkspace.shared.frontmostApplication?.bundleIdentifier }
    /// Injectable for tests; production reads the store's pending CoreLocation request.
    var isLocationPermissionInFlight: () -> Bool = { false }

    func applicationWillFinishLaunching(_ notification: Notification) {
        NSAppleEventManager.shared().setEventHandler(self, andSelector: #selector(handleURL(_:reply:)),
                                                     forEventClass: AEEventClass(kInternetEventClass), andEventID: AEEventID(kAEGetURL))
    }

    /// fusebar://awake/stop is the only URL FuseBar acts on; see KeepAwake.isRemoteStop.
    @objc private func handleURL(_ event: NSAppleEventDescriptor, reply: NSAppleEventDescriptor) {
        guard let text = event.paramDescriptor(forKeyword: keyDirectObject)?.stringValue, let url = URL(string: text),
              KeepAwake.isRemoteStop(url) else { return }
        store?.keepAwake.stop(.remoteStop)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil { return }
        if let index = CommandLine.arguments.firstIndex(of: "--render-gallery"), CommandLine.arguments.count > index + 1 {
            renderGallery(to: CommandLine.arguments[index + 1])
            NSApp.terminate(nil)
            return
        }
        let store = StatusStore()
        self.store = store
        isLocationPermissionInFlight = { [weak store] in store?.networkNamePermissionInFlight ?? false }
        GlobalShortcut.shared.onInvoke = { [weak self] in
            guard !SystemPanelPresentation.shared.isPresenting, NSApp.modalWindow == nil,
                  (NSApp.keyWindow?.firstResponder as? RecordingButton)?.recording != true else { return }
            self?.togglePanel(focusSearch: true)
        }
        GlobalShortcut.shared.onSwitchKey = { [weak self] id in self?.handleSwitchKey(id) }
        GlobalShortcut.shared.start()
        let item = NSStatusBar.system.statusItem(withLength: 28)
        self.item = item
        item.button?.target = self
        item.button?.action = #selector(togglePopover)
        // Use one mouse-down action, rather than combining transient auto-dismiss with mouse-up toggle.
        item.button?.sendAction(on: .leftMouseDown)
        popover.behavior = .applicationDefined
        popover.delegate = self
        popover.animates = false
        ApplicationShelf.shared.start()
        inputSources.start()
        inputSources.$centerSource.sink { [weak self] source in
            guard let self, let store = self.store else { return }
            self.updateIcon(store.snapshot, store.preferences, inputSource: source)
        }.store(in: &subscriptions)
        NotificationCenter.default.publisher(for: NSWindow.didChangeBackingPropertiesNotification)
            .sink { [weak self] notification in
                guard let self, let window = notification.object as? NSWindow,
                      window === self.item?.button?.window, let store = self.store else { return }
                self.updateIcon(store.snapshot, store.preferences, inputSource: self.inputSources.centerSource)
            }.store(in: &subscriptions)
        store.$snapshot.combineLatest(store.$preferences)
            .sink { [weak self] snapshot, preferences in self?.updateIcon(snapshot, preferences, inputSource: self?.inputSources.centerSource) }
            .store(in: &subscriptions)
    }

    func applicationWillTerminate(_ notification: Notification) {
        sideSubmenu.close()
        removeDismissalMonitors()
        GlobalShortcut.shared.stop()
        ApplicationShelf.shared.stop()
        inputSources.stop()
        inputSelection?.cancel()
        store?.stop()
    }

    func popoverDidClose(_ notification: Notification) { sideSubmenu.close(); removeDismissalMonitors() }

    func installDismissalMonitors() {
        removeDismissalMonitors()
        searchKeys.commandHeld = NSEvent.modifierFlags.contains(.command)
        outsideClickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown]) { [weak self] _ in
            // AppKit invokes event monitors on the main thread. No deferred stale close action.
            MainActor.assumeIsolated {
                guard let self, !self.mouseIsOverStatusButton else { return }
                // An activation click can surface here even when it lands inside one of
                // our own panels while activation/key state is settling; observed live
                // as a popover-window click delivered to the global monitor first.
                // Never dismiss for events that hit our own windows.
                if self.pointFallsInsideOwnPanels(NSEvent.mouseLocation) { return }
                // Answering a system permission alert is mid-consent, not "done with the menu".
                if self.isPermissionAlertShowing() { return }
                self.closeAllMenus()
            }
        }
        localEventMonitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown, .keyDown, .flagsChanged]) { [weak self] event in
            let consume = MainActor.assumeIsolated {
                guard let self else { return false }
                if event.type == .flagsChanged {
                    self.searchKeys.commandHeld = event.modifierFlags.contains(.command)
                    return false
                }
                if event.type == .keyDown {
                    guard !SystemPanelPresentation.shared.isPresenting else { return false }
                    if event.keyCode == 53, NSApp.modalWindow == nil,
                       (event.window?.firstResponder as? RecordingButton)?.recording != true {
                        self.dismissInnermostPanel(event: event)
                        return true
                    }
                    return self.routeSearchKey(event)
                }
                // The status button owns its own toggle. Never dismiss it in this monitor first.
                if self.mouseIsOverStatusButton { return false }
                self.discardSearchComposition(window: event.window)
                self.handleLocalMouseDown(window: event.window)
                return false
            }
            return consume ? nil : event
        }
        deactivateObserver = NotificationCenter.default.addObserver(forName: NSApplication.didResignActiveNotification,
                                                                     object: NSApp, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                guard !SystemPanelPresentation.shared.isPresenting, NSApp.modalWindow == nil else { return }
                // A permission alert taking key focus looks like a resignation but is
                // the same consent flow; keep the menus up until it is answered.
                guard self?.isPermissionAlertShowing() != true else { return }
                // Our own grid switch hands focus to the chosen app: the menu stays up behind it.
                if self?.isGridSwitchDeactivation() == true { self?.syncEscapeKey(); return }
                self?.closeAllMenus()
            }
        }
        activateObserver = NotificationCenter.default.addObserver(forName: NSApplication.didBecomeActiveNotification,
                                                                  object: NSApp, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.syncEscapeKey() }
        }
        GlobalShortcut.shared.setSwitchKeys(true)
        syncEscapeKey()
    }

    /// Esc is a global hot key only while the menu is open behind another app; while FuseBar
    /// is active the local key monitor owns it. A permission alert in front keeps its own Esc.
    private func syncEscapeKey() {
        GlobalShortcut.shared.setEscapeKey(outsideClickMonitor != nil && !NSApp.isActive && !isPermissionAlertShowing())
    }

    func noteGridSwitch(to id: String) { gridSwitch = (id, Date().addingTimeInterval(2)) }

    /// True when this deactivation is the one our grid switch just caused.
    func isGridSwitchDeactivation() -> Bool {
        guard let gridSwitch, gridSwitch.until > Date() else { return false }
        return frontmostBundleID() == gridSwitch.id
    }

    /// ⌘1–9 / Esc hot keys delivered while the menu is open (see GlobalShortcut.onSwitchKey).
    func handleSwitchKey(_ id: Int) {
        guard !SystemPanelPresentation.shared.isPresenting, NSApp.modalWindow == nil else { return }
        if id == GlobalShortcut.escapeKeyID { closeAllMenus() } else { searchKeys.activateSlot?(id - 1) }
    }

    /// Running-apps grid: activate the app and keep the menu open for the next switch.
    func switchApplication(_ app: ShelfApplication) {
        guard let url = app.url else { return }
        noteGridSwitch(to: app.id)
        // From the hot key FuseBar is not active; a direct activation is what works from there.
        NSRunningApplication.runningApplications(withBundleIdentifier: app.id).first?.activate(options: [])
        openApplication(url, title: app.name, keepMenuOpen: true)
    }

    /// CoreLocation's consent alert is owned by this process, unlike the Bluetooth
    /// alert in UserNotificationCenter, so answering it arrives here as a click in
    /// an unknown window of this app. That consent click must not dismiss the menus.
    func handleLocalMouseDown(window: NSWindow?) {
        if isLocationPermissionInFlight() { return }
        dismissForOutsideClick(window: window)
    }

    /// While the search field holds an input-method composition, AppKit spends the
    /// next click outside the field on committing that composition: the row under
    /// the cursor never fires, and the committed query replaces the status rows
    /// with search results. Discarding the composition before the event is
    /// dispatched keeps the panel stable and lets the first click reach its row.
    func discardSearchComposition(window: NSWindow?, clickLocation: NSPoint = NSEvent.mouseLocation) {
        guard popover.isShown, let panel = popover.contentViewController?.view.window,
              window === panel || sideSubmenu.contains(window) else { return }
        Self.discardActiveComposition(in: [window, panel].compactMap { $0 }, clickLocation: clickLocation)
    }

    /// Discards the composing field editor's marked text when a click lands
    /// outside that editor. Window-driven and static so tests can run it against
    /// plain windows: the popover window resists key-ness in the headless runner.
    /// Returns whether a composition was discarded.
    @discardableResult static func discardActiveComposition(in windows: [NSWindow], clickLocation: NSPoint) -> Bool {
        for container in windows {
            guard let editor = container.firstResponder as? NSTextView,
                  editor.hasMarkedText(), let editorWindow = editor.window else { continue }
            // A click back into the field itself edits the composition; leave it alone.
            let fieldFrame = editorWindow.convertToScreen(editor.convert(editor.bounds, to: nil))
            guard !fieldFrame.contains(clickLocation) else { return false }
            editor.inputContext?.discardMarkedText()
            if editor.hasMarkedText() {
                // Without a live input session (tests, exotic IMEs) the context is
                // inert; clearing the marked range on the client ends it directly.
                editor.setMarkedText("", selectedRange: NSRange(location: 0, length: 0),
                                     replacementRange: NSRange(location: NSNotFound, length: 0))
            }
            return true
        }
        return false
    }

    func dismissForOutsideClick(window: NSWindow?) {
        let rootWindow = popover.contentViewController?.view.window
        if let window, window === rootWindow || sideSubmenu.contains(window) { return }
        closeAllMenus()
    }

    func closeAllMenus() {
        sideSubmenu.close()
        popover.performClose(nil)
        removeDismissalMonitors()
    }

    private func restorePreviousApplication() {
        guard let target = previousApplication, !target.isTerminated,
              target.bundleIdentifier != Bundle.main.bundleIdentifier else { return }
        NSApp.yieldActivation(to: target)
        target.activate(options: [])
    }

    /// A screen point is "ours" when it lies inside the main popover or the side
    /// submenu window; such clicks are never outside-click dismissals.
    func pointFallsInsideOwnPanels(_ point: NSPoint) -> Bool {
        if popover.isShown, let window = popover.contentViewController?.view.window,
           window.frame.contains(point) { return true }
        return sideSubmenu.frameContains(point)
    }

    /// System permission alerts (Bluetooth, location) live in the separate
    /// UserNotificationCenter process, outside our windows. The consent flow is
    /// started from our menu, so the alert's activation and its clicks belong to
    /// that flow rather than to dismissal.
    static let permissionAlertBundleID = "com.apple.UserNotificationCenter"
    static let permissionAlertOwnerName = "UserNotificationCenter"

    static func permissionAlertShowing(frontmostBundleID: String?, onScreenOwnerNames: [String]) -> Bool {
        if frontmostBundleID == permissionAlertBundleID { return true }
        return onScreenOwnerNames.contains { $0.caseInsensitiveCompare(permissionAlertOwnerName) == .orderedSame }
    }

    private static func onScreenWindowOwnerNames() -> [String] {
        let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []
        return list.compactMap { $0[kCGWindowOwnerName as String] as? String }
    }

    private var mouseIsOverStatusButton: Bool {
        guard let button = item?.button, let window = button.window else { return false }
        return window.convertToScreen(button.convert(button.bounds, to: nil)).contains(NSEvent.mouseLocation)
    }

    private func removeDismissalMonitors() {
        searchKeys.commandHeld = false
        GlobalShortcut.shared.setSwitchKeys(false)
        GlobalShortcut.shared.setEscapeKey(false)
        if let activate = activateObserver { NotificationCenter.default.removeObserver(activate) }
        activateObserver = nil
        gridSwitch = nil
        let outside = outsideClickMonitor
        let local = localEventMonitor
        let deactivate = deactivateObserver
        outsideClickMonitor = nil
        localEventMonitor = nil
        deactivateObserver = nil
        // closeAllMenus() is reachable from inside these very event-monitor handlers;
        // retiring a monitor on the next run-loop turn avoids mutating AppKit's
        // dispatch list while it may still be walking it.
        if let deactivate { NotificationCenter.default.removeObserver(deactivate) }
        guard outside != nil || local != nil else { return }
        DispatchQueue.main.async {
            if let outside { NSEvent.removeMonitor(outside) }
            if let local { NSEvent.removeMonitor(local) }
        }
    }

    private func updateIcon(_ snapshot: StatusSnapshot, _ preferences: IndicatorPreferences, inputSource: KeyboardSource? = nil) {
        let scale = item?.button?.window?.backingScaleFactor ?? NSScreen.main?.backingScaleFactor ?? 2
        let lowBatteryLevel = snapshot.lowBatteryIconLevel(preferences)
        let icon: StatusItemIcon = lowBatteryLevel.map(StatusItemIcon.lowBattery)
            ?? .orb(OrbPresentation(snapshot, preferences, inputSource: inputSource, scale: scale))
        let baseLength: CGFloat = lowBatteryLevel != nil ? 38 : 28
        let criticalLevel = lowBatteryLevel == nil && preferences.battery && snapshot.battery.critical ? snapshot.battery.level : nil
        if icon != renderedIcon {
            switch icon {
            case .lowBattery(let level):
                let renderer = ImageRenderer(content: LowBatteryMenuIcon(level: level).environment(\.colorScheme, .light))
                renderer.scale = scale
                if let image = renderer.nsImage {
                    image.isTemplate = false
                    item?.button?.image = image
                    item?.length = baseLength
                    renderedIcon = icon
                }
            case .orb:
                let renderer = ImageRenderer(content: OrbView(snapshot: snapshot, preferences: preferences, ink: .black, emphasized: true, inputSource: inputSource)
                    .frame(width: 22, height: 22).environment(\.colorScheme, .light))
                renderer.scale = scale
                if let image = renderer.nsImage {
                    // A low battery keeps the orb's own red; otherwise the menu bar tints the template.
                    image.isTemplate = !snapshot.batteryAlert(preferences)
                    item?.button?.image = image
                    item?.length = criticalLevel != nil ? NSStatusItem.variableLength : baseLength
                    renderedIcon = icon
                }
            }
        }
        // With the dedicated low-battery icon off, critical battery also appends its red level readout.
        if let criticalLevel, criticalLevel != displayedCriticalLevel {
            let attachment = NSTextAttachment()
            let glyph = NSImage(systemSymbolName: "battery.25percent", accessibilityDescription: nil)?
                .withSymbolConfiguration(NSImage.SymbolConfiguration(pointSize: 12, weight: .semibold)
                    .applying(NSImage.SymbolConfiguration(paletteColors: [.systemRed])))
            glyph?.isTemplate = false
            attachment.image = glyph
            let title = NSMutableAttributedString(attachment: attachment)
            title.append(NSAttributedString(string: " \(criticalLevel)%", attributes: [
                .font: NSFont.monospacedDigitSystemFont(ofSize: NSFont.systemFontSize, weight: .semibold),
                .foregroundColor: NSColor.systemRed
            ]))
            item?.button?.imagePosition = .imageLeft
            item?.button?.attributedTitle = title
            item?.length = NSStatusItem.variableLength
        } else if criticalLevel == nil, displayedCriticalLevel != nil, let item {
            item.button?.attributedTitle = NSAttributedString()
            item.length = baseLength
        }
        displayedCriticalLevel = criticalLevel
        let summary = snapshot.accessibilitySummary(preferences) + (inputSource.map { " · " + $0.name } ?? "")
        item?.button?.toolTip = summary
        item?.button?.setAccessibilityLabel(summary)
        item?.button?.setAccessibilityHelp(L("点击查看状态详情和设置"))
    }

    private func resetPopoverContent(focusSearch: Bool) {
        guard let store else { return }
        // Each presentation owns fresh navigation/form state; system data and preferences persist.
        popover.contentViewController = NSHostingController(rootView: PopoverView(store: store, focusSearch: focusSearch, onSelectInputSource: { [weak self] id in
            self?.selectInputSource(id)
        }, onQuickAction: { [weak self] action in
            self?.performQuickAction(action)
        }, onOpenApplication: { [weak self] url in
            self?.openApplication(url, title: url.deletingPathExtension().lastPathComponent)
        }, onOpenSettings: { [weak self] tab in
            self?.showSettings(tab)
        }, onSwitchApplication: { [weak self] app in
            self?.switchApplication(app)
        }, searchKeys: searchKeys))
    }

    /// Search keys typed in the main panel's search field are handled here, before an input method sees them.
    func routeSearchKey(_ event: NSEvent) -> Bool {
        guard let window = popover.contentViewController?.view.window, event.window === window,
              window.firstResponder is NSTextView, let key = SearchKeys.key(for: event) else { return false }
        return searchKeys.handler?(key) ?? false
    }

    func showSettings(_ tab: SettingsTab) {
        guard let store else { return }
        closeAllMenus()
        let window = settingsWindow ?? SettingsWindow()
        settingsWindow = window
        window.delegate = self
        window.contentViewController = NSHostingController(rootView: SettingsView(store: store, tab: tab))
        if !window.isVisible { window.center() }
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    /// Closing settings hands focus back to the app the panel was opened from.
    func windowWillClose(_ notification: Notification) {
        if NSApp.isActive { restorePreviousApplication() }
    }

    private func selectInputSource(_ id: String) {
        inputSelection?.cancel()
        closeAllMenus()
        inputSelection = Task { @MainActor [weak self] in
            guard let self else { return }
            let result = await InputSourceSelection.perform(restoreFocus: {
                self.restorePreviousApplication()
            }, select: {
                self.inputSources.select(id)
            })
            if result == false {
                self.store?.errorMessage = self.inputSources.error
                self.togglePanel(focusSearch: false)
            }
        }
    }

    @objc private func togglePopover() { togglePanel(focusSearch: false) }

    private func togglePanel(focusSearch: Bool) {
        if popover.isShown || sideSubmenu.isShown { dismissAndRestoreFocus(); return }
        guard !SystemPanelPresentation.shared.isPresenting, NSApp.modalWindow == nil, let button = item?.button else { return }
        do {
            if let frontmost = NSWorkspace.shared.frontmostApplication, frontmost.bundleIdentifier != Bundle.main.bundleIdentifier {
                previousApplication = frontmost
            }
            resetPopoverContent(focusSearch: focusSearch)
            NSApp.activate(ignoringOtherApps: true)
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
            if popover.isShown { installDismissalMonitors() }
        }
    }

    func dismissInnermostPanel(event: NSEvent? = nil) {
        // Let an inline confirmation cancel before dismissing its containing submenu.
        if let event, sideSubmenu.contains(event.window),
           event.window?.performKeyEquivalent(with: event) == true { return }
        if sideSubmenu.isShown { sideSubmenu.close(restoreParent: true) }
        else { dismissAndRestoreFocus() }
    }

    private func dismissAndRestoreFocus() {
        let restore = NSApp.isActive
        closeAllMenus()
        if restore { restorePreviousApplication() }
    }

    private func performQuickAction(_ action: QuickAction) {
        guard let url = action.applicationURL else {
            store?.errorMessage = L("当前系统找不到%@。", action.title)
            return
        }
        openApplication(url, title: action.title)
    }

    private func openApplication(_ url: URL, title: String, keepMenuOpen: Bool = false) {
        if !keepMenuOpen { closeAllMenus() }
        Task { @MainActor [weak self] in
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            do {
                let configuration = NSWorkspace.OpenConfiguration()
                configuration.activates = true
                _ = try await NSWorkspace.shared.openApplication(at: url, configuration: configuration)
            } catch {
                guard let self else { return }
                ApplicationShelf.shared.invalidateInstalledApplications()
                self.store?.errorMessage = L("无法打开%@：%@", title, error.localizedDescription)
                if !self.popover.isShown { self.togglePopover() }
            }
        }
    }

    private func renderGallery(to directory: String) {
        let url = URL(fileURLWithPath: directory, isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
            for (name, scheme) in [("light", ColorScheme.light), ("dark", ColorScheme.dark)] {
                let renderer = ImageRenderer(content: OrbGallery().environment(\.colorScheme, scheme))
                renderer.scale = 2
                guard let image = renderer.cgImage else { continue }
                let bitmap = NSBitmapImageRep(cgImage: image)
                if let data = bitmap.representation(using: .png, properties: [:]) {
                    try data.write(to: url.appendingPathComponent("orb-gallery-\(name).png"))
                }
            }
            let demoDefaults = UserDefaults(suiteName: "com.fusebar.preview")!
            let demoStore = StatusStore(defaults: demoDefaults, demo: true)
            // ImageRenderer cannot draw AppKit-backed sliders and checkboxes. Render those
            // through an offscreen hosting view instead of exporting placeholder symbols.
            let hosting = NSHostingView(rootView: InterfaceGallery(store: demoStore).environment(\.colorScheme, .light))
            let size = hosting.fittingSize
            let window = NSWindow(contentRect: CGRect(origin: .zero, size: size), styleMask: .borderless,
                                  backing: .buffered, defer: false)
            window.appearance = NSAppearance(named: .aqua)
            window.contentView = hosting
            hosting.setFrameSize(size)
            hosting.layoutSubtreeIfNeeded()
            hosting.displayIfNeeded()
            if let bitmap = hosting.bitmapImageRepForCachingDisplay(in: hosting.bounds) {
                hosting.cacheDisplay(in: hosting.bounds, to: bitmap)
                if let data = bitmap.representation(using: .png, properties: [:]) {
                    try data.write(to: url.appendingPathComponent("interface-preview.png"))
                }
            }
        } catch { NSLog("Gallery render failed: %@", error.localizedDescription) }
    }
}
