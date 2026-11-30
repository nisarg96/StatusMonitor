import Foundation
import IOKit
import IOKit.ps

/**
 Reads internal battery state.

 Power source data comes from IOPS. Health and cycle count come from AppleSmartBattery.
 */
public struct IOKitBatterySource: BatterySource {
    /// Creates a source. It holds no state, so instances are interchangeable.
    public init() {}

    /**
     Reads the internal battery.

     Low Power Mode and the power flow are filled in from the system and from the AppleSmartBattery registry.

     - Returns: The battery reading, or nil on a Mac without an internal battery or when no power source is reported.
     */
    public func read() -> BatteryReading? {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef] else {
            return nil
        }

        var registry: [String: Any] = [:]
        forEachService(matching: "AppleSmartBattery") { service in
            if registry.isEmpty {
                registry = Self.batteryRegistry(service)
            }
        }

        for source in sources {
            guard let description = IOPSGetPowerSourceDescription(info, source)?
                .takeUnretainedValue() as? [String: Any] else { continue }
            if var reading = BatteryParser.parse(source: description, registry: registry) {
                reading.isLowPowerMode = ProcessInfo.processInfo.isLowPowerModeEnabled
                reading.powerWatts = BatteryParser.powerWatts(registry: registry)
                return reading
            }
        }
        return nil
    }

    /**
     Copies the AppleSmartBattery properties that health, cycle count and power flow need.

     - Parameters:
       - service: The AppleSmartBattery registry entry.
     - Returns: The properties that exist, keyed by name.
     */
    private static func batteryRegistry(_ service: io_service_t) -> [String: Any] {
        var values: [String: Any] = [:]
        for key in ["CycleCount", "DesignCapacity", "AppleRawMaxCapacity", "NominalChargeCapacity",
                    "Voltage", "Amperage", "InstantAmperage"] {
            if let value = IORegistryEntryCreateCFProperty(service, key as CFString, kCFAllocatorDefault, 0)?
                .takeRetainedValue() {
                values[key] = value
            }
        }
        return values
    }
}
