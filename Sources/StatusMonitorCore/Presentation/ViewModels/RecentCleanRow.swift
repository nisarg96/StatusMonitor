import Foundation

/// One row of the recent-cleans list, with every cell ready to show.
public struct RecentCleanRow: Equatable, Sendable {
    /// The formatted time the clean ran.
    public let time: String
    /// The preset name, such as "Standard".
    public let type: String
    /// The formatted memory freed, or a dash when the clean was skipped or not measured.
    public let freed: String

    /**
     Creates a row from its formatted cells.

     - Parameters:
       - time: The formatted time the clean ran.
       - type: The preset name.
       - freed: The formatted memory freed.
     */
    public init(time: String, type: String, freed: String) {
        self.time = time
        self.type = type
        self.freed = freed
    }
}
