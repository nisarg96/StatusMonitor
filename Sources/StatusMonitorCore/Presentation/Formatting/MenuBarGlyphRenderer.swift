import Foundation

/// Builds one item's glyph from the inputs, or nil when the item has no value.
typealias MenuBarGlyphRenderer = @Sendable (MenuBarGlyphInputs) -> MenuBarGlyph?
