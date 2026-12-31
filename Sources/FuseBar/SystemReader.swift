import CoreWLAN
import IOKit.ps
import IOBluetooth

enum SystemReader {
    static func battery() -> BatteryStatus {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef] else {
            return BatteryStatus()
        }
        for source in sources {
            guard let details = IOPSGetPowerSourceDescription(info, source)?.takeUnretainedValue() as? [String: Any],
                  details[kIOPSTypeKey] as? String == kIOPSInternalBatteryType else { continue }
            guard let current = details[kIOPSCurrentCapacityKey] as? Int,
                  let maximum = details[kIOPSMaxCapacityKey] as? Int, maximum > 0 else { return BatteryStatus() }
            return BatteryStatus(availability: .available,
                                 level: min(100, max(0, Int((Double(current) / Double(maximum) * 100).rounded()))),
                                 charging: details[kIOPSIsChargingKey] as? Bool ?? false,
                                 externalPower: details[kIOPSPowerSourceStateKey] as? String == kIOPSACPowerValue)
        }
        return BatteryStatus(availability: .unavailable)
    }

    static func batteryDetails() -> BatteryDetails {
        var details = BatteryDetails(lowPowerMode: ProcessInfo.processInfo.isLowPowerModeEnabled)
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef] else { return details }
        for source in sources {
            guard let values = IOPSGetPowerSourceDescription(info, source)?.takeUnretainedValue() as? [String: Any],
                  values[kIOPSTypeKey] as? String == kIOPSInternalBatteryType else { continue }
            // IOKit reports -1 while calculating and 0 when the estimate does not apply.
            details.minutesToEmpty = (values[kIOPSTimeToEmptyKey] as? Int).flatMap { $0 > 0 ? $0 : nil }
            details.minutesToFull = (values[kIOPSTimeToFullChargeKey] as? Int).flatMap { $0 > 0 ? $0 : nil }
        }
        return details
    }

    /// Whole-Mac power from the battery controller, which refreshes it about once a minute. nil on Macs without one.
    static func systemWatts() -> Double? {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSmartBattery"))
        guard service != 0 else { return nil }
        defer { IOObjectRelease(service) }
        let telemetry = IORegistryEntryCreateCFProperty(service, "PowerTelemetryData" as CFString, kCFAllocatorDefault, 0)?
            .takeRetainedValue() as? [String: Any]
        guard let milliwatts = telemetry?["SystemLoad"] as? Int, milliwatts > 0 else { return nil }
        return Double(milliwatts) / 1000
    }

    static func wifi(path: WiFiPathState? = nil) -> WiFiStatus {
        guard let interface = CWWiFiClient.shared().interface() else {
            if path?.connected == true { return resolveWiFi(mode: .none, name: nil, rssi: 0, path: path) }
            return WiFiStatus(connection: .unavailable)
        }
        guard interface.powerOn() || path?.connected == true else { return WiFiStatus(connection: .off) }
        return resolveWiFi(mode: interface.interfaceMode(), name: interface.ssid(),
                           rssi: interface.rssiValue(), path: path)
    }

    static func resolveWiFi(mode: CWInterfaceMode, name: String?, rssi: Int,
                            path: WiFiPathState?) -> WiFiStatus {
        // CoreWLAN .none can mean a read error. A satisfied Wi-Fi-only path is
        // positive evidence of connectivity even when CoreWLAN cannot report association.
        if mode == .station || path?.connected == true {
            // Associated, yet macOS says the Wi-Fi path cannot carry traffic (e.g. no address yet).
            return WiFiStatus(connection: .connected, name: name, rssi: rssi < 0 ? rssi : nil,
                              hotspotStyle: path?.connected == true && path?.expensive == true,
                              pathUnavailable: mode == .station && path?.satisfied == false)
        }
        if mode == .none, path?.connected == false { return WiFiStatus(connection: .disconnected) }
        return WiFiStatus(connection: .unknown)
    }

    static func bluetooth(state: BluetoothState, outputs: [AudioOutput]? = nil) -> BluetoothStatus {
        guard state == .on else { return BluetoothStatus(state: state) }
        guard let paired = SystemBluetoothDeviceClient().read(outputs: outputs) else {
            return BluetoothStatus(state: .unknown)
        }
        return BluetoothStatus(state: .on, devices: paired.filter(\.connected).map(\.name).sorted())
    }

    static func read(bluetoothState: BluetoothState, wifiPath: WiFiPathState? = nil, domains: StatusReadDomains = .all) -> StatusSnapshot {
        StatusSnapshot(battery: domains.contains(.battery) ? battery() : BatteryStatus(),
                       wifi: domains.contains(.wifi) ? wifi(path: wifiPath) : WiFiStatus(),
                       bluetooth: domains.contains(.bluetooth) ? bluetooth(state: bluetoothState, outputs: domains.contains(.sound) ? nil : []) : BluetoothStatus(),
                       sound: domains.contains(.sound) ? AudioDevice.read() : SoundStatus())
    }
}

/// A value captured from the Wi-Fi-only NWPathMonitor; nil means not sampled yet.
struct WiFiPathState: Equatable {
    var connected: Bool
    var expensive: Bool
    /// Any usable route over the Wi-Fi-only path, even one a VPN carries; only false is evidence of a problem.
    var satisfied = true
}

struct StatusReadDomains: OptionSet, Sendable {
    let rawValue: Int
    static let battery = Self(rawValue: 1)
    static let wifi = Self(rawValue: 2)
    static let bluetooth = Self(rawValue: 4)
    static let sound = Self(rawValue: 8)
    static let all: Self = [.battery, .wifi, .bluetooth, .sound]

    static func fallback(tick: Int, batteryNotificationsAvailable: Bool = true) -> Self {
        if tick == 0 { return .all }
        return batteryNotificationsAvailable ? [.wifi, .bluetooth] : [.battery, .wifi, .bluetooth]
    }
}
