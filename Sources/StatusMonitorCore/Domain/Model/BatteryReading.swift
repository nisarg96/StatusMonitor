import Foundation

/// Battery state from the internal battery only. Desktops have no battery, so the reader returns nil.
public struct BatteryReading: Equatable, Sendable {
    /// Charge as a whole percentage, or nil when unavailable.
    public var currentPercent: Int?
    /**
     Raw capacity over design capacity, in percent.

     Nil when either value is unavailable.
     */
    public var healthPercent: Double?
    /// The battery's charge cycle count, or nil when unavailable.
    public var cycleCount: Int?
    /// True while the battery is charging.
    public var isCharging: Bool
    /// True while the Mac is connected to AC power.
    public var isOnACPower: Bool
    /// Time to empty when discharging, time to full when charging. Nil while the system is still estimating.
    public var minutesRemaining: Int?
    /// System Low Power Mode. This is a system setting, not a battery measurement, so the adapter fills it in.
    public var isLowPowerMode: Bool = false
    /**
     Battery power flow in watts: positive while charging, negative while discharging.

     Nil when voltage or current is unknown.
     */
    public var powerWatts: Double?

    /**
     Creates a battery reading.

     `isLowPowerMode` and `powerWatts` are not set here. They keep their defaults, `false` and nil.

     - Parameters:
       - currentPercent: Charge as a whole percentage, or nil when unavailable.
       - healthPercent: Raw capacity over design capacity in percent, or nil when unavailable.
       - cycleCount: The charge cycle count, or nil when unavailable.
       - isCharging: True while the battery is charging.
       - isOnACPower: True while the Mac is connected to AC power.
       - minutesRemaining: Minutes to empty or to full, or nil while estimating.
     */
    public init(
        currentPercent: Int?,
        healthPercent: Double?,
        cycleCount: Int?,
        isCharging: Bool,
        isOnACPower: Bool,
        minutesRemaining: Int?
    ) {
        self.currentPercent = currentPercent
        self.healthPercent = healthPercent
        self.cycleCount = cycleCount
        self.isCharging = isCharging
        self.isOnACPower = isOnACPower
        self.minutesRemaining = minutesRemaining
    }
}
