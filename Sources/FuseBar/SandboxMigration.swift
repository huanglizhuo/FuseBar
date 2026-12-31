import Foundation

/// Versions up to 1.6.3 ran in the App Sandbox, which kept their settings in a container.
/// Without the sandbox macOS looks elsewhere, so the old settings are copied over once.
enum SandboxMigration {
    static let doneKey = "migratedFromSandbox"

    static func run() {
        guard ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] == nil,
              let id = Bundle.main.bundleIdentifier else { return }
        run(from: FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Containers/\(id)/Data/Library/Preferences/\(id).plist"),
            into: .standard, domain: id)
    }

    /// The old file is left in place. If it cannot be read, nothing is marked done and the next launch tries again.
    static func run(from file: URL, into defaults: UserDefaults, domain: String) {
        let current = defaults.persistentDomain(forName: domain) ?? [:]
        guard current[doneKey] == nil, let data = try? Data(contentsOf: file),
              let old = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] else { return }
        for (key, value) in old where current[key] == nil { defaults.set(value, forKey: key) }
        defaults.set(true, forKey: doneKey)
    }
}
