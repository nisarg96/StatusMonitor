import Foundation

/// Maps each slot to the function that builds its glyph. Each function switches on the item's style.
enum MenuBarGlyphTable {
    /// The renderer for each slot.
    static let renderers: [MenuBarGlyphSlot: MenuBarGlyphRenderer] = [
        .item(.cpu): { MenuBarGlyphItems.cpu($0) },
        .cpuMemoryMode: { MenuBarGlyphItems.cpuMemory($0) },
        .item(.ram): { MenuBarGlyphItems.ram($0) },
        .item(.gpu): { MenuBarGlyphItems.gpu($0) },
        .item(.network): { MenuBarGlyphRates.network($0) },
        .item(.disk): { MenuBarGlyphRates.disk($0) },
        .item(.memoryPressure): { MenuBarGlyphItems.memoryPressure($0) },
        .item(.thermal): { MenuBarGlyphItems.thermal($0) },
        .item(.battery): { MenuBarGlyphItems.battery($0) }
    ]

    /**
     Returns the slot that renders an item in the given CPU mode.

     - Parameters:
       - item: The status bar item.
       - cpuMode: How the CPU item is shown.
     - Returns: `.cpuMemoryMode` for the CPU item in RAM mode, otherwise `.item(item)`.
     */
    static func slot(for item: MetricItemID, cpuMode: CPUDisplayMode) -> MenuBarGlyphSlot {
        item == .cpu && cpuMode == .memoryGB ? .cpuMemoryMode : .item(item)
    }
}
