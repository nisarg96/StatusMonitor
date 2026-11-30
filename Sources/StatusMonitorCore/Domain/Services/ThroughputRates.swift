import Foundation

/// Bytes per second for the download and upload directions, plus the bytes that moved in the measured window.
public struct ThroughputRates: Equatable, Sendable {
    /// Bytes per second received.
    public var downBps: Double
    /// Bytes per second sent.
    public var upBps: Double
    /// Bytes received since the previous reading. Totals should add these, not rate times interval.
    public var downBytes: UInt64
    /// Bytes sent since the previous reading. Totals should add these, not rate times interval.
    public var upBytes: UInt64

    /**
     Creates throughput rates.

     - Parameters:
       - downBps: Bytes per second received.
       - upBps: Bytes per second sent.
       - downBytes: Bytes received in the measured window. Defaults to 0.
       - upBytes: Bytes sent in the measured window. Defaults to 0.
     */
    public init(downBps: Double, upBps: Double, downBytes: UInt64 = 0, upBytes: UInt64 = 0) {
        self.downBps = downBps
        self.upBps = upBps
        self.downBytes = downBytes
        self.upBytes = upBytes
    }

    /// No traffic in either direction.
    public static let zero = ThroughputRates(downBps: 0, upBps: 0)
}
