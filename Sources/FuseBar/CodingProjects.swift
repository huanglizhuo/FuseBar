import AppKit
import UniformTypeIdentifiers
import SwiftUI

struct CodingProject: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var folder: Data?
    var folderName: String?
    var preview: String
    var repository: String
    /// Bundle identifier of the app that opens the folder; nil opens it in Finder.
    var opener: String?

    /// Developer apps offered as folder openers when installed; any other app can be chosen.
    static let knownOpeners = ["com.microsoft.VSCode", "com.todesktop.230313mzl4w4u92", "com.exafunction.windsurf", "dev.zed.Zed",
                               "com.apple.dt.Xcode", "com.sublimetext.4", "com.panic.Nova", "com.barebones.bbedit",
                               "com.jetbrains.intellij", "com.jetbrains.intellij.ce", "com.jetbrains.pycharm", "com.jetbrains.pycharm.ce",
                               "com.jetbrains.WebStorm", "com.google.android.studio", "com.apple.Terminal", "com.googlecode.iterm2",
                               "com.mitchellh.ghostty", "dev.warp.Warp-Stable", "net.kovidgoyal.kitty", "com.github.wez.wezterm"]

    /// Installed known openers, plus the current choice when it came from "Other app…".
    static func openerChoices(current: String?, installed: (String) -> Bool) -> [String] {
        let choices = knownOpeners.filter(installed)
        guard let current, !choices.contains(current) else { return choices }
        return choices + [current]
    }

    static func openerName(_ id: String) -> String {
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) else { return id }
        let name = FileManager.default.displayName(atPath: url.path)
        return name.hasSuffix(".app") ? String(name.dropLast(4)) : name
    }

    static func webURL(_ text: String) -> URL? {
        guard let parts = URLComponents(string: text.trimmingCharacters(in: .whitespacesAndNewlines)),
              let scheme = parts.scheme?.lowercased(), ["http", "https"].contains(scheme),
              let host = parts.host, !host.isEmpty, parts.user == nil, parts.password == nil else { return nil }
        return parts.url
    }
    var valid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            (preview.isEmpty || Self.webURL(preview) != nil) &&
            (repository.isEmpty || Self.webURL(repository) != nil)
    }
}

@MainActor
final class CodingProjects: ObservableObject {
    @Published private(set) var items: [CodingProject] = []
    @Published var selectedID: UUID? { didSet { defaults.set(selectedID?.uuidString, forKey: "selectedCodingProject") } }
    @Published var error: String?
    private let defaults: UserDefaults
    var current: CodingProject? { items.first { $0.id == selectedID } }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: "codingProjects") {
            do { items = try JSONDecoder().decode([CodingProject].self, from: data) }
            catch { self.error = L("项目配置无法读取，请重新添加。") }
        }
        let saved = defaults.string(forKey: "selectedCodingProject").flatMap(UUID.init(uuidString:))
        selectedID = items.contains { $0.id == saved } ? saved : items.first?.id
    }
    @discardableResult func save(_ project: CodingProject) -> Bool {
        guard project.valid else { error = L("请输入项目名和有效的 HTTP(S) 地址，不可包含账号密码。"); return false }
        var updated = items
        if let index = updated.firstIndex(where: { $0.id == project.id }) { updated[index] = project }
        else { updated.append(project) }
        do {
            let data = try JSONEncoder().encode(updated)
            defaults.set(data, forKey: "codingProjects")
            items = updated; selectedID = project.id; error = nil
            return true
        } catch { self.error = L("无法保存项目。"); return false }
    }
    func remove(_ id: UUID) {
        let updated = items.filter { $0.id != id }
        guard let data = try? JSONEncoder().encode(updated) else { error = L("无法保存项目。"); return }
        defaults.set(data, forKey: "codingProjects")
        items = updated
        if selectedID == id { selectedID = items.first?.id }
        error = nil
    }
    func chooseFolder() -> (Data, String)? {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true; panel.canChooseFiles = false
        panel.title = L("选择项目目录")
        guard SystemPanelPresentation.shared.run(panel) == .OK, let url = panel.url else { return nil }
        do {
            return (try ScopedBookmark.readScope(for: url), url.lastPathComponent)
        } catch { self.error = L("无法授权目录，请重新选择。"); return nil }
    }
    func openFolder(_ project: CodingProject) {
        guard let bookmark = project.folder else { return }
        do {
            let resolved = try ScopedBookmark.resolve(bookmark)
            let url = resolved.url
            guard url.startAccessingSecurityScopedResource() else { error = L("目录授权失效，请编辑项目并重新选择。"); return }
            // A stale scope is not silently used; the edit action gives a clear recovery path.
            guard !resolved.stale else { url.stopAccessingSecurityScopedResource(); error = L("目录授权失效，请编辑项目并重新选择。"); return }
            let finished: @Sendable (NSRunningApplication?, Error?) -> Void = { [weak self] _, failure in
                url.stopAccessingSecurityScopedResource()
                Task { @MainActor in self?.error = failure == nil ? nil : L("无法打开项目入口，请检查路径或默认应用。") }
            }
            guard let opener = project.opener else { NSWorkspace.shared.open(url, configuration: .init(), completionHandler: finished); return }
            // An uninstalled opener is reported, not silently replaced by Finder.
            guard let app = NSWorkspace.shared.urlForApplication(withBundleIdentifier: opener) else {
                url.stopAccessingSecurityScopedResource()
                error = L("找不到打开方式应用，请编辑项目重新选择。")
                return
            }
            NSWorkspace.shared.open([url], withApplicationAt: app, configuration: .init(), completionHandler: finished)
        } catch { self.error = L("目录授权失效，请编辑项目并重新选择。") }
    }
    func chooseOpener() -> String? {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.application]
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.title = L("选择打开项目目录的应用")
        guard SystemPanelPresentation.shared.run(panel) == .OK, let url = panel.url else { return nil }
        guard let id = Bundle(url: url)?.bundleIdentifier else { error = L("所选应用没有可用的标识，请选择其他应用。"); return nil }
        return id
    }
    /// The project's main entry: its folder, else the preview, else the repository.
    func open(_ project: CodingProject) {
        if project.folder != nil { openFolder(project) }
        else if !project.preview.isEmpty { openWeb(project.preview) }
        else if !project.repository.isEmpty { openWeb(project.repository) }
    }
    func openWeb(_ text: String) {
        guard let url = CodingProject.webURL(text) else { error = L("请输入项目名和有效的 HTTP(S) 地址，不可包含账号密码。"); return }
        error = NSWorkspace.shared.open(url) ? nil : L("无法打开项目入口，请检查路径或默认应用。")
    }
}

struct ProjectEditorView: View {
    @ObservedObject var projects: CodingProjects
    @State private var draft = CodingProject(name: "", preview: "", repository: "")
    @State private var savedDraft: CodingProject?

    var body: some View {
        Form {
            Section {
                if !projects.items.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(projects.items) { project in
                                Button(project.name) { draft = project; projects.error = nil; savedDraft = nil }
                                    .font(.system(size: 12)).lineLimit(1).fixedSize()
                                    .buttonStyle(MenuButtonStyle(selected: draft.id == project.id, inset: 5))
                            }
                            newButton
                        }.padding(2)
                    }
                } else {
                    newButton
                }
            }

            Section {
                TextField(L("项目名称"), text: $draft.name).accessibilityLabel(L("项目名称"))
                VStack(alignment: .leading, spacing: 4) {
                    Text(L("目录")).font(.caption).foregroundStyle(.secondary)
                    HStack(spacing: 8) {
                        Button(L("选择项目目录")) {
                            if let (bookmark, name) = projects.chooseFolder() {
                                draft.folder = bookmark; draft.folderName = name
                            }
                        }.controlSize(.small).fixedSize()
                        Text(draft.folderName ?? "—").font(.caption)
                            .foregroundStyle(draft.folderName == nil ? .secondary : .primary)
                            .lineLimit(1).truncationMode(.tail)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        if draft.folder != nil {
                            Button { draft.folder = nil; draft.folderName = nil } label: {
                                Image(systemName: "minus.circle").font(.system(size: 12, weight: .medium))
                                    .frame(width: 28, height: 28)
                            }.buttonStyle(MenuButtonStyle())
                                .help(L("移除目录入口")).accessibilityLabel(L("移除目录入口"))
                        }
                    }
                }
                HStack(spacing: 8) {
                    Picker(L("打开方式"), selection: $draft.opener) {
                        Text("Finder").tag(String?.none)
                        ForEach(CodingProject.openerChoices(current: draft.opener, installed: {
                            NSWorkspace.shared.urlForApplication(withBundleIdentifier: $0) != nil
                        }), id: \.self) { Text(CodingProject.openerName($0)).tag(Optional($0)) }
                    }
                    Button(L("其他应用…")) { if let id = projects.chooseOpener() { draft.opener = id } }
                        .controlSize(.small).fixedSize()
                }
            }

            Section {
                TextField(L("预览"), text: $draft.preview, prompt: Text(L("预览地址，例如 http://localhost:3000")))
                    .accessibilityLabel(L("预览"))
                TextField(L("仓库"), text: $draft.repository, prompt: Text(L("仓库地址，例如 https://github.com/…")))
                    .accessibilityLabel(L("仓库"))
                if let error = projects.error {
                    HStack(alignment: .top, spacing: 6) {
                        Image(systemName: "exclamationmark.circle.fill").foregroundStyle(.red)
                            .accessibilityHidden(true)
                        Text(error).foregroundStyle(.red).fixedSize(horizontal: false, vertical: true)
                    }.font(.system(size: 11)).padding(.vertical, 2)
                }
            } footer: {
                Text(L("仅打开你保存的入口。不会运行命令、启动服务器或恢复应用会话。"))
            }

            Section {
                HStack(spacing: 12) {
                    if projects.items.contains(where: { $0.id == draft.id }) {
                        Button(role: .destructive) {
                            projects.remove(draft.id)
                            draft = CodingProject(name: "", preview: "", repository: "")
                            savedDraft = nil
                        } label: { Text(L("移除项目")) }
                    }
                    Spacer()
                    if savedDraft == draft {
                        Label(L("已保存"), systemImage: "checkmark.circle.fill")
                            .font(.caption).foregroundStyle(.green)
                    }
                    Button(L("保存"), action: saveDraft).buttonStyle(.borderedProminent)
                }
            } footer: {
                Text(L("移除项目只删除此处配置，不删除文件。"))
            }
        }
        .formStyle(.grouped)
        .textFieldStyle(.roundedBorder)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .onAppear { if let current = projects.current { draft = current } }
    }

    private var newButton: some View {
        Button { newDraft() } label: { Label(L("新建"), systemImage: "plus").lineLimit(1) }
            .font(.system(size: 12)).fixedSize()
            .buttonStyle(MenuButtonStyle(inset: 5))
    }

    private func newDraft() {
        draft = CodingProject(name: "", preview: "", repository: "")
        projects.error = nil
        savedDraft = nil
    }

    private func saveDraft() {
        var trimmed = draft
        trimmed.name = trimmed.name.trimmingCharacters(in: .whitespacesAndNewlines)
        trimmed.preview = trimmed.preview.trimmingCharacters(in: .whitespacesAndNewlines)
        trimmed.repository = trimmed.repository.trimmingCharacters(in: .whitespacesAndNewlines)
        if projects.save(trimmed) {
            draft = trimmed
            savedDraft = trimmed
        }
    }
}
