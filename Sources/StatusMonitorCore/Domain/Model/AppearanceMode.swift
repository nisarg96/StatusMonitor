import Foundation

/// Which colour theme the popover and Settings window use. System follows the Mac's appearance.
public enum AppearanceMode: String, CaseIterable, Codable, Sendable {
    /// Follows the Mac's appearance.
    case system
    /// Always uses the light theme.
    case light
    /// Always uses the dark theme.
    case dark
}
