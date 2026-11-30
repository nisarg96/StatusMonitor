import Foundation

/// Display labels for menu bar priorities.
extension MenuBarPriority {
    /// The label for this priority, as the Settings priority picker shows it: "High", "Medium" or "Low".
    public var label: String {
        switch self {
        case .high: return "High"
        case .medium: return "Medium"
        case .low: return "Low"
        }
    }
}
