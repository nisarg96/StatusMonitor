import Foundation

/// Cumulative bytes read and written across all block storage drivers since boot.
public struct DiskCounters: Equatable, Sendable {
    /// Bytes read since boot.
    public var readBytes: UInt64
    /// Bytes written since boot.
    public var writeBytes: UInt64

    /**
     Creates disk counters.

     - Parameters:
       - readBytes: Bytes read since boot.
       - writeBytes: Bytes written since boot.
     */
    public init(readBytes: UInt64, writeBytes: UInt64) {
        self.readBytes = readBytes
        self.writeBytes = writeBytes
    }
}
