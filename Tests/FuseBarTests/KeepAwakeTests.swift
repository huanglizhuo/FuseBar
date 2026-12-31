import XCTest
@testable import FuseBar

final class KeepAwakeTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_000_000)
    private func battery(_ level: Int, external: Bool = false) -> BatteryStatus {
        BatteryStatus(availability: .available, level: level, charging: external, externalPower: external)
    }
    private func reason(endsAt: Date? = nil, thermal: ProcessInfo.ThermalState = .nominal) -> AwakeEndReason? {
        KeepAwake.endReason(now: now, endsAt: endsAt, thermalState: thermal)
    }

    func testBadgePriorityPlacesKeepAwakeBetweenLowBatteryAndCharging() {
        var status = StatusSnapshot.normal
        status.keepAwake = AwakeStatus()
        status.battery = battery(16)
        status.sound.muted = true
        XCTAssertEqual(status.badge(IndicatorPreferences()), .lowBattery)
        status.battery = battery(80, external: true)
        XCTAssertEqual(status.badge(IndicatorPreferences()), .keepAwake)
        status.keepAwake = nil
        XCTAssertEqual(status.badge(IndicatorPreferences()), .charging)
    }

    func testKeepAwakeBadgeIgnoresIndicatorToggles() {
        var status = StatusSnapshot.normal
        status.keepAwake = AwakeStatus(endsAt: now.addingTimeInterval(600))
        let none = IndicatorPreferences(battery: false, wifi: false, bluetooth: false, sound: false)
        XCTAssertEqual(status.badge(none), .keepAwake)
        XCTAssertTrue(status.accessibilitySummary(none).contains(L("保持唤醒 · %@", status.keepAwake!.until)))
        status.keepAwake = AwakeStatus()
        XCTAssertEqual(status.headline(none), L("保持唤醒 · %@", L("不限时")))
    }

    func testOnlyAwakeStopURLIsAccepted() {
        for text in ["fusebar://awake/stop", "FUSEBAR://Awake/stop"] {
            XCTAssertTrue(KeepAwake.isRemoteStop(URL(string: text)!), text)
        }
        for text in ["fusebar://awake/start", "fusebar://awake/start?minutes=60", "fusebar://awake", "fusebar://awake/stop/start",
                     "fusebar://awake/stop/../start", "fusebar://other/stop", "fusebar:///stop", "https://awake/stop", "stop"] {
            XCTAssertFalse(KeepAwake.isRemoteStop(URL(string: text)!), text)
        }
    }

    func testEveryEndReasonButUserHasANotice() {
        XCTAssertNil(AwakeEndReason.user.notice)
        for reason in [AwakeEndReason.timer, .thermal, .remoteStop] {
            XCTAssertNotNil(reason.notice)
        }
    }

    func testResumeKeepsOnlyUnexpiredActiveSessions() {
        XCTAssertTrue(KeepAwake.shouldResume(wasActive: true, endsAt: nil, now: now))
        XCTAssertTrue(KeepAwake.shouldResume(wasActive: true, endsAt: now.addingTimeInterval(60), now: now))
        XCTAssertFalse(KeepAwake.shouldResume(wasActive: true, endsAt: now, now: now))
        XCTAssertFalse(KeepAwake.shouldResume(wasActive: true, endsAt: now.addingTimeInterval(-60), now: now))
        XCTAssertFalse(KeepAwake.shouldResume(wasActive: false, endsAt: nil, now: now))
        XCTAssertNil(AwakeEndReason.exit.notice)
    }

    func testEndReasons() {
        XCTAssertNil(reason())
        XCTAssertNil(reason(endsAt: now.addingTimeInterval(1)))
        XCTAssertEqual(reason(endsAt: now), .timer)
        XCTAssertNil(reason(thermal: .fair))
        XCTAssertEqual(reason(thermal: .serious), .thermal)
        XCTAssertEqual(reason(thermal: .critical), .thermal)
    }

    @MainActor
    func testUnknownPersistedPresetFallsBackToIndefinite() {
        let defaults = UserDefaults(suiteName: "FuseBarTests.KeepAwake")!
        defer { defaults.removePersistentDomain(forName: "FuseBarTests.KeepAwake") }
        for raw in ["m15", "h2", "", "nonsense"] {
            defaults.set(raw, forKey: "keepAwakePreset")
            XCTAssertEqual(KeepAwake(defaults: defaults).preset, .indefinite, raw)
        }
        defaults.set("h5", forKey: "keepAwakePreset")
        XCTAssertEqual(KeepAwake(defaults: defaults).preset, .h5)
    }

    func testUntilTimeIsTheNextOccurrence() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let evening = Date(timeIntervalSince1970: 1_700_000_000) // 2023-11-14 22:13 UTC
        let nine = calendar.date(from: DateComponents(year: 2000, month: 1, day: 1, hour: 9, minute: 30))!
        let next = AwakeStatus.nextOccurrence(of: nine, after: evening, calendar: calendar)
        XCTAssertEqual(calendar.dateComponents([.day, .hour, .minute, .second], from: next), DateComponents(day: 15, hour: 9, minute: 30, second: 0))
    }
}
