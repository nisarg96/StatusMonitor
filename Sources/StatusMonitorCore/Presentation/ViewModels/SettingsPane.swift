import Foundation

/// The Settings pages that exist now, in sidebar order.
public enum SettingsPane: String, CaseIterable, Sendable {
    /// The menu bar item list and its detail pane.
    case menuBarItems
    /// General settings.
    case general
    /// Memory Clean settings and the Auto Clean threshold.
    case memoryClean

    /// The sidebar title for the page.
    public var title: String {
        switch self {
        case .menuBarItems: return "Menu bar items"
        case .general: return "General"
        case .memoryClean: return "Memory Clean"
        }
    }
}
