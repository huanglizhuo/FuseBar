import AppKit
import Combine
import CoreAudio
import CoreBluetooth
import CoreLocation
import Network
import IOKit.ps
import ServiceManagement

@MainActor
final class StatusStore: NSObject, ObservableObject, CBCentralManagerDelegate, CLLocationManagerDelegate {
    @Published private(set) var snapshot = StatusSnapshot()
    @Published var preferences: IndicatorPreferences {
        didSet {
            defaults.set(preferences.battery, forKey: "showBattery")
            defaults.set(preferences.batteryNumber, forKey: "showBatteryNumber")
            defaults.set(preferences.wifi, forKey: "showWiFi")
            defaults.set(preferences.bluetooth, forKey: "showBluetooth")
            defaults.set(preferences.sound, forKey: "showSound")
            defaults.set(preferences.center.rawValue, forKey: "centerIndicator")
            defaults.set(preferences.bottomIndicator.rawValue, forKey: "bottomIndicator")
            defaults.set(preferences.lowBatteryIcon, forKey: "lowBatteryIcon")
        }
    }
    @Published private(set) var networkNameAccess: NetworkNameAccess = .unknown
    /// True while the CoreLocation consent alert for network names awaits an answer.
    private(set) var networkNamePermissionInFlight = false
    @Published var errorMessage: String?
    @Published private(set) var loginEnabled = false
    @Published private(set) var loginNeedsApproval = false
    @Published private(set) var audioSelectionID: String?
    @Published private(set) var audioConnectionStage: AudioConnectionStage?
    @Published private(set) var audioOutputs: [AudioOutput] = []
    @Published private(set) var recentAudioOutputKeys: [String] = []
    @Published private(set) var audioBusy = false
    @Published private(set) var audioOutputsRefreshing = false
    private var audioOutputsRevision = 0
    let defaults: UserDefaults
    let keepAwake: KeepAwake
    private var awakeSubscription: AnyCancellable?
    private var soundDeviceSubscription: AnyCancellable?
    private let worker = DispatchQueue(label: "com.fusebar.status", qos: .utility)
    private var audioRefreshPending = false
    private let audioWorker = DispatchQueue(label: "com.fusebar.audio", qos: .userInitiated)
    private let connectionWorker = DispatchQueue(label: "com.fusebar.audio-connection", qos: .userInitiated)
    private var soundReading = false
    private var soundRefreshPending = false
    private lazy var volumeWriter = LatestVolumeWriter(queue: audioWorker) { [weak self] error in
        self?.errorMessage = error
        self?.refreshSound()
    }
    private var audioMonitor: AudioChangeMonitor?
    private var soundRevision = 0
    private var central: CBCentralManager?
    private var location: CLLocationManager?
    private var wifiMonitor: NWPathMonitor?
    private var wifiPath: WiFiPathState?
    private var timer: Timer?
    private var reading = false
    private var pendingDomains: StatusReadDomains = []
    private var fallbackTick = 0
    private var batterySource: CFRunLoopSource?
    private var sleeping = false
    private var observers: [NSObjectProtocol] = []
    private let demo: Bool
    private let readAudioChoices: @Sendable () -> [AudioOutput]
    private let selectOutput: (@Sendable (AudioOutput) -> String?)?

    init(defaults: UserDefaults = .standard, demo: Bool = false, startMonitoring: Bool = true,
         readAudioChoices: @escaping @Sendable () -> [AudioOutput] = { StatusStore.currentAudioChoices() },
         selectOutput: (@Sendable (AudioOutput) -> String?)? = nil) {
        self.defaults = defaults
        self.recentAudioOutputKeys = AudioOutputRecency.keys(in: defaults)
        keepAwake = KeepAwake(defaults: defaults)
        self.demo = demo
        self.readAudioChoices = readAudioChoices
        self.selectOutput = selectOutput
        // A stored "batteryLevel" bottom mode no longer parses and falls back to .status;
        // its battery number now shows at the top, which is on by default.
        defaults.register(defaults: ["showBattery": true, "showBatteryNumber": true, "showWiFi": true, "showBluetooth": true, "showSound": true,
                                     "bottomIndicator": BottomIndicator.status.rawValue, "lowBatteryIcon": true])
        preferences = IndicatorPreferences(battery: defaults.bool(forKey: "showBattery"), batteryNumber: defaults.bool(forKey: "showBatteryNumber"),
                                           wifi: defaults.bool(forKey: "showWiFi"),
                                           bluetooth: defaults.bool(forKey: "showBluetooth"), sound: defaults.bool(forKey: "showSound"),
                                           center: CenterIndicator(rawValue: defaults.string(forKey: "centerIndicator") ?? "") ?? .network,
                                           bottomIndicator: BottomIndicator(rawValue: defaults.string(forKey: "bottomIndicator") ?? "") ?? .status,
                                           lowBatteryIcon: defaults.bool(forKey: "lowBatteryIcon"))
        super.init()
        awakeSubscription = keepAwake.$status.sink { [weak self] in self?.snapshot.keepAwake = $0 }
        soundDeviceSubscription = $snapshot.map(\.sound.deviceUID).removeDuplicates().sink { [weak self] uid in
            guard let self, !self.demo, let uid, !uid.isEmpty else { return }
            self.recordAudioRecency(key: AudioOutput.recencyKey(deviceUID: uid))
        }
        if demo {
            snapshot = .normal
            audioOutputs = [AudioOutput(id: "built-in", name: snapshot.sound.deviceName, selected: true, transport: kAudioDeviceTransportTypeBuiltIn),
                            AudioOutput(id: "headphones", name: "Studio Headphones", selected: false, transport: kAudioDeviceTransportTypeBluetooth),
                            AudioOutput(id: "display", name: "Studio Display", selected: false, transport: kAudioDeviceTransportTypeHDMI)]
            return
        }
        guard startMonitoring else { return }
        let locationManager = CLLocationManager()
        location = locationManager
        locationManager.delegate = self
        updateNetworkNameAccess()
        if CBManager.authorization == .allowedAlways { enableBluetooth() }
        refreshLoginStatus()
        audioMonitor = AudioChangeMonitor(changed: { [weak self] in self?.refreshSound() }, outputsChanged: { [weak self] in self?.refreshAudioOutputs() })
        audioMonitor?.start()
        // Search lists outputs before the sound submenu has ever been opened.
        refreshAudioOutputs()
        let center = NSWorkspace.shared.notificationCenter
        observers.append(center.addObserver(forName: NSWorkspace.willSleepNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.sleeping = true; self?.pendingDomains = []; self?.audioMonitor?.stop(); self?.timer?.invalidate(); self?.timer = nil }
        })
        observers.append(center.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.sleeping = false; self?.audioMonitor?.start(); self?.startTimer(); self?.refresh(); self?.refreshAudioOutputs() }
        })
        let monitor = NWPathMonitor(requiredInterfaceType: .wifi)
        wifiMonitor = monitor
        monitor.pathUpdateHandler = { [weak self] path in
            let value = WiFiPathState(connected: path.status == .satisfied && path.usesInterfaceType(.wifi),
                                     expensive: path.isExpensive, satisfied: path.status == .satisfied)
            Task { @MainActor in
                guard let self else { return }
                self.wifiPath = value
                self.refresh(domains: .wifi)
            }
        }
        monitor.start(queue: worker)
        batterySource = IOPSNotificationCreateRunLoopSource({ context in
            guard let context else { return }
            let store = Unmanaged<StatusStore>.fromOpaque(context).takeUnretainedValue()
            Task { @MainActor in store.refresh(domains: .battery) }
        }, Unmanaged.passUnretained(self).toOpaque())?.takeRetainedValue()
        if let batterySource { CFRunLoopAddSource(CFRunLoopGetMain(), batterySource, .commonModes) }
        startTimer()
        refresh()
    }

    deinit {
        if let batterySource { CFRunLoopSourceInvalidate(batterySource) }
    }

    func stop() {
        keepAwake.stop(.exit)
        sleeping = true
        pendingDomains = []
        audioRefreshPending = false
        audioOutputsRevision += 1
        if let batterySource { CFRunLoopSourceInvalidate(batterySource) }
        batterySource = nil
        audioMonitor?.stop(); audioMonitor = nil
        volumeWriter.cancelPending()
        wifiMonitor?.cancel(); wifiMonitor = nil
        timer?.invalidate(); timer = nil
        observers.forEach { NSWorkspace.shared.notificationCenter.removeObserver($0) }
        observers.removeAll()
    }

    private func startTimer() {
        timer?.invalidate()
        let timer = Timer(timeInterval: 3, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                self.fallbackTick = (self.fallbackTick + 1) % 10
                self.refresh(domains: StatusReadDomains.fallback(tick: self.fallbackTick, batteryNotificationsAvailable: self.batterySource != nil))
            }
        }
        timer.tolerance = 0.5
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func enableBluetooth() {
        guard !demo else { return }
        central = CBCentralManager(delegate: self, queue: .main, options: [CBCentralManagerOptionShowPowerAlertKey: false])
    }

    func requestNetworkName() {
        guard !demo else { return }
        let manager = location ?? CLLocationManager()
        location = manager
        manager.delegate = self
        updateNetworkNameAccess()
        switch manager.authorizationStatus {
        case .denied, .restricted:
            errorMessage = L("网络名称需要定位授权。可在系统设置 → 隐私与安全性 → 定位服务中允许 FuseBar。")
        case .authorizedAlways:
            refresh()
        default:
            networkNamePermissionInFlight = true
            manager.requestWhenInUseAuthorization()
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor [weak self] in
            self?.networkNamePermissionInFlight = false
            self?.updateNetworkNameAccess()
            self?.refresh()
        }
    }

    private func updateNetworkNameAccess() {
        guard let location else { return }
        let access: NetworkNameAccess
        switch location.authorizationStatus {
        case .authorizedAlways: access = .allowed
        case .notDetermined: access = .notRequested
        case .denied, .restricted: access = .blocked
        @unknown default: access = .unknown
        }
        if networkNameAccess != access { networkNameAccess = access }
    }

    nonisolated func centralManagerDidUpdateState(_ central: CBCentralManager) {
        Task { @MainActor [weak self] in self?.refresh() }
    }

    private var bluetoothState: BluetoothState {
        switch CBManager.authorization {
        case .notDetermined: return .permissionRequired
        case .restricted, .denied: return .denied
        case .allowedAlways: break
        @unknown default: return .unknown
        }
        guard let central else { return .unknown }
        switch central.state {
        case .poweredOn: return .on
        case .poweredOff: return .off
        case .unauthorized: return .denied
        case .unsupported: return .unavailable
        default: return .unknown
        }
    }

    func refresh() { refresh(domains: .all) }

    private func refresh(domains: StatusReadDomains) {
        updateNetworkNameAccess()
        guard !demo, !sleeping else { return }
        pendingDomains.formUnion(domains)
        guard !reading else { return }
        let domains = pendingDomains
        pendingDomains = []
        // Recover if authorization was granted in System Settings while the app was running.
        if central == nil && CBManager.authorization == .allowedAlways { enableBluetooth() }
        reading = true
        let state = bluetoothState
        let path = wifiPath
        let revision = soundRevision
        worker.async { [weak self] in
            let value = SystemReader.read(bluetoothState: state, wifiPath: path, domains: domains)
            Task { @MainActor in
                guard let self else { return }
                self.reading = false
                guard !self.sleeping else { return }
                var current = self.snapshot
                if domains.contains(.battery) { current.battery = value.battery }
                if domains.contains(.wifi) { current.wifi = value.wifi }
                if domains.contains(.bluetooth) { current.bluetooth = value.bluetooth }
                if domains.contains(.sound), self.soundRevision == revision { current.sound = value.sound }
                if self.snapshot != current { self.snapshot = current }
                if domains.contains(.battery) { self.keepAwake.batteryChanged() }
                // A first path update can arrive while the initial hardware read is in flight.
                if !self.pendingDomains.isEmpty { self.refresh(domains: []) }
            }
        }
    }

    func setVolume(_ value: Double) {
        guard !demo, !audioBusy, value.isFinite else { return }
        errorMessage = nil
        soundRevision += 1
        volumeWriter.submit(VolumeWriteRequest(value: min(1, max(0, value)), deviceUID: snapshot.sound.deviceUID))
    }

    private func refreshSound() {
        guard !demo, !sleeping else { return }
        guard !soundReading else { soundRefreshPending = true; return }
        soundReading = true
        soundRevision += 1
        let revision = soundRevision
        audioWorker.async { [weak self] in
            let sound = AudioDevice.read()
            Task { @MainActor in
                guard let self else { return }
                self.soundReading = false
                if self.soundRevision == revision, self.snapshot.sound != sound { self.snapshot.sound = sound }
                if self.soundRefreshPending {
                    self.soundRefreshPending = false
                    self.refreshSound()
                }
            }
        }
    }

    func setMuted(_ muted: Bool) {
        guard !demo, !audioBusy else { return }
        audioBusy = true
        audioWorker.async { [weak self] in
            let error = AudioDevice.setMuted(muted)
            Task { @MainActor in
                self?.finishAudioOperation(error: error)
            }
        }
    }

    /// Live CoreAudio outputs plus paired-but-disconnected Bluetooth audio devices.
    nonisolated static func currentAudioChoices() -> [AudioOutput] {
        let outputs = AudioDevice.outputs()
        return AudioOutput.choices(outputs: outputs, paired: SystemBluetoothDeviceClient().read(outputs: outputs) ?? [])
    }

    func refreshAudioOutputs() {
        guard !demo, !sleeping else { return }
        guard !audioBusy, !audioOutputsRefreshing else { audioRefreshPending = true; return }
        audioOutputsRefreshing = true
        let revision = audioOutputsRevision
        let readChoices = readAudioChoices
        audioWorker.async { [weak self] in
            let outputs = readChoices()
            Task { @MainActor in
                guard let self else { return }
                self.audioOutputsRefreshing = false
                if self.audioOutputsRevision == revision, !self.audioBusy { self.audioOutputs = outputs }
                if self.audioRefreshPending, !self.audioBusy {
                    self.audioRefreshPending = false
                    self.refreshAudioOutputs()
                }
            }
        }
    }

    func selectAudioOutput(_ output: AudioOutput) {
        guard !demo, !audioBusy, !output.selected else { return }
        audioBusy = true
        audioOutputsRevision += 1
        audioSelectionID = output.id
        audioConnectionStage = output.bluetoothAddress == nil ? .switching : .connecting
        let revision = audioOutputsRevision
        errorMessage = nil
        volumeWriter.cancelPending()
        let select = selectOutput
        let readChoices = readAudioChoices
        connectionWorker.async { [weak self] in
            let error: String?
            if let select { error = select(output) }
            else if let address = output.bluetoothAddress {
                error = BluetoothAudioConnection.select(address: address, progress: { [weak self] stage in
                    Task { @MainActor in
                        guard let self, self.audioBusy, self.audioOutputsRevision == revision else { return }
                        self.audioConnectionStage = stage
                    }
                })
            } else { error = AudioDevice.selectOutput(uid: output.id) }
            let outputs = readChoices()
            Task { @MainActor in
                if error == nil { self?.recordAudioRecency(key: output.recencyKey) }
                self?.audioOutputs = outputs
                self?.finishAudioOperation(error: error)
            }
        }
    }

    private func recordAudioRecency(key: String) {
        let next = AudioOutputRecency.recording(key, in: defaults)
        if next != recentAudioOutputKeys { recentAudioOutputKeys = next }
    }

    private func finishAudioOperation(error: String?) {
        audioBusy = false
        audioSelectionID = nil
        audioConnectionStage = nil
        if audioRefreshPending {
            audioRefreshPending = false
            refreshAudioOutputs()
        }
        errorMessage = error
        refreshSound()
    }

    func refreshLoginStatus() {
        loginEnabled = SMAppService.mainApp.status == .enabled
        loginNeedsApproval = SMAppService.mainApp.status == .requiresApproval
    }

    func setLoginEnabled(_ enabled: Bool) {
        do {
            if enabled { try SMAppService.mainApp.register() }
            else { try SMAppService.mainApp.unregister() }
        } catch { errorMessage = L("无法更新登录启动：%@", error.localizedDescription) }
        refreshLoginStatus()
    }
}

enum SettingsDestination: String {
    case wifi = "com.apple.wifi-settings-extension"
    case bluetooth = "com.apple.BluetoothSettings"
    case battery = "com.apple.preference.battery"
    case sound = "com.apple.Sound-Settings.extension"
    case menuBar = "com.apple.ControlCenter-Settings.extension"
    case displays = "com.apple.Displays-Settings.extension"
    case focus = "com.apple.Focus-Settings.extension"
    case airDrop = "com.apple.AirDrop-Handoff-Settings.extension"
    case desktop = "com.apple.Desktop-Settings.extension"
    case keyboard = "com.apple.Keyboard-Settings.extension"
    case accessibility = "com.apple.Accessibility-Settings.extension"
    case notifications = "com.apple.Notifications-Settings.extension"
    case timeMachine = "com.apple.Time-Machine-Settings.extension"
    case users = "com.apple.Users-Groups-Settings.extension"
    case dateTime = "com.apple.Date-Time-Settings.extension"
    case privacy = "com.apple.preference.security?Privacy_Bluetooth"

    /// System Settings panes reachable from search. These are handoffs: FuseBar only opens
    /// the pane. The English keyword keeps each pane findable in every interface language.
    static var searchable: [(title: String, symbol: String, keyword: String, destination: SettingsDestination)] {
        [(L("显示器 / 镜像 / 亮度"), "display", "displays", .displays),
         (L("专注模式"), "moon", "focus", .focus),
         (L("AirDrop 与接力"), "square.and.arrow.up", "airdrop handoff", .airDrop),
         (L("桌面与程序坞 / 台前调度"), "rectangle.3.group", "desktop dock", .desktop),
         (L("键盘 / 输入法 / 背光"), "keyboard", "keyboard", .keyboard),
         (L("辅助功能"), "accessibility", "accessibility", .accessibility),
         (L("通知"), "bell", "notifications", .notifications),
         ("Time Machine", "clock.arrow.circlepath", "backup", .timeMachine),
         (L("用户与群组"), "person.2", "users groups", .users),
         (L("日期与时间"), "clock", "date time", .dateTime),
         (L("电池与电源模式"), "battery.100percent", "battery power", .battery),
         (L("菜单栏显示选项"), "menubar.rectangle", "menu bar", .menuBar)]
    }

    @MainActor func open() {
        // Deep links vary across releases; fall back to opening the Settings application.
        if let url = URL(string: "x-apple.systempreferences:\(rawValue)"), NSWorkspace.shared.open(url) { return }
        NSWorkspace.shared.open(URL(fileURLWithPath: "/System/Applications/System Settings.app"))
    }
}

/// Opens Apple's system launchers without simulated shortcuts or Accessibility access.
enum QuickAction: CaseIterable {
    case applications, allWindows

    var title: String { self == .applications ? L("应用启动器") : L("所有窗口") }
    var symbol: String { self == .applications ? "square.grid.3x3.fill" : "rectangle.3.group" }

    var applicationURL: URL? {
        let paths: [String]
        switch self {
        case .applications:
            paths = ["/System/Applications/Apps.app", "/System/Applications/Launchpad.app", "/Applications/Launchpad.app"]
        case .allWindows:
            paths = ["/System/Applications/Mission Control.app", "/Applications/Mission Control.app"]
        }
        return paths.first(where: { FileManager.default.fileExists(atPath: $0) }).map { URL(fileURLWithPath: $0) }
    }
}
