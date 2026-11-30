import Foundation

/// Identifiers of the battery rows in the popover readout. The raw value is the row's `ReadoutRow.id`.
public enum ReadoutRowID: String, Sendable {
    /// The charge percentage row.
    case charge = "batt"
    /// The battery health row.
    case health
    /// The charge cycle count row.
    case cycles
    /// The charging or power source row.
    case power
    /// The Low Power Mode row.
    case lowPowerMode = "lpm"
    /// The power flow row, in watts.
    case flow
    /// The time remaining or time to full row.
    case time

    /// The detail toggle that controls this row.
    public var batteryDetail: BatteryDetail {
        switch self {
        case .charge: return .charge
        case .health: return .health
        case .cycles: return .cycles
        case .power: return .powerState
        case .lowPowerMode: return .lowPowerMode
        case .flow: return .powerFlow
        case .time: return .timeRemaining
        }
    }
}
