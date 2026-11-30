import Foundation

/// What a click on the item does.
public enum MenuBarClickAction: String, CaseIterable, Codable, Sendable {
    /// Shows the popover.
    case showPopover
    /// Opens Activity Monitor.
    case openActivityMonitor
    /// Does nothing.
    case nothing
}
