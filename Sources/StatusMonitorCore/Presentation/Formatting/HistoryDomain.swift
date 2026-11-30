import Foundation

/// The chart rules for an item's history in Settings: value domain, value text and which series to draw.
public enum HistoryDomain {
    /// One line of an item's history chart. The view picks the colour from `isSecondary`.
    public struct Line: Equatable, Sendable {
        /// The line's identifier.
        public let id: String
        /// The history series that supplies the values.
        public let series: HistorySeries
        /// True for the second line of a pair, which is drawn dashed in the secondary colour.
        public let isSecondary: Bool
    }

    /**
     Returns the fixed y domain of an item's chart.

     - Parameters:
       - item: The menu bar item.
     - Returns: 0...100 for CPU and GPU, nil (auto-scale) otherwise.
     */
    public static func domain(for item: MetricItemID) -> ClosedRange<Double>? {
        (item == .cpu || item == .gpu) ? 0...100 : nil
    }

    /**
     Formats a value of an item's history for display.

     - Parameters:
       - item: The menu bar item the value belongs to.
       - value: The value to format.
     - Returns: A rate for network and disk, a temperature for thermal, and a percent otherwise.
     */
    public static func format(_ item: MetricItemID, _ value: Double) -> String {
        switch item {
        case .network, .disk: return Format.rate(value)
        case .thermal: return Format.celsius(value)
        default: return Format.percent(value)
        }
    }

    /**
     Returns the lines an item's chart draws, in order.

     - Parameters:
       - item: The menu bar item.
     - Returns: The lines. RAM, memory pressure and battery have none.
     */
    public static func lines(for item: MetricItemID) -> [Line] {
        switch item {
        case .cpu: return [Line(id: "cpu", series: .cpu, isSecondary: false)]
        case .gpu: return [Line(id: "gpu", series: .gpu, isSecondary: false)]
        case .network:
            return [Line(id: "download", series: .networkDown, isSecondary: false),
                    Line(id: "upload", series: .networkUp, isSecondary: true)]
        case .disk:
            return [Line(id: "read", series: .diskRead, isSecondary: false),
                    Line(id: "write", series: .diskWrite, isSecondary: true)]
        case .thermal: return [Line(id: "temperature", series: .temperature, isSecondary: false)]
        case .ram, .memoryPressure, .battery: return []
        }
    }
}
