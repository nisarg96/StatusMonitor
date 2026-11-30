import StatusMonitorCore

/// Builds the spoken description of a status bar item from the glyph it draws.
enum MenuBarGlyphDescription {
    /**
     Returns the accessibility label for a status item.

     - Parameter item: The metric the status item represents.
     - Parameter glyph: The glyph drawn on the item, or nil when it has no value yet.
     - Returns: The item's name followed by its values, such as "CPU 12%". An item with no value yet returns its name.
     */
    static func text(item: MetricItemID, glyph: MenuBarGlyph?) -> String {
        let name = SettingsItemPresentation.name(for: item)
        guard let glyph else { return name }
        switch glyph {
        case .text(_, let value, _), .label(_, let value, _), .sparkline(_, _, let value, _),
             .ring(_, _, let value, _), .level(_, let value, _):
            return "\(name) \(value)"
        case .stacked(_, let top, let bottom, _):
            return "\(name) \(top) \(bottom)"
        case .bars:
            return name
        case .pressure(_, let level):
            return "\(name) \(String(describing: level))"
        }
    }
}
