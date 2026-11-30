import Foundation

/// Summary of a recent history, shown under each card. Nil when there are no samples, never zero.
public struct SeriesStatistics: Equatable, Sendable {
    /// The smallest value in the series.
    public let minimum: Double
    /// The largest value in the series.
    public let maximum: Double
    /// The mean of the values in the series.
    public let average: Double
    /// The most recent value in the series.
    public let latest: Double

    /**
     Creates a summary from values that are already computed.

     - Parameters:
       - minimum: The smallest value.
       - maximum: The largest value.
       - average: The mean of the values.
       - latest: The most recent value.
     */
    public init(minimum: Double, maximum: Double, average: Double, latest: Double) {
        self.minimum = minimum
        self.maximum = maximum
        self.average = average
        self.latest = latest
    }

    /**
     Summarizes a series of values.

     - Parameter values: The values to summarize, oldest first. The last value is the latest.
     - Returns: The summary, or nil when `values` is empty.
     */
    public static func of(_ values: [Double]) -> SeriesStatistics? {
        guard let first = values.first, let last = values.last else { return nil }
        var low = first
        var high = first
        var total = 0.0
        for value in values {
            low = min(low, value)
            high = max(high, value)
            total += value
        }
        return SeriesStatistics(
            minimum: low,
            maximum: high,
            average: total / Double(values.count),
            latest: last
        )
    }
}
