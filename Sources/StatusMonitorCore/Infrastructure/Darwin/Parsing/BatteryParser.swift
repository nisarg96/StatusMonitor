import Foundation

/// Parses IOPS power source and AppleSmartBattery registry data, keeping the key-name knowledge out of the adapter.
enum BatteryParser {
    /**
     Builds a battery reading from one IOPS power source.

     The percentage is clamped to 0...100 before conversion to Int, because a bogus capacity pair can produce a
     ratio far outside that range. Minutes remaining are kept only when they fall between 0 and 10,000, because the
     system reports 0 or a sentinel while it is still estimating.

     - Parameters:
       - source: One entry from `IOPSGetPowerSourceDescription`.
       - registry: Properties of the AppleSmartBattery service, used for health and cycle count.
         IOPS does not expose either value on every macOS release.
     - Returns: The reading, or nil when the source is not the internal battery (desktops have none) or is not present.
     */
    static func parse(source: [String: Any], registry: [String: Any]) -> BatteryReading? {
        guard source["Type"] as? String == "InternalBattery" else { return nil }
        if let present = source["Is Present"] as? Bool, !present { return nil }

        let current = IOValue.double(source["Current Capacity"])
        let maximum = IOValue.double(source["Max Capacity"])
        var percent: Int?
        if let current, let maximum, maximum > 0 {
            let ratio = min(max(current / maximum * 100, 0), 100)
            percent = Int(ratio.rounded())
        }

        let charging = source["Is Charging"] as? Bool ?? false
        let onAC = (source["Power Source State"] as? String) == "AC Power"

        let minutesKey = charging ? "Time to Full Charge" : "Time to Empty"
        var minutes: Int?
        if let value = IOValue.double(source[minutesKey]), value > 0, value < 10_000 {
            minutes = Int(value)
        }

        return BatteryReading(
            currentPercent: percent,
            healthPercent: health(registry: registry),
            cycleCount: IOValue.unsigned(registry["CycleCount"]).flatMap { $0 <= UInt64(Int.max) ? Int($0) : nil },
            isCharging: charging,
            isOnACPower: onAC,
            minutesRemaining: minutes
        )
    }

    /**
     Computes battery power flow in watts from the registry's voltage and current.

     Voltage is in millivolts and current in milliamps. Current is stored as an unsigned 64-bit value that wraps
     negative while discharging, so it is read as a signed Int64.

     - Parameters:
       - registry: Properties of the AppleSmartBattery service.
     - Returns: Watts, positive while charging and negative while discharging. Nil when voltage or current is unknown.
     */
    static func powerWatts(registry: [String: Any]) -> Double? {
        guard let voltageMV = (registry["Voltage"] as? NSNumber)?.int64Value, voltageMV > 0 else { return nil }
        let currentNumber = (registry["InstantAmperage"] as? NSNumber) ?? (registry["Amperage"] as? NSNumber)
        guard let currentMA = currentNumber?.int64Value else { return nil }
        return Double(voltageMV) * Double(currentMA) / 1_000_000
    }

    /**
     Computes battery health as a percentage of design capacity.

     Health = raw maximum capacity / design capacity. Prefers the raw value and falls back to nominal capacity.

     - Parameters:
       - registry: Properties of the AppleSmartBattery service.
     - Returns: Health in percent, capped at 100, or nil when design capacity or both raw values are unusable.
     */
    static func health(registry: [String: Any]) -> Double? {
        guard let design = IOValue.double(registry["DesignCapacity"]), design > 0 else { return nil }
        let raw = IOValue.double(registry["AppleRawMaxCapacity"])
            ?? IOValue.double(registry["NominalChargeCapacity"])
        guard let raw, raw > 0 else { return nil }
        return min(100, raw / design * 100)
    }
}
