import SwiftUI
import XCTest
@testable import FuseBar

final class EnergyTests: XCTestCase {
    private func id(_ pid: pid_t, start: UInt64 = 1) -> EnergyProcess.ID { .init(pid: pid, start: start) }
    private func process(_ path: String, watts: Double = 0, awake: String? = nil, playing: Bool = false) -> EnergyProcess {
        EnergyProcess(id: id(7), path: path, usage: EnergyUsage(watts: watts, cores: watts / 2.4), awakeReason: awake, playing: playing)
    }
    private func app(_ name: String, _ processes: [EnergyProcess], quittable: Bool = true) -> EnergyApp {
        EnergyApp(id: name, name: name, bundleURL: nil,
                  application: quittable ? ShelfApplication(id: name, name: name, url: nil, running: true) : nil, processes: processes)
    }

    func testUsageAveragesTheWindowAndNeverInheritsAReusedPid() {
        let samples = [
            EnergyModel.Sample(time: 0, counters: [id(1): .init(nanojoules: 5_000_000_000, cpuNanoseconds: 0), id(2): .init(nanojoules: 9_000_000_000, cpuNanoseconds: 0)]),
            EnergyModel.Sample(time: 10, counters: [id(1): .init(nanojoules: 25_000_000_000, cpuNanoseconds: 5_000_000_000),
                                                    id(2, start: 2): .init(nanojoules: 1_000_000_000, cpuNanoseconds: 0)])]
        let usage = EnergyModel.usage(samples)
        XCTAssertEqual(usage[id(1)], EnergyUsage(watts: 2, cores: 0.5))
        XCTAssertEqual(usage[id(2, start: 2)]?.watts, 0)
        XCTAssertNil(usage[id(2)])
        XCTAssertTrue(EnergyModel.usage([samples[0]]).isEmpty)
        let long = stride(from: 0.0, through: 100, by: 5).map { EnergyModel.Sample(time: $0, counters: [:]) }
        XCTAssertEqual(EnergyModel.trimmed(long).map(\.time).first, 40)
    }

    func testHelpersRollUpToTheirApp() {
        let helper = "/Applications/Chrome.app/Contents/Frameworks/Helper.app/Contents/MacOS/Helper"
        XCTAssertEqual(EnergyModel.bundlePath(of: helper, running: ["/Applications/Chrome.app"]), "/Applications/Chrome.app")
        XCTAssertEqual(EnergyModel.bundlePath(of: helper, running: []), "/Applications/Chrome.app")
        let simulator = "/Applications/Xcode.app/Contents/Developer/Applications/Simulator.app"
        XCTAssertEqual(EnergyModel.bundlePath(of: simulator + "/Contents/MacOS/Simulator", running: ["/Applications/Xcode.app", simulator]), simulator)
        XCTAssertNil(EnergyModel.bundlePath(of: "/usr/local/bin/node", running: []))
    }

    func testOnlyUserCommandsCanBeEnded() {
        XCTAssertTrue(process("/opt/homebrew/bin/node").isCommand)
        XCTAssertTrue(process("/usr/bin/caffeinate").isCommand)
        XCTAssertTrue(process("/opt/homebrew/Frameworks/Python.framework/Versions/3.14/Resources/Python.app/Contents/MacOS/Python").isCommand)
        for path in ["", "/usr/libexec/trustd", "/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS.simruntime/usr/libexec/backboardd", "/System/Library/CoreServices/Finder.app/Contents/MacOS/Finder", "/Applications/A.app/Contents/MacOS/A"] {
            XCTAssertFalse(process(path).isCommand, path)
        }
        XCTAssertNotNil(EnergySampler.end(process("/opt/homebrew/bin/node")), "pid 7 did not start at 1")
    }

    func testAdvice() {
        let heavy = "/Applications/A.app/Contents/MacOS/A"
        func advice(_ app: EnergyApp, frontmost: String? = nil, observed: TimeInterval = 60) -> [EnergyAdvice] {
            EnergyModel.advice(EnergyReading(apps: [app], observed: observed), frontmostID: frontmost)
        }
        let busy = app("A", [process(heavy, watts: 3)])
        XCTAssertEqual(advice(busy), [EnergyAdvice(app: busy, process: nil, awakeReason: nil)])
        XCTAssertEqual(advice(busy, frontmost: "A"), [], "the app in use")
        XCTAssertEqual(advice(busy, observed: 10), [], "a short burst")
        XCTAssertEqual(advice(app("A", [process(heavy, watts: 3, playing: true)])), [], "playing sound")
        XCTAssertEqual(advice(app("A", [process(heavy, watts: 3)], quittable: false)), [], "part of macOS")
        XCTAssertEqual(advice(app("A", [process(heavy, watts: 0.2)])), [])
        XCTAssertEqual(advice(app("A", [process(heavy, awake: "Call")]), observed: 0).first?.awakeReason, "Call")
        // A runaway command is named itself, even in the terminal being used, so the terminal is not quit for it.
        let node = process("/opt/homebrew/bin/node", watts: 3)
        XCTAssertEqual(advice(app("Terminal", [node]), frontmost: "Terminal").first?.process, node)
    }

    func testRowsStayPutWhileHovering() {
        let apps = ["c", "a", "b"].map { app($0, []) }
        XCTAssertEqual(EnergyModel.steady(apps, keeping: ["a", "gone", "b"], limit: 3).map(\.id), ["a", "b", "c"])
        XCTAssertEqual(EnergyModel.steady(apps, keeping: [], limit: 2).map(\.id), ["c", "a"])
    }

    func testSamplerMeasuresThisProcess() async throws {
        let sampler = EnergySampler()
        _ = await sampler.read()
        let end = Date().addingTimeInterval(0.5)
        while Date() < end {}
        let reading = await sampler.read()
        let own = try XCTUnwrap(reading.apps.flatMap(\.processes).first { $0.id.pid == getpid() })
        XCTAssertGreaterThan(own.usage.cores, 0.3)
        XCTAssertNil(reading.apps.first { $0.processes.contains(own) }?.application, "FuseBar never offers to quit itself")
    }

    /// The panel must cost nothing once closed.
    @MainActor func testSamplingStopsWhenTheSubmenuCloses() async throws {
        let submenu = SideSubmenu()
        let window = NSWindow(contentRect: NSRect(x: 200, y: 300, width: 200, height: 200), styleMask: .borderless, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        let anchor = NSView(frame: NSRect(x: 0, y: 0, width: 100, height: 30))
        window.contentView?.addSubview(anchor)
        window.orderFront(nil)
        defer { window.close() }
        submenu.register(anchor, for: "energy")
        let monitor = EnergyMonitor(interval: .milliseconds(50))
        submenu.toggle("energy", content: AnyView(EnergyPanel(shelf: .shared, monitor: monitor)))
        try await Task.sleep(for: .seconds(1))
        XCTAssertGreaterThan(monitor.reading?.observed ?? 0, 0)
        submenu.close()
        try await Task.sleep(for: .milliseconds(300))
        let closed = monitor.reading?.observed
        try await Task.sleep(for: .milliseconds(500))
        XCTAssertEqual(monitor.reading?.observed, closed)
    }

    func testMigrationCopiesOldSettingsOnceWithoutOverwriting() throws {
        let suite = "FuseBarTests.SandboxMigration.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(suite + ".plist")
        defer { defaults.removePersistentDomain(forName: suite); try? FileManager.default.removeItem(at: file) }
        SandboxMigration.run(from: file, into: defaults, domain: suite)
        XCTAssertNil(defaults.object(forKey: SandboxMigration.doneKey), "no old settings: nothing to mark")
        func write(_ values: [String: Any]) throws {
            try PropertyListSerialization.data(fromPropertyList: values, format: .binary, options: 0).write(to: file)
        }
        defaults.set("new", forKey: "kept")
        try write(["kept": "old", "bookmark": Data([1, 2]), "list": ["a"]])
        SandboxMigration.run(from: file, into: defaults, domain: suite)
        XCTAssertEqual(defaults.string(forKey: "kept"), "new")
        XCTAssertEqual(defaults.data(forKey: "bookmark"), Data([1, 2]))
        XCTAssertEqual(defaults.stringArray(forKey: "list"), ["a"])
        defaults.removeObject(forKey: "list")
        SandboxMigration.run(from: file, into: defaults, domain: suite)
        XCTAssertNil(defaults.object(forKey: "list"), "a setting removed later does not come back")
    }
}
