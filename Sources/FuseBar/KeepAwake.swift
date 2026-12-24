import IOKit.pwr_mgt
import SwiftUI

enum AwakePreset: String, CaseIterable {
    case indefinite, h1, h5, until

    var minutes: Int? {
        switch self {
        case .h1: return 60
        case .h5: return 300
        case .indefinite, .until: return nil
        }
    }

    var title: String {
        switch self {
        case .indefinite: return L("不限时")
        case .until: return L("直到…")
        default: return BatteryDetails.duration(minutes ?? 0)
        }
    }
}

enum AwakeEndReason: Equatable {
    case user, timer, thermal, remoteStop
    /// App exit: the session stays remembered so the next launch can resume it.
    case exit

    /// Why a session ended on its own; nil when the user stopped it.
    var notice: String? {
        switch self {
        case .user, .exit: return nil
        case .timer: return L("已到设定时间，保持唤醒已停止。")
        case .thermal: return L("Mac 温度过高，保持唤醒已停止。")
        case .remoteStop: return L("已通过链接远程停止，保持唤醒已关闭。")
        }
    }
}

/// An active keep-awake session as the orb and rows see it; `endsAt == nil` is indefinite.
struct AwakeStatus: Equatable {
    var endsAt: Date?
    /// "Until 14:30" or "No time limit": constant for the whole session, so tooltips never go stale.
    var until: String {
        endsAt.map { L("至 %@", Self.clock($0)) } ?? L("不限时")
    }

    func remaining(now: Date = Date()) -> String {
        endsAt.map { L("剩余 %@", BatteryDetails.duration(max(1, Int(ceil($0.timeIntervalSince(now) / 60))))) } ?? L("不限时")
    }

    static func clock(_ date: Date) -> String {
        date.formatted(Date.FormatStyle(date: .omitted, time: .shortened).locale(L10n.locale))
    }

    /// The next time the wall clock reads the hour and minute of `time`.
    static func nextOccurrence(of time: Date, after now: Date = Date(), calendar: Calendar = .current) -> Date {
        calendar.nextDate(after: now, matching: calendar.dateComponents([.hour, .minute], from: time),
                          matchingPolicy: .nextTime) ?? now.addingTimeInterval(86_400)
    }
}

/// IOPM display-sleep assertion held for one session, like Caffeine: the screen stays on, so the system stays awake too. Lid close still sleeps.
/// The assertions belong to this process, so the system drops them on exit.
@MainActor
final class KeepAwake: ObservableObject {
    @Published private(set) var status: AwakeStatus?
    /// The chosen duration: the running session's, or the one the next start uses.
    @Published private(set) var preset: AwakePreset
    /// Time of day for `.until`; its next occurrence is the end when that preset starts.
    @Published var untilTime: Date {
        didSet {
            defaults.set(untilTime, forKey: "keepAwakeUntil")
            if status != nil, preset == .until { start(.until) }
        }
    }
    @Published private(set) var lastEnd: AwakeEndReason?
    private let defaults: UserDefaults
    private var assertions: [IOPMAssertionID] = []
    private var timer: Timer?
    /// The remembered session is resumed once, on the first battery read; never under XCTest.
    private var resumed = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil

    init(defaults: UserDefaults) {
        self.defaults = defaults
        preset = AwakePreset(rawValue: defaults.string(forKey: "keepAwakePreset") ?? "") ?? .indefinite
        untilTime = defaults.object(forKey: "keepAwakeUntil") as? Date ?? Date().addingTimeInterval(3600)
        NotificationCenter.default.addObserver(forName: ProcessInfo.thermalStateDidChangeNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.check() }
        }
    }

    /// Only stop is reachable by URL: any web page can open one, so a start URL would let it keep a Mac awake in a bag.
    nonisolated static func isRemoteStop(_ url: URL) -> Bool {
        url.scheme?.lowercased() == "fusebar" && url.host?.lowercased() == "awake" && url.path == "/stop"
    }

    /// A session that was active when the app last quit resumes unless its end has passed.
    nonisolated static func shouldResume(wasActive: Bool, endsAt: Date?, now: Date) -> Bool {
        wasActive && (endsAt.map { $0 > now } ?? true)
    }

    /// First match wins; the order is timer, then heat.
    nonisolated static func endReason(now: Date, endsAt: Date?, thermalState: ProcessInfo.ThermalState) -> AwakeEndReason? {
        if let endsAt, now >= endsAt { return .timer }
        if thermalState.rawValue >= ProcessInfo.ThermalState.serious.rawValue { return .thermal }
        return nil
    }

    /// Starts (or restarts) a session. `until` overrides the end for `.until`. False if the system refused the assertion.
    @discardableResult
    func start(_ preset: AwakePreset, until: Date? = nil) -> Bool {
        let endsAt = preset == .until ? until ?? AwakeStatus.nextOccurrence(of: untilTime) : preset.minutes.map { Date().addingTimeInterval(Double($0) * 60) }
        self.preset = preset
        defaults.set(preset.rawValue, forKey: "keepAwakePreset")
        return begin(endsAt)
    }

    @discardableResult
    private func begin(_ endsAt: Date?) -> Bool {
        guard hold() else { stop(); return false }
        defaults.set(true, forKey: "keepAwakeActive")
        defaults.set(endsAt, forKey: "keepAwakeEndsAt")
        lastEnd = nil
        status = AwakeStatus(endsAt: endsAt)
        timer?.invalidate()
        timer = endsAt.map { end in
            let timer = Timer(fire: end, interval: 0, repeats: false) { [weak self] _ in Task { @MainActor in self?.check() } }
            RunLoop.main.add(timer, forMode: .common)
            return timer
        }
        check()
        return status != nil
    }

    func stop(_ reason: AwakeEndReason = .user) {
        if reason != .exit { defaults.removeObject(forKey: "keepAwakeActive") }
        release()
        timer?.invalidate()
        timer = nil
        guard status != nil else { return }
        status = nil
        lastEnd = reason
    }

    /// Called on the store's first battery read, which is when the remembered session resumes.
    func batteryChanged() {
        if !resumed { resumed = true; resume() }
        check()
    }

    private func resume() {
        let endsAt = defaults.object(forKey: "keepAwakeEndsAt") as? Date
        guard Self.shouldResume(wasActive: defaults.bool(forKey: "keepAwakeActive"), endsAt: endsAt, now: Date()) else {
            defaults.removeObject(forKey: "keepAwakeActive")
            return
        }
        begin(endsAt)
    }

    private func check() {
        guard let status, let reason = Self.endReason(
            now: Date(), endsAt: status.endsAt, thermalState: ProcessInfo.processInfo.thermalState) else { return }
        stop(reason)
    }

    private func hold() -> Bool {
        release()
        var id = IOPMAssertionID(0)
        guard IOPMAssertionCreateWithName(kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString, IOPMAssertionLevel(kIOPMAssertionLevelOn),
                                          "FuseBar keep awake" as CFString, &id) == kIOReturnSuccess else { return false }
        assertions = [id]
        return true
    }

    private func release() {
        assertions.forEach { IOPMAssertionRelease($0) }
        assertions = []
    }
}

struct KeepAwakePanel: View {
    @ObservedObject var awake: KeepAwake
    var isSubmenu = false

    /// One choice of the single list; nil is Off. The checkmark follows the running session, not the remembered preset.
    private func row(_ preset: AwakePreset?, now: Date) -> some View {
        let status = awake.status
        let current = (status == nil ? nil : awake.preset) == preset
        let detail = current ? status.flatMap { $0.endsAt == nil ? nil : $0.remaining(now: now) + (preset == .until ? "" : " · " + $0.until) } : nil
        return MenuListRow(action: { if let preset { awake.start(preset) } else { awake.stop() } }, selected: current,
                           verticalPadding: 7,
                           leading: { EmptyView() },
                           title: {
                               VStack(alignment: .leading, spacing: 2) {
                                   Text(preset?.title ?? L("关闭")).font(.system(size: 13))
                                   if let detail { Text(detail).font(.caption).foregroundStyle(.secondary) }
                               }
                           },
                           trailing: {
                               if current {
                                   Image(systemName: "checkmark").font(.system(size: 12, weight: .semibold))
                                       .foregroundStyle(Color.accentColor).accessibilityHidden(true)
                               }
                           })
    }

    var body: some View {
        VStack(spacing: 0) {
            SystemMenuHeader(title: L("保持唤醒"), closesSubmenu: isSubmenu) {
                Text(awake.status == nil ? L("已关闭") : L("已开启"))
                    .font(.system(size: 11)).foregroundStyle(.secondary)
            }
            if awake.status == nil, let notice = awake.lastEnd?.notice { MenuNotice(text: notice, error: true).padding(.top, 4) }
            TimelineView(.periodic(from: .now, by: 30)) { context in
                VStack(spacing: 2) {
                    row(nil, now: context.date)
                    ForEach(AwakePreset.allCases, id: \.self) { preset in
                        row(preset, now: context.date)
                        if preset == .until, awake.status != nil, awake.preset == .until {
                            HStack {
                                Text(L("直到")).font(.system(size: 12)).foregroundStyle(.secondary)
                                Spacer(minLength: 8)
                                DatePicker("", selection: $awake.untilTime, displayedComponents: .hourAndMinute)
                                    .labelsHidden().datePickerStyle(.field)
                                    .accessibilityLabel(L("直到"))
                            }.padding(.horizontal, 8).padding(.vertical, 6)
                        }
                    }
                }.padding(8)
            }
        }.padding(.bottom, 4)
    }
}
