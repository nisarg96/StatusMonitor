import Foundation

/// Builds the glyph for a status bar item from the current snapshot.
public enum MenuBarGlyphBuilder {
    /**
     Builds the glyph for one item.

     Returns nil when the item has no value yet, so the caller can show its icon alone. Before the first sample the
     value is not real, so the result is nil. The renderer for each item and state comes from `MenuBarGlyphTable`.

     - Parameters:
       - item: The status bar item.
       - snapshot: The latest system snapshot.
       - config: The item's appearance and alert settings.
       - history: Recent samples per series, used by the sparkline and bar styles.
       - physicalMemoryBytes: Physical RAM in bytes, used to turn used RAM into a percentage.
       - ramThresholdPercent: The RAM alert threshold, in percent of physical RAM.
       - cpuMode: How the CPU item is shown: CPU percent, or used RAM in GB.
       - networkDirections: The network directions that are shown. Defaults to both.
     - Returns: The glyph, or nil when the item has no value yet.
     */
    public static func glyph(
        for item: MetricItemID,
        snapshot: SystemSnapshot,
        config: MenuBarItemConfig,
        history: [HistorySeries: SampleHistory],
        physicalMemoryBytes: UInt64,
        ramThresholdPercent: Int = AutoCleanThreshold.defaultPercent,
        cpuMode: CPUDisplayMode = .percent,
        networkDirections: [NetworkDirection] = NetworkDirection.allCases,
        ramUnit: RAMDisplayUnit = .gigabytes,
        ramBasis: UsageBasis = .used,
        cpuBasis: UsageBasis = .used
    ) -> MenuBarGlyph? {
        guard snapshot.isSampled else { return nil }
        let inputs = MenuBarGlyphInputs(
            snapshot: snapshot,
            config: config,
            history: history,
            physicalMemoryBytes: physicalMemoryBytes,
            ramThresholdPercent: ramThresholdPercent,
            cpuMode: cpuMode,
            networkDirections: networkDirections,
            ramUnit: ramUnit,
            ramBasis: ramBasis,
            cpuBasis: cpuBasis
        )
        let slot = MenuBarGlyphTable.slot(for: item, cpuMode: cpuMode)
        return MenuBarGlyphTable.renderers[slot]?(inputs)
    }

    /**
     Returns whether an item should be hidden right now because its value is idle.

     Only network and disk can be idle, and only when the user asked for it.

     - Parameters:
       - item: The status bar item.
       - snapshot: The latest system snapshot.
       - config: The item's config. `hideWhenIdle` turns the behaviour on, and `idleBelow` is the threshold in bytes
         per second.
       - networkDirections: The network directions that are shown. Only these count toward idle. Defaults to both.
     - Returns: True when `hideWhenIdle` is on and the item's rate is below `idleBelow`.
     */
    public static func isIdle(
        _ item: MetricItemID,
        snapshot: SystemSnapshot,
        config: MenuBarItemConfig,
        networkDirections: [NetworkDirection] = NetworkDirection.allCases
    ) -> Bool {
        guard config.hideWhenIdle else { return false }
        switch item {
        case .network:
            let rates = networkDirections.map { $0.rate(upBps: snapshot.upBps, downBps: snapshot.downBps) }
            return !rates.isEmpty && (rates.max() ?? 0) < config.idleBelow
        case .disk:
            guard let disk = snapshot.disk else { return false }
            return max(disk.readBps, disk.writeBps) < config.idleBelow
        default: return false
        }
    }
}
