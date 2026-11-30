import Foundation

/// Source of used-RAM figures.
public protocol MemoryUsageSource {
    /**
     Reads the used RAM.

     - Returns: Used RAM in bytes (app + wired + compressed), or nil when memory statistics cannot be read.
     */
    func readUsedBytes() -> UInt64?
}
