import Foundation

/// Per-day network totals, so the popover can show "today" in a meaningful way.
public struct DailyTraffic: Equatable, Codable, Sendable {
    /// Local calendar day, "yyyy-MM-dd".
    public var day: String
    /// Bytes received on `day`.
    public var downBytes: Double
    /// Bytes sent on `day`.
    public var upBytes: Double

    /**
     Creates a day's totals.

     - Parameters:
       - day: The local calendar day, "yyyy-MM-dd".
       - downBytes: Bytes received on the day. Defaults to 0.
       - upBytes: Bytes sent on the day. Defaults to 0.
     */
    public init(day: String, downBytes: Double = 0, upBytes: Double = 0) {
        self.day = day
        self.downBytes = downBytes
        self.upBytes = upBytes
    }

    /**
     Adds one interval's traffic to the day's total.

     A new day starts a fresh total, so yesterday never bleeds into today. Negative rates count as 0. Nothing is added
     when `seconds` is 0 or less.

     - Parameters:
       - current: The running total, or nil when there is none yet.
       - day: The local day key for this interval, "yyyy-MM-dd".
       - downBytesPerSecond: The download rate over the interval, in bytes per second.
       - upBytesPerSecond: The upload rate over the interval, in bytes per second.
       - seconds: The length of the interval in seconds.
     - Returns: The updated total for `day`.
     */
    public static func accumulate(
        into current: DailyTraffic?,
        day: String,
        downBytesPerSecond: Double,
        upBytesPerSecond: Double,
        seconds: Double
    ) -> DailyTraffic {
        var next = current.flatMap { $0.day == day ? $0 : nil } ?? DailyTraffic(day: day)
        guard seconds > 0 else { return next }
        next.downBytes += max(0, downBytesPerSecond) * seconds
        next.upBytes += max(0, upBytesPerSecond) * seconds
        return next
    }

    /**
     Returns the local day key for a date.

     - Parameters:
       - date: The date to format.
       - calendar: The calendar that defines the local day. Defaults to the current calendar.
     - Returns: The day as "yyyy-MM-dd", for example "2026-11-26".
     */
    public static func dayKey(for date: Date, calendar: Calendar = .current) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04ld-%02ld-%02ld", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }
}
