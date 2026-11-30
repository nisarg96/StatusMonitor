import Foundation

/// A pure description of what one status bar item shows. The AppKit adapter draws it; no drawing happens here.
public enum MenuBarGlyph: Equatable, Sendable {
    /// Icon and one value.
    case text(symbol: String, value: String, alert: Bool)
    /// A text label and one value, with no icon. GPU uses it by default.
    case label(title: String, value: String, alert: Bool)
    /// Two values stacked: up on top, down underneath.
    case stacked(symbol: String, top: String, bottom: String, alert: Bool)
    /// Bars scaled 0...1, oldest first.
    case bars(symbol: String, levels: [Double], alert: Bool)
    /// A line through recent samples (scaled 0...1), plus the current value.
    case sparkline(symbol: String, levels: [Double], value: String, alert: Bool)
    /// A ring filled to `fraction` (0...1), plus the value.
    case ring(symbol: String, fraction: Double, value: String, alert: Bool)
    /// Value with a colour state: orange as a warning, red when critical. Used for RAM against its threshold.
    case level(symbol: String, value: String, accent: ReadoutAccent)
    /// Memory pressure as an icon only. Warning adds a triangle and bold; critical fills the item and adds "!".
    case pressure(symbol: String, level: MemoryPressureLevel)
}
