import Foundation

/// Reads the memory that is available for use, in bytes, using the formula in `AvailableMemoryCalculator`.
public protocol AvailableMemorySource {
    /**
     Reads the available memory.

     - Returns: Available memory in bytes, or nil when it cannot be read.
     */
    func readAvailableBytes() -> UInt64?
}
