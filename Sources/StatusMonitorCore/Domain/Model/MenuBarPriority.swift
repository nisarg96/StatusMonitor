import Foundation

/// How important a menu bar item is. Used for ordering and, in a later step, for hiding when the bar is full.
public enum MenuBarPriority: String, CaseIterable, Codable, Sendable, Comparable {
    /// The most important priority.
    case high
    /// The middle priority.
    case medium
    /// The least important priority.
    case low

    /**
     The position of this priority in the ordering. Lower rank is more important.

     - Returns: 0 for high, 1 for medium, and 2 for low.
     */
    public var rank: Int {
        switch self {
        case .high: return 0
        case .medium: return 1
        case .low: return 2
        }
    }

    /**
     Orders priorities from most to least important.

     - Parameters:
       - lhs: The priority to compare.
       - rhs: The priority to compare against.
     - Returns: True when `lhs` is more important than `rhs`.
     */
    public static func < (lhs: MenuBarPriority, rhs: MenuBarPriority) -> Bool {
        lhs.rank < rhs.rank
    }
}
