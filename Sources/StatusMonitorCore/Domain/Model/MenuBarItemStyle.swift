import Foundation

/// How one status bar item is drawn.
public enum MenuBarItemStyle: String, CaseIterable, Codable, Sendable {
    /// Icon and one value, e.g. "CPU 14%". Narrowest.
    case value
    /// Two values stacked in one slot, e.g. upload above download.
    case stacked
    /// A small bar per core, or one bar for a single metric.
    case bars
    /// The last samples as a line, plus the current value.
    case sparkline
    /// A ring that fills with the percentage.
    case ring
    /// Two related metrics on one item, with the alert colour applied when a threshold is crossed.
    case grouped
    /// Icon only, no value. Used for memory pressure, where the icon's shape carries the state.
    case icon
}
