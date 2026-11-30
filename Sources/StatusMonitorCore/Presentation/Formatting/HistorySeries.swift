import Foundation

/**
 Series names for history.

 Network and disk have two directions, so each gets its own series.
 */
public enum HistorySeries: String, CaseIterable, Sendable {
    /// CPU load, in percent.
    case cpu
    /// Used RAM, in percent of physical RAM.
    case ram
    /// GPU utilization, in percent.
    case gpu
    /// Download rate, in bytes per second.
    case networkDown
    /// Upload rate, in bytes per second.
    case networkUp
    /// Disk read rate, in bytes per second.
    case diskRead
    /// Disk write rate, in bytes per second.
    case diskWrite
    /// CPU temperature, in degrees Celsius.
    case temperature
}
