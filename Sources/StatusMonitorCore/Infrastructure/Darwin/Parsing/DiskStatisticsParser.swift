import Foundation

/// Sums disk byte counters from IOBlockStorageDriver statistics, keeping the key-name knowledge out of the adapter.
enum DiskStatisticsParser {
    /**
     Sums `Bytes (Read)` and `Bytes (Write)` across the given IOBlockStorageDriver statistics dictionaries.

     - Parameters:
       - drivers: One statistics dictionary per driver.
     - Returns: The totals in bytes, or nil when no driver reports either counter.
     */
    static func counters(from drivers: [[String: Any]]) -> DiskCounters? {
        var read: UInt64 = 0
        var write: UInt64 = 0
        var sawCounter = false

        for stats in drivers {
            if let value = IOValue.unsigned(stats["Bytes (Read)"]) {
                read = read &+ value
                sawCounter = true
            }
            if let value = IOValue.unsigned(stats["Bytes (Write)"]) {
                write = write &+ value
                sawCounter = true
            }
        }
        return sawCounter ? DiskCounters(readBytes: read, writeBytes: write) : nil
    }
}
