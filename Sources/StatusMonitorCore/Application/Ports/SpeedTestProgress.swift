import Foundation

/**
 A progress update from a running speed test.

 Rates are decimal Mbit/s (1 Mbit = 10^6 bits), the same units as `SpeedTestResult`.
 */
public enum SpeedTestProgress: Equatable, Sendable {
    /// The latency phase has started.
    case latency
    /// The download phase is reporting a current rate in decimal Mbit/s.
    case download(Double)
    /// The upload phase is reporting a current rate in decimal Mbit/s.
    case upload(Double)
}
