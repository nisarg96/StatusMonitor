import Foundation

/// Builds the rows for the recent-cleans list.
public enum RecentCleanRows {
    /**
     Builds one row per clean, in the order given.

     Pass newest first to show the newest clean at the top.

     - Parameters:
       - cleans: The cleans to show.
       - time: Formats a clean's date for the time cell.
     - Returns: One row per clean, in the same order.
     */
    public static func rows(_ cleans: [RecentClean], time: (Date) -> String) -> [RecentCleanRow] {
        cleans.map { clean in
            RecentCleanRow(
                time: time(clean.date),
                type: typeLabel(clean.outcome.preset),
                freed: freedLabel(clean.outcome)
            )
        }
    }

    /**
     Returns the display name for a clean preset.

     - Parameters:
       - preset: The clean preset.
     - Returns: "Standard" or "Extreme".
     */
    public static func typeLabel(_ preset: CleanPreset) -> String {
        switch preset {
        case .standard: return "Standard"
        case .extreme: return "Extreme"
        }
    }

    /**
     Returns the memory a clean freed, in bytes.

     - Parameters:
       - outcome: The clean's outcome.
     - Returns: The bytes freed, never negative, or nil when the clean was skipped or not measured.
     */
    public static func freedBytes(_ outcome: CleanOutcome) -> Double? {
        guard outcome.skippedReason == nil, let delta = outcome.totalDeltaBytes else { return nil }
        return Double(max(0, delta))
    }

    /**
     Returns the memory a clean freed, formatted in GB or MB.

     Skipped or unmeasured cleans show a dash. A negative change shows as zero. GB here is GiB. A value that rounds
     to 1024 MB shows as 1.0 GB.

     - Parameters:
       - outcome: The clean's outcome.
     - Returns: A string such as "1.2 GB", "512 MB", or "—" for a dash.
     */
    public static func freedLabel(_ outcome: CleanOutcome) -> String {
        guard let bytes = freedBytes(outcome) else { return "—" }
        if (bytes / ByteUnits.mib).rounded() >= ByteUnits.step {
            return String(format: "%.1f GB", bytes / ByteUnits.gib)
        }
        return String(format: "%.0f MB", bytes / ByteUnits.mib)
    }
}
