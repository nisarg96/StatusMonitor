import Foundation

/// Source of cumulative CPU tick counters since boot.
public protocol CPUTickSource {
    /**
     Reads the cumulative CPU tick counters.

     - Returns: The counters, or nil when they cannot be read.
     */
    func readTicks() -> CPUTicks?
}
