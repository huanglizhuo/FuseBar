import AppKit
import CoreAudio
import Darwin
import IOKit
import IOKit.pwr_mgt

struct EnergyProcess: Identifiable, Equatable, Sendable {
    /// The start time keeps a reused pid from inheriting, or being ended as, another process.
    struct ID: Hashable, Sendable { let pid: pid_t; let start: UInt64 }
    let id: ID
    let path: String
    var usage = EnergyUsage()
    /// Why this process keeps the Mac awake, in the words it gave macOS.
    var awakeReason: String?
    var playing = false
    var name: String { (path as NSString).lastPathComponent }
    /// A user command such as node or python: it has no app to quit, but can be ended on its own.
    var isCommand: Bool {
        // Python itself runs from a bundle inside its framework, but is a command all the same.
        !path.isEmpty && (path.contains("/Python.framework/") || ![".app/", ".xpc/", ".appex/", ".framework/", ".simruntime/"].contains(where: path.contains))
            && !["/System/", "/usr/libexec/", "/usr/sbin/", "/sbin/", "/Library/Apple/"].contains(where: path.hasPrefix)
    }
}

/// Averages over the sampling window. `cores` is CPU time per second: 1 is one busy core.
struct EnergyUsage: Equatable, Sendable {
    var watts = 0.0
    var cores = 0.0
    static func + (a: Self, b: Self) -> Self { Self(watts: a.watts + b.watts, cores: a.cores + b.cores) }
}

struct EnergyApp: Identifiable, Equatable, Sendable {
    /// Bundle path, or the executable path for a process no app is responsible for.
    let id: String
    let name: String
    let bundleURL: URL?
    /// Present only when FuseBar may offer to quit it.
    let application: ShelfApplication?
    let processes: [EnergyProcess]
    var usage: EnergyUsage { processes.reduce(EnergyUsage()) { $0 + $1.usage } }
}

struct EnergyAdvice: Identifiable, Equatable, Sendable {
    let app: EnergyApp
    /// Set when a single command is the cause, so its host app (a terminal) is left alone.
    let process: EnergyProcess?
    /// nil means sustained high use.
    let awakeReason: String?
    var id: String { app.id + "#" + (process.map { String($0.id.pid) } ?? "") }
}

struct EnergyReading: Equatable, Sendable {
    var apps: [EnergyApp] = []
    var systemWatts: Double?
    /// False where macOS reports no per-process energy; ranking then falls back to CPU time.
    var measuresEnergy = true
    var observed: TimeInterval = 0
}

enum EnergyModel {
    struct Sample: Sendable {
        struct Counter: Equatable, Sendable { var nanojoules: UInt64; var cpuNanoseconds: UInt64 }
        let time: TimeInterval
        let counters: [EnergyProcess.ID: Counter]
    }
    static let window: TimeInterval = 60
    static let adviceDelay: TimeInterval = 30
    // ponytail: fixed thresholds from one M5 Pro (a busy core is about 2.4 W); tune per chip if advice proves noisy.
    static let heavyWatts = 1.0
    static let heavyCores = 0.4

    /// Drops samples that are no longer needed to cover the window.
    static func trimmed(_ samples: [Sample]) -> [Sample] {
        guard let now = samples.last?.time, let first = samples.lastIndex(where: { now - $0.time >= window }) else { return samples }
        return Array(samples[first...])
    }

    // ponytail: processes that start and exit between two samples are missed; catching them needs a privileged event stream.
    static func usage(_ samples: [Sample]) -> [EnergyProcess.ID: EnergyUsage] {
        guard let first = samples.first, let last = samples.last, last.time > first.time else { return [:] }
        let seconds = last.time - first.time
        return last.counters.reduce(into: [:]) { result, entry in
            guard let base = samples.lazy.compactMap({ $0.counters[entry.key] }).first else { return }
            func rate(_ field: KeyPath<Sample.Counter, UInt64>) -> Double {
                let (new, old) = (entry.value[keyPath: field], base[keyPath: field])
                return new > old ? Double(new - old) / 1e9 / seconds : 0
            }
            result[entry.key] = EnergyUsage(watts: rate(\.nanojoules), cores: rate(\.cpuNanoseconds))
        }
    }

    /// The app a path belongs to: the innermost running app, else the outermost bundle, so helpers roll up.
    static func bundlePath(of path: String, running: Set<String>) -> String? {
        var bundles: [String] = []
        var from = path.startIndex
        while let range = path.range(of: ".app/", range: from..<path.endIndex) {
            bundles.append(String(path[..<path.index(before: range.upperBound)]))
            from = range.upperBound
        }
        return bundles.last(where: running.contains) ?? bundles.first
    }

    static func sorted(_ apps: [EnergyApp], measuresEnergy: Bool) -> [EnergyApp] {
        apps.sorted {
            let (a, b) = (value($0.usage, measuresEnergy), value($1.usage, measuresEnergy))
            return a == b ? $0.id < $1.id : a > b
        }
    }
    static func value(_ usage: EnergyUsage, _ measuresEnergy: Bool) -> Double { measuresEnergy ? usage.watts : usage.cores }

    static func advice(_ reading: EnergyReading, frontmostID: String?) -> [EnergyAdvice] {
        func heavy(_ usage: EnergyUsage) -> Bool {
            reading.observed >= adviceDelay &&
                value(usage, reading.measuresEnergy) >= (reading.measuresEnergy ? heavyWatts : heavyCores)
        }
        return reading.apps.compactMap { app -> EnergyAdvice? in
            if let command = app.processes.first(where: { $0.isCommand && heavy($0.usage) }) {
                return EnergyAdvice(app: app, process: command, awakeReason: nil)
            }
            if let command = app.processes.first(where: { $0.isCommand && $0.awakeReason != nil }) {
                return EnergyAdvice(app: app, process: command, awakeReason: command.awakeReason)
            }
            // The app in use, and one that is playing sound, are doing what the user asked for.
            guard let target = app.application, target.id != frontmostID, !app.processes.contains(where: \.playing) else { return nil }
            if heavy(app.usage) { return EnergyAdvice(app: app, process: nil, awakeReason: nil) }
            guard let reason = app.processes.lazy.compactMap(\.awakeReason).first else { return nil }
            return EnergyAdvice(app: app, process: nil, awakeReason: reason)
        }
    }

    /// Keeps rows the pointer may be about to click where they are, then fills up with the rest.
    static func steady<Item: Identifiable>(_ items: [Item], keeping ids: [Item.ID], limit: Int) -> [Item] {
        let byID = Dictionary(items.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let kept = Set(ids)
        return Array((ids.compactMap { byID[$0] } + items.filter { !kept.contains($0.id) }).prefix(limit))
    }
}

/// Lives as long as the energy panel. Nothing is sampled while it is closed.
@MainActor
final class EnergyMonitor: ObservableObject {
    @Published private(set) var reading: EnergyReading?
    private let preview: Bool
    private let interval: Duration

    init(preview: Bool = false, interval: Duration = .seconds(5)) {
        self.preview = preview
        self.interval = interval
        if preview { reading = .preview }
    }

    /// Runs until the panel's task is cancelled. The first result comes early so the panel is not empty for long.
    func run() async {
        guard !preview else { return }
        let sampler = EnergySampler()
        _ = await sampler.read()
        var pause = min(interval, .seconds(1))
        while (try? await Task.sleep(for: pause)) != nil {
            reading = await sampler.read()
            pause = interval
        }
    }
}

actor EnergySampler {
    private var samples: [EnergyModel.Sample] = []

    func read() -> EnergyReading {
        // Uptime stops during sleep, as the counters do.
        samples = EnergyModel.trimmed(samples + [EnergyModel.Sample(time: ProcessInfo.processInfo.systemUptime, counters: Self.counters())])
        let usage = EnergyModel.usage(samples)
        let measures = usage.isEmpty || usage.values.contains { $0.watts > 0 }
        return EnergyReading(apps: EnergyModel.sorted(Self.apps(usage), measuresEnergy: measures),
                             systemWatts: SystemReader.systemWatts(), measuresEnergy: measures,
                             observed: samples.last!.time - samples[0].time)
    }

    /// Ends one command, provided the pid still belongs to the process that was shown.
    nonisolated static func end(_ process: EnergyProcess) -> String? {
        guard process.isCommand, let info = info(process.id.pid), info.ri_proc_start_abstime == process.id.start else {
            return L("这个进程已经结束。")
        }
        return kill(process.id.pid, SIGTERM) == 0 ? nil : L("macOS 不允许结束这个进程。")
    }

    private static let timebase: mach_timebase_info_data_t = {
        var info = mach_timebase_info_data_t()
        mach_timebase_info(&info)
        return info
    }()

    /// Only the user's own processes are readable; macOS refuses the rest.
    private static func info(_ pid: pid_t) -> rusage_info_v6? {
        var info = rusage_info_v6()
        let result = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) { proc_pid_rusage(pid, RUSAGE_INFO_V6, $0) }
        }
        return result == 0 ? info : nil
    }

    private static func counters() -> [EnergyProcess.ID: EnergyModel.Sample.Counter] {
        var pids = [pid_t](repeating: 0, count: Int(max(0, proc_listallpids(nil, 0))) + 64)
        let count = proc_listallpids(&pids, Int32(pids.count * MemoryLayout<pid_t>.stride))
        return pids.prefix(Int(max(0, count))).reduce(into: [:]) { result, pid in
            guard pid > 0, let info = info(pid) else { return }
            let ticks = Double(info.ri_user_time &+ info.ri_system_time)
            result[EnergyProcess.ID(pid: pid, start: info.ri_proc_start_abstime)] = .init(
                nanojoules: info.ri_energy_nj,
                cpuNanoseconds: UInt64(ticks * Double(timebase.numer) / Double(timebase.denom)))
        }
    }

    private static func path(_ pid: pid_t) -> String {
        var buffer = [CChar](repeating: 0, count: 4 * Int(MAXPATHLEN))
        return proc_pidpath(pid, &buffer, UInt32(buffer.count)) > 0 ? String(cString: buffer) : ""
    }

    /// Private, so looked up at run time: without it, commands and XPC services are listed on their own.
    private static let responsible: (@convention(c) (pid_t) -> pid_t)? =
        dlsym(UnsafeMutableRawPointer(bitPattern: -2), "responsibility_get_pid_responsible_for_pid")
            .map { unsafeBitCast($0, to: (@convention(c) (pid_t) -> pid_t).self) }

    private static func apps(_ usage: [EnergyProcess.ID: EnergyUsage]) -> [EnergyApp] {
        let running = NSWorkspace.shared.runningApplications.filter { !$0.isTerminated && $0.bundleURL != nil }
        let byPID = Dictionary(running.map { ($0.processIdentifier, $0) }, uniquingKeysWith: { first, _ in first })
        let regular = Set(running.filter { $0.activationPolicy == .regular }.compactMap { $0.bundleURL?.path })
        let awake = awakeReasons(), playing = playingPIDs()

        func bundle(_ pid: pid_t, _ path: String) -> String? {
            if let app = byPID[pid], app.activationPolicy == .regular { return app.bundleURL?.path }
            return EnergyModel.bundlePath(of: path, running: regular)
        }
        var groups: [String: [EnergyProcess]] = [:]
        var bundles = Set<String>()
        for (id, usage) in usage {
            let path = path(id.pid)
            guard !path.isEmpty else { continue }
            var owner = bundle(id.pid, path)
            if owner == nil, let parent = responsible?(id.pid), parent > 0, parent != id.pid { owner = bundle(parent, Self.path(parent)) }
            if let owner { bundles.insert(owner) }
            groups[owner ?? path, default: []].append(EnergyProcess(id: id, path: path, usage: usage,
                                                                    awakeReason: awake[id.pid], playing: playing.contains(id.pid)))
        }
        return groups.map { key, processes in
            let app = running.first { $0.bundleURL?.path == key }
            let url = bundles.contains(key) ? URL(fileURLWithPath: key) : nil
            let name = app?.localizedName ?? url.map { FileManager.default.displayName(atPath: $0.path) } ?? (key as NSString).lastPathComponent
            return EnergyApp(id: key, name: name.hasSuffix(".app") ? String(name.dropLast(4)) : name, bundleURL: url,
                             application: app.flatMap { quittable($0, name: name) },
                             processes: processes.sorted {
                                 ($0.usage.watts, $0.usage.cores, $1.id.pid) > ($1.usage.watts, $1.usage.cores, $0.id.pid)
                             })
        }
    }

    /// Finder, Dock and other parts of macOS are shown but never offered for quitting, nor is FuseBar.
    private static func quittable(_ app: NSRunningApplication, name: String) -> ShelfApplication? {
        guard let id = app.bundleIdentifier, id != Bundle.main.bundleIdentifier, let url = app.bundleURL,
              !["/System/Library/", "/Library/Apple/"].contains(where: url.path.hasPrefix) else { return nil }
        return ShelfApplication(id: id, name: name, url: url, running: true)
    }

    private static func awakeReasons() -> [pid_t: String] {
        var raw: Unmanaged<CFDictionary>?
        guard IOPMCopyAssertionsByProcess(&raw) == kIOReturnSuccess,
              let all = raw?.takeRetainedValue() as? [NSNumber: [[String: Any]]] else { return [:] }
        let types = ["PreventUserIdleSystemSleep", "PreventUserIdleDisplaySleep", "PreventSystemSleep", "NoIdleSleepAssertion", "NoDisplaySleepAssertion"]
        return all.reduce(into: [:]) { result, entry in
            for assertion in entry.value where types.contains(assertion["AssertType"] as? String ?? "") {
                // Daemons such as coreaudiod hold assertions for the app that caused them.
                let pid = (assertion["AssertionOnBehalfOfPID"] as? NSNumber ?? entry.key).int32Value
                result[pid] = assertion["AssertName"] as? String ?? ""
            }
        }
    }

    private static func playingPIDs() -> Set<pid_t> {
        let system = AudioObjectID(kAudioObjectSystemObject)
        var list = AudioObjectPropertyAddress(mSelector: kAudioHardwarePropertyProcessObjectList,
                                              mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(system, &list, 0, nil, &size) == noErr, size > 0 else { return [] }
        var objects = [AudioObjectID](repeating: 0, count: Int(size) / MemoryLayout<AudioObjectID>.stride)
        guard AudioObjectGetPropertyData(system, &list, 0, nil, &size, &objects) == noErr else { return [] }
        func value(_ object: AudioObjectID, _ selector: AudioObjectPropertySelector) -> Int32 {
            var address = AudioObjectPropertyAddress(mSelector: selector, mScope: kAudioObjectPropertyScopeGlobal,
                                                     mElement: kAudioObjectPropertyElementMain)
            var result: Int32 = 0, size = UInt32(MemoryLayout<Int32>.size)
            return AudioObjectGetPropertyData(object, &address, 0, nil, &size, &result) == noErr ? result : 0
        }
        return Set(objects.filter { value($0, kAudioProcessPropertyIsRunningOutput) != 0 }.map { value($0, kAudioProcessPropertyPID) })
    }
}

extension EnergyReading {
    /// Fixed sample for previews and tests; never shown in the running app.
    static let preview: EnergyReading = {
        func app(_ name: String, _ path: String, _ watts: Double, awake: String? = nil, command: String? = nil) -> EnergyApp {
            let url = URL(fileURLWithPath: path)
            var processes = [EnergyProcess(id: .init(pid: Int32(path.count), start: 1), path: path + "/Contents/MacOS/" + name,
                                           usage: EnergyUsage(watts: watts, cores: watts / 2.4), awakeReason: awake)]
            if let command { processes.insert(EnergyProcess(id: .init(pid: 900, start: 1), path: command, usage: EnergyUsage(watts: 1.9, cores: 0.8)), at: 0) }
            return EnergyApp(id: path, name: name, bundleURL: url,
                             application: path.hasPrefix("/System/Library/") ? nil : ShelfApplication(id: "preview." + name, name: name, url: url, running: true),
                             processes: processes)
        }
        let apps = [app("Safari", "/Applications/Safari.app", 2.6), app("Terminal", "/System/Applications/Utilities/Terminal.app", 0.2, command: "/usr/local/bin/node"),
                    app("Music", "/System/Applications/Music.app", 0.4), app("Finder", "/System/Library/CoreServices/Finder.app", 0.2),
                    app("Notes", "/System/Applications/Notes.app", 0.1, awake: "Video call")]
        return EnergyReading(apps: EnergyModel.sorted(apps, measuresEnergy: true), systemWatts: 18.4, observed: 60)
    }()
}
