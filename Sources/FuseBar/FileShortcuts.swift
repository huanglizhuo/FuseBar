import AppKit
import SwiftUI

struct FileShortcut: Codable, Identifiable {
    let id: UUID
    let name: String
    var bookmark: Data
}

@MainActor
final class FileShortcuts: ObservableObject {
    @Published private(set) var items: [FileShortcut]
    @Published var error: String?
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        items = Self.load(defaults)
    }

    func reload() {
        items = Self.load(defaults)
    }

    private static func load(_ defaults: UserDefaults) -> [FileShortcut] {
        defaults.data(forKey: "fileShortcuts").flatMap { try? JSONDecoder().decode([FileShortcut].self, from: $0) } ?? []
    }

    func add(panel: NSOpenPanel = NSOpenPanel()) {
        panel.title = L("添加文件或文件夹到 FuseBar")
        panel.prompt = L("添加")
        panel.canChooseDirectories = true
        panel.canChooseFiles = true
        panel.allowsMultipleSelection = true
        guard SystemPanelPresentation.shared.run(panel) == .OK else { return }
        do {
            let additions = try panel.urls.map { url in
                FileShortcut(id: UUID(), name: url.lastPathComponent, bookmark: try ScopedBookmark.readScope(for: url))
            }
            let updated = items + additions
            defaults.set(try JSONEncoder().encode(updated), forKey: "fileShortcuts")
            items = updated
            error = nil
        } catch { self.error = L("无法保存快捷入口，请重新选择项目。") }
    }

    func remove(_ item: FileShortcut) {
        items.removeAll { $0.id == item.id }
        do { try save() } catch { self.error = L("无法保存快捷入口。") }
    }

    func open(_ item: FileShortcut) {
        do {
            let resolved = try ScopedBookmark.resolve(item.bookmark)
            let url = resolved.url
            guard url.startAccessingSecurityScopedResource() else {
                error = L("访问授权已失效，请移除此入口并重新添加。")
                return
            }
            if resolved.stale {
                do {
                    let bookmark = try ScopedBookmark.readScope(for: url)
                    if let index = items.firstIndex(where: { $0.id == item.id }) { items[index].bookmark = bookmark }
                    try save()
                } catch {
                    url.stopAccessingSecurityScopedResource()
                    self.error = L("无法更新访问授权，请重新添加此项目。")
                    return
                }
            }
            NSWorkspace.shared.open(url, configuration: .init()) { [weak self] _, error in
                url.stopAccessingSecurityScopedResource()
                Task { @MainActor in
                    self?.error = error == nil ? nil : L("无法打开项目，它可能已被移动、删除或无法访问。")
                }
            }
        } catch { self.error = L("快捷入口已失效，请移除并重新添加。") }
    }

    private func save() throws { defaults.set(try JSONEncoder().encode(items), forKey: "fileShortcuts") }
}

struct FileShortcutsView: View {
    @StateObject private var shortcuts = FileShortcuts()
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Spacer(minLength: 0)
                Button(L("添加…")) { shortcuts.add() }
                    .buttonStyle(.bordered).controlSize(.small)
            }
            if shortcuts.items.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "folder").font(.system(size: 22)).foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                    Text(L("还没有快捷入口，点击“添加”选择项目。"))
                        .font(.system(size: 12, weight: .medium)).foregroundStyle(.primary)
                        .multilineTextAlignment(.center)
                    Text(L("选择 Downloads、工作文件夹或常用文件，保存在本机。"))
                        .font(.caption).foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 16).padding(.vertical, 14)
                .frame(maxWidth: .infinity, minHeight: 112)
                .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 8))
            } else {
                Text(L("选择 Downloads、工作文件夹或常用文件，保存在本机。"))
                    .font(.caption).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                ScrollView {
                    VStack(spacing: 2) {
                        ForEach(shortcuts.items) { item in
                            HStack(spacing: 4) {
                                Button { shortcuts.open(item) } label: {
                                    Label(item.name, systemImage: "doc.on.doc")
                                        .font(.system(size: 13))
                                        .lineLimit(2).truncationMode(.tail)
                                        .padding(.horizontal, 6).padding(.vertical, 5)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .contentShape(Rectangle())
                                }.buttonStyle(MenuButtonStyle())
                                Button { shortcuts.remove(item) } label: {
                                    Image(systemName: "minus.circle").font(.system(size: 13))
                                        .frame(width: 28, height: 28)
                                }.buttonStyle(MenuButtonStyle())
                                    .accessibilityLabel(L("移除快捷入口 %@", item.name))
                            }
                        }
                    }
                }.frame(height: min(CGFloat(shortcuts.items.count) * 40, 280))
            }
            if let error = shortcuts.error {
                Text(error).font(.caption).foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(L("移除快捷入口不会删除文件。文件内容不会上传。"))
                .font(.caption).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }.padding(18)
    }
}
