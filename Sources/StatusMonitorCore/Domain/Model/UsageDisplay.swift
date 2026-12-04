import Foundation

/// The unit a memory value shows: GB, or a percentage of physical RAM.
public enum RAMDisplayUnit: String, CaseIterable, Equatable, Sendable {
    /// GB, e.g. "9.0 GB of 16.0 GB" in the card, or "9.0 GB" in the menu bar. The default.
    case gigabytes
    /// Percent of physical RAM, e.g. "56% used" in the card, or "56%" in the menu bar.
    case percent
}

/// Whether a CPU or RAM value shows the used share or the free share.
public enum UsageBasis: String, CaseIterable, Equatable, Sendable {
    /// The used share. The default.
    case used
    /// The free share, which is 100% minus the used share. For RAM this includes cached files, so it is not
    /// macOS's "Free" figure.
    case free

    /**
     Converts a used percentage into the percentage this basis shows.

     - Parameter usedPercent: The used share, 0...100.
     - Returns: `usedPercent` for `.used`, or `100 - usedPercent` for `.free`.
     */
    public func percent(fromUsed usedPercent: Double) -> Double {
        self == .used ? usedPercent : 100 - usedPercent
    }

    /**
     Converts used memory into the bytes this basis shows.

     - Parameters:
       - usedBytes: Used memory, in bytes. Returned as is for `.used`, even above `physicalBytes`.
       - physicalBytes: The Mac's physical RAM, in bytes.
     - Returns: `usedBytes` for `.used`, or physical RAM minus used memory (never below zero) for `.free`.
     */
    public func bytes(fromUsed usedBytes: UInt64, physicalBytes: UInt64) -> UInt64 {
        self == .used ? usedBytes : physicalBytes - min(usedBytes, physicalBytes)
    }
}
