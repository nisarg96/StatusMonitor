import Foundation

/// Disk throughput in bytes per second.
public struct DiskRates: Equatable, Sendable {
    /// Bytes per second read.
    public var readBps: Double
    /// Bytes per second written.
    public var writeBps: Double

    /**
     Creates disk rates.

     - Parameters:
       - readBps: Bytes per second read.
       - writeBps: Bytes per second written.
     */
    public init(readBps: Double, writeBps: Double) {
        self.readBps = readBps
        self.writeBps = writeBps
    }
}
