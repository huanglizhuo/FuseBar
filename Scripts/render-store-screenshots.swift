import AppKit
import SwiftUI

// Renders current production views with deterministic sample data. App Store is not
// an active channel, but these repository marketing previews stay buildable and honest.
private final class PreviewWindow: NSWindow {
    override var canBecomeKey: Bool { true }
}

@main
struct StoreScreenshotRenderer {
    private struct Slide {
        let file: String
        let headline: String
        let detail: String
        let pills: [(symbol: String, text: String)]
    }

    @MainActor static func main() throws {
        _ = NSApplication.shared
        NSApp.setActivationPolicy(.accessory)
        let suite = "FuseBar.StoreScreenshotPreview"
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
        let projects = CodingProjects(defaults: defaults)
        if projects.items.isEmpty {
            projects.save(CodingProject(name: "FuseBar", folder: Data("preview-only".utf8), folderName: "fusebar", preview: "http://localhost:3000", repository: "https://github.com/huanglizhuo/FuseBar"))
        }

        let output = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)

        func card<V: View>(_ view: V, radius: CGFloat = 12) -> some View {
            view.clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(Color.black.opacity(0.08), lineWidth: 1))
                .shadow(color: .black.opacity(0.13), radius: 22, x: 0, y: 12)
        }

        func canvas<Content: View>(headline: String, detail: String, pills: [(symbol: String, text: String)], @ViewBuilder visual: () -> Content) -> some View {
            HStack(spacing: 40) {
                VStack(alignment: .leading, spacing: 22) {
                    HStack(spacing: 10) {
                        OrbView(snapshot: .normal, emphasized: true, batteryRingTint: true).frame(width: 30, height: 30)
                        Text("FuseBar").font(.system(size: 24, weight: .semibold))
                    }.foregroundStyle(Color(red: 0.04, green: 0.36, blue: 0.78))
                    Text(headline).font(.system(size: 52, weight: .bold)).tracking(-1.4).lineSpacing(3)
                        .foregroundStyle(Color(red: 0.08, green: 0.10, blue: 0.14))
                    Text(detail).font(.system(size: 20)).foregroundStyle(.secondary).lineSpacing(7)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 8) {
                        ForEach(pills, id: \.text) { pill in
                            Label(pill.text, systemImage: pill.symbol)
                                .font(.system(size: 13, weight: .medium))
                                .padding(.horizontal, 12).padding(.vertical, 7)
                                .background(Color.white.opacity(0.82), in: Capsule())
                                .overlay(Capsule().strokeBorder(Color.black.opacity(0.06)))
                                .foregroundStyle(Color(red: 0.16, green: 0.20, blue: 0.28))
                        }
                    }.padding(.top, 4)
                    Spacer(minLength: 0)
                    Text("macOS 14+  ·  Free, native, and local  ·  Five languages")
                        .font(.system(size: 13, weight: .medium)).foregroundStyle(.secondary)
                }
                .frame(width: 470, alignment: .leading)

                Spacer(minLength: 0)
                visual()
                    .frame(width: 786, height: 780, alignment: .center)
            }
            .padding(.horizontal, 72).padding(.vertical, 60)
            .frame(width: 1440, height: 900)
            .background(
                LinearGradient(colors: [Color(red: 0.96, green: 0.98, blue: 1.0), Color(red: 0.90, green: 0.95, blue: 0.98)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .environment(\.colorScheme, .light)
        }

        let slides: [(Slide, AnyView)] = [
            (Slide(file: "01-status.png",
                   headline: "Every essential.\nOne compact ring.",
                   detail: "Battery, Wi-Fi, Bluetooth, sound, and input sources in one calm menu bar panel — with focused side menus when you need control.",
                   pills: [("menubar.rectangle", "One 28 pt entry"), ("slider.horizontal.3", "Side controls"), ("eye", "Glanceable status")]),
             AnyView(HStack(alignment: .top, spacing: 18) {
                 card(PopoverView(store: store, preview: true, onQuickAction: { _ in }, onOpenApplication: { _ in }, shelf: shelf))
                 card(PopoverView(store: store, initialPage: .wifi, preview: true, isSubmenu: true))
             }.scaleEffect(1.12))),
            (Slide(file: "02-search.png",
                   headline: "Type once.\nSkip the hunt.",
                   detail: "Search apps by name, initials, or pinyin. Switch sound outputs and connect Bluetooth devices from the same field.",
                   pills: [("magnifyingglass", "Apps & pinyin"), ("speaker.wave.2", "Audio outputs"), ("headphones", "Bluetooth")]),
             AnyView(HStack(alignment: .top, spacing: 18) {
                 card(PopoverView(store: store, preview: true, initialQuery: "studio",
                                  onQuickAction: { _ in }, onOpenApplication: { _ in }, shelf: shelf))
                 card(PopoverView(store: store, initialPage: .sound, preview: true, isSubmenu: true))
             }.scaleEffect(1.12))),
            (Slide(file: "03-preferences.png",
                   headline: "One ring.\nYour rules.",
                   detail: "Choose the center icon, ring metrics, bottom slot, and global shortcut. Every preference stays on your Mac.",
                   pills: [("gearshape", "Native settings"), ("bolt.fill", "Quick shortcut"), ("lock.shield", "Local data")]),
             AnyView(card(SettingsView(store: store, tab: .general, preview: true), radius: 14)
                 .frame(width: 540, height: 700)
                 .scaleEffect(1.04)))
        ]

        for (slide, visual) in slides {
            let root = canvas(headline: slide.headline, detail: slide.detail, pills: slide.pills) { visual }
            let size = NSSize(width: 1440, height: 900)
            let hosting = NSHostingView(rootView: root)
            let origin = NSPoint(x: 100, y: 120)
            let window = PreviewWindow(contentRect: CGRect(origin: origin, size: size), styleMask: .borderless,
                                       backing: .buffered, defer: false)
            window.appearance = NSAppearance(named: .aqua)
            window.ignoresMouseEvents = true
            window.contentView = hosting
            window.setContentSize(size)
            hosting.setFrameSize(size)
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            window.orderFrontRegardless()
            window.makeKey()
            RunLoop.main.run(until: Date().addingTimeInterval(0.35))
            hosting.layoutSubtreeIfNeeded()
            let rect = hosting.bounds
            guard let bitmap = hosting.bitmapImageRepForCachingDisplay(in: rect) else {
                window.orderOut(nil)
                throw NSError(domain: "FuseBarStorePreview", code: 1, userInfo: [NSLocalizedDescriptionKey: "Could not render \(slide.file)"])
            }
            hosting.cacheDisplay(in: rect, to: bitmap)
            guard let data = bitmap.representation(using: .png, properties: [:]), !data.isEmpty else {
                window.orderOut(nil)
                throw NSError(domain: "FuseBarStorePreview", code: 1, userInfo: [NSLocalizedDescriptionKey: "Could not render \(slide.file)"])
            }
            window.orderOut(nil)
            try data.write(to: output.appendingPathComponent(slide.file))
            print("\(slide.file): \(bitmap.pixelsWide)x\(bitmap.pixelsHigh)")
        }
        // Remove filenames from the obsolete 1.0 / 1.5 slide set so stale renders do not linger.
        for legacy in ["02-preferences.png", "03-guide.png"] {
            try? FileManager.default.removeItem(at: output.appendingPathComponent(legacy))
        }
        store.stop()
    }
}
