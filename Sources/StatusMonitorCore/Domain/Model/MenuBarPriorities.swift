import Foundation

/// Default priorities for the menu bar items.
public enum MenuBarPriorities {
    /**
     Returns the starting priority for an item. The user can change every one.

     - Parameter item: The item to get the default priority for.
     - Returns: The default priority.
     */
    public static func defaultPriority(for item: MetricItemID) -> MenuBarPriority {
        switch item {
        case .cpu, .ram: return .high
        case .network, .gpu, .battery: return .medium
        case .memoryPressure, .disk, .thermal: return .low
        }
    }
}
