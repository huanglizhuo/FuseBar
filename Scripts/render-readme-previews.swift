import AppKit
import SwiftUI

// Offscreen native views with explicit sample status and deterministic sample apps.
// No hardware controls are invoked. This is not a live menu-bar capture.
private final class PreviewWindow: NSWindow {
    override var canBecomeKey: Bool { true }
}

@main
struct ReadmePreviews {
    @MainActor static func main() throws {
        let app = NSApplication.shared
        // Launched via `open` in an isolated .app; accessory activation lets native
        // controls render their active state and returns focus when the process exits.
        app.setActivationPolicy(.accessory)
        let suite = "FuseBar.ReadmePreview"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = StatusStore(defaults: defaults, demo: true)
        let sampleApps: [ShelfApplication] = [
            ("/Applications/Safari.app", "Safari", "com.apple.Safari"),
            ("/System/Applications/Notes.app", "Notes", "com.apple.Notes"),
            ("/System/Applications/Calendar.app", "Calendar", "com.apple.iCal"),
            ("/System/Applications/Utilities/Terminal.app", "Terminal", "com.apple.Terminal"),
            ("/System/Library/CoreServices/Finder.app", "Finder", "com.apple.finder")
        ].map { ShelfApplication(id: $0.2, name: $0.1, url: URL(fileURLWithPath: $0.0), running: true) }
        defaults.set(["com.apple.Safari", "com.apple.Terminal", "com.apple.Notes", "com.apple.iCal"], forKey: "recentApplications")
        let shelf = ApplicationShelf(defaults: defaults, readApplications: { sampleApps }, readInstalledApplications: { sampleApps })
        shelf.refresh()
        let shelfDeadline = Date().addingTimeInterval(2)
        while shelf.running.count < sampleApps.count && Date() < shelfDeadline {
            RunLoop.main.run(until: Date().addingTimeInterval(0.02))
        }
        shelf.recordActivation("com.apple.finder")
        let projectDefaults = CodingProjects(defaults: defaults)
        if projectDefaults.items.isEmpty {
            // Synthetic bookmark data only feeds static enabled/disabled states; no file is opened.
            projectDefaults.save(CodingProject(name: "FuseBar", folder: Data("preview-only".utf8), folderName: "fusebar", preview: "http://localhost:3000", repository: "https://github.com/huanglizhuo/FuseBar"))
        }

        let output = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
        let inputSources = SystemInputSourceClient().read().sources
        for scheme in [ColorScheme.light, .dark] {
            let inputGallery = HStack(spacing: 24) {
                ForEach(inputSources) { source in
                    VStack(spacing: 8) {
                        OrbView(snapshot: .normal, emphasized: true, inputSource: source)
                            .frame(width: 44, height: 44)
                        InputSourceGlyph(source: source).frame(width: 20, height: 20)
                        Text(source.name).font(.caption).foregroundStyle(.primary)
                    }
                }
            }.padding(20).background(scheme == .dark ? Color.black : Color.white)
                .environment(\.colorScheme, scheme)
            let inputRenderer = ImageRenderer(content: inputGallery)
            inputRenderer.scale = 3
            if let cgImage = inputRenderer.cgImage,
               let data = NSBitmapImageRep(cgImage: cgImage).representation(using: .png, properties: [:]) {
                let file = scheme == .dark ? "input-source-icons-dark.png" : "input-source-icons.png"
                try data.write(to: output.appendingPathComponent(file))
            }
        }

        func card<V: View>(_ view: V) -> some View {
            view.clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color.primary.opacity(0.10), lineWidth: 1))
                .padding(8)
        }

        func capture<V: View>(in window: PreviewWindow, _ root: V, size: NSSize, dark: Bool) -> Data? {
            let hosting = NSHostingView(rootView: root.environment(\.colorScheme, dark ? .dark : .light))
            window.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
            window.contentView = hosting
            window.setContentSize(size)
            hosting.setFrameSize(size)
            let mouse = NSEvent.mouseLocation
            let candidates = [NSPoint(x: 100, y: 120), NSPoint(x: 420, y: 120), NSPoint(x: 100, y: 420), NSPoint(x: 800, y: 120)]
            let origin = candidates.first { !NSRect(origin: $0, size: size).contains(mouse) } ?? candidates[0]
            window.setFrameOrigin(origin)
            if !window.isVisible { window.makeKeyAndOrderFront(nil) }
            NSApp.activate(ignoringOtherApps: true)
            window.orderFrontRegardless()
            window.makeKey()
            // Activation is asynchronous; capturing early paints sliders and switches gray.
            let activation = Date().addingTimeInterval(3)
            while !(NSApp.isActive && window.isKeyWindow) && Date() < activation {
                RunLoop.main.run(until: Date().addingTimeInterval(0.02))
            }
            window.makeFirstResponder(nil)
            RunLoop.main.run(until: Date().addingTimeInterval(0.25))
            hosting.layoutSubtreeIfNeeded()
            let rect = hosting.bounds
            guard let bitmap = hosting.bitmapImageRepForCachingDisplay(in: rect) else { return nil }
            hosting.cacheDisplay(in: rect, to: bitmap)
            return bitmap.representation(using: .png, properties: [:])
        }

        func render<V: View>(_ root: V, fixedSize: NSSize? = nil, dark: Bool = false, to file: String) throws {
            let measure = NSHostingView(rootView: root.environment(\.colorScheme, dark ? .dark : .light))
            let size = fixedSize ?? measure.fittingSize
            let window = PreviewWindow(contentRect: NSRect(origin: NSPoint(x: 100, y: 120), size: size),
                                       styleMask: .borderless, backing: .buffered, defer: false)
            window.ignoresMouseEvents = true
            defer { window.orderOut(nil) }
            guard let data = capture(in: window, root, size: size, dark: dark) else {
                throw NSError(domain: "FuseBarPreview", code: 1, userInfo: [NSLocalizedDescriptionKey: "Could not render \(file)"])
            }
            try data.write(to: output.appendingPathComponent(file))
            print("\(file): \(Int(size.width))x\(Int(size.height))")
        }

        var pages: [(String, PopoverView.Page, Bool)] = [
            ("status", .status, false), ("guide", .guide, false),
            ("battery", .battery, true), ("wifi", .wifi, true), ("bluetooth", .bluetooth, true),
            ("sound", .sound, true), ("input-sources", .inputSources, true), ("keep-awake", .keepAwake, true),
            ("coding", .status, false), ("status-dark", .status, false), ("coding-dark", .status, false)
        ]
        if L10n.language == "en" {
            pages += [("battery-dark", .battery, true), ("wifi-dark", .wifi, true), ("sound-dark", .sound, true),
                      ("bluetooth-dark", .bluetooth, true), ("keep-awake-dark", .keepAwake, true)]
        }
        for (name, page, sub) in pages {
            let dark = name.hasSuffix("-dark")
            defaults.set(name == "coding" || name == "coding-dark", forKey: "codingLayout")
            let query = name == "search" ? "studio" : name == "search-empty" ? "zz-no-match" : ""
            let content = card(PopoverView(store: store, initialPage: page, preview: true, initialQuery: query, isSubmenu: sub,
                                           onQuickAction: { _ in }, onOpenApplication: { _ in }, shelf: shelf))
            try render(content, dark: dark, to: "\(name)-\(L10n.language).png")
        }
        defaults.set(false, forKey: "codingLayout")

        // "studio" matches the sample device names, which are the same in every language.
        var searches = [("search", "studio", false), ("search-dark", "studio", true)]
        if L10n.language == "en" { searches.append(("search-empty", "zz-no-match", false)) }
        for (name, query, dark) in searches {
            let content = card(PopoverView(store: store, preview: true, initialQuery: query,
                                           onQuickAction: { _ in }, onOpenApplication: { _ in }, shelf: shelf))
            try render(content, dark: dark, to: "\(name)-\(L10n.language).png")
        }

        var settingsShots: [(String, SettingsTab, Bool)] = [("settings", .general, false), ("projects", .projects, false)]
        if L10n.language == "en" {
            settingsShots += [("settings-dark", .general, true), ("projects-dark", .projects, true)]
        }
        for (name, tab, dark) in settingsShots {
            // Fixed ideal size captures the complete grouped sections; ScrollView/Form stays inside.
            try render(card(SettingsView(store: store, tab: tab, preview: true)),
                       fixedSize: NSSize(width: 556, height: 726), dark: dark, to: "\(name)-\(L10n.language).png")
        }

        let sideWindow = PreviewWindow(contentRect: NSRect(x: 100, y: 120, width: 600, height: 480), styleMask: .borderless, backing: .buffered, defer: false)
        sideWindow.ignoresMouseEvents = true
        // The website uses Wi-Fi in every language, and Sound and Keep Awake in English and Chinese.
        var sidePages: [(String, PopoverView.Page, Bool)] = [("wifi", .wifi, false), ("wifi", .wifi, true)]
        if L10n.language == "en" || L10n.language == "zh-Hans" {
            sidePages += [("sound", .sound, false), ("sound", .sound, true),
                          ("keep-awake", .keepAwake, false), ("keep-awake", .keepAwake, true)]
        }
        if L10n.language == "en" {
            sidePages += [("battery", .battery, false), ("bluetooth", .bluetooth, false), ("input-sources", .inputSources, false)]
        }
        for (name, page, dark) in sidePages {
            // Composed offscreen layout preview, not evidence of live popover placement.
            let composition = HStack(alignment: .top, spacing: 14) {
                card(PopoverView(store: store, preview: true, onQuickAction: { _ in }, onOpenApplication: { _ in }, shelf: shelf))
                card(PopoverView(store: store, initialPage: page, preview: true, isSubmenu: true, shelf: shelf))
            }.padding(8).background(Color.clear)
            let size = NSHostingView(rootView: composition.environment(\.colorScheme, dark ? .dark : .light)).fittingSize
            let file = "side-\(name)\(dark ? "-dark" : "")-\(L10n.language).png"
            guard let data = capture(in: sideWindow, composition, size: size, dark: dark) else {
                throw NSError(domain: "FuseBarPreview", code: 3)
            }
            try data.write(to: output.appendingPathComponent(file))
            print("\(file): \(Int(size.width))x\(Int(size.height))")
        }
        sideWindow.orderOut(nil)
        store.stop()
    }
}
