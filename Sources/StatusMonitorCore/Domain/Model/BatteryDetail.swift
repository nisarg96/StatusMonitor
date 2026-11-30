import Foundation

/// The individual battery readings the user can hide. Each one is shown by default.
public enum BatteryDetail: String, CaseIterable, Codable, Sendable {
    /// The charge row in the popover.
    case charge
    /// Charging or discharging power in watts.
    case powerFlow
    /// The battery percentage in the menu bar. Separate from the popover row, so each can be hidden on its own.
    case menuBarCharge
    /// The battery health percentage.
    case health
    /// The battery cycle count.
    case cycles
    /// Whether the battery is charging, and whether the Mac is on AC power.
    case powerState
    /// The System Low Power Mode status.
    case lowPowerMode
    /// The estimated time to empty or to full.
    case timeRemaining
}
