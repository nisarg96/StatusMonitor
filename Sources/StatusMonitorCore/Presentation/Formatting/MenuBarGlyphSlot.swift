import Foundation

/// Which renderer draws an item. Most items have one slot each; CPU has a second slot while it shows RAM in GB.
enum MenuBarGlyphSlot: Hashable {
    /// The renderer for one metric item.
    case item(MetricItemID)
    /// The CPU renderer used while the CPU item shows used RAM in GB.
    case cpuMemoryMode
}
