import Foundation

/// Cumulative disk byte counters, read from IOBlockStorageDriver.
public protocol DiskCounterSource {
    /**
     Reads the cumulative disk byte counters.

     - Returns: The counters, or nil when they cannot be read. Nil is never converted to 0.
     */
    func readCounters() -> DiskCounters?
}
