import Foundation

/**
 Kernel-reported memory pressure, from `kern.memorystatus_vm_pressure_level`.

 The raw values are 1, 2, and 4. Other values are rejected rather than guessed.
 */
public enum MemoryPressureLevel: String, Equatable, Sendable {
    /// The kernel reports normal memory pressure.
    case normal
    /// The kernel reports warning memory pressure.
    case warning
    /// The kernel reports critical memory pressure.
    case critical

    /**
     Creates a level from a `kern.memorystatus_vm_pressure_level` value.

     - Parameter sysctlValue: The raw kernel value: 1 for normal, 2 for warning, or 4 for critical.
     - Returns: The matching level, or nil for any other value.
     */
    public init?(sysctlValue: Int32) {
        switch sysctlValue {
        case 1: self = .normal
        case 2: self = .warning
        case 4: self = .critical
        default: return nil
        }
    }

    /// A display name for the level, such as "Warning".
    public var label: String {
        switch self {
        case .normal: return "Normal"
        case .warning: return "Warning"
        case .critical: return "Critical"
        }
    }
}
