import Foundation

/// Everything a menu bar renderer may read, bundled so each renderer takes one argument.
struct MenuBarGlyphInputs: Sendable {
    /// The latest system snapshot.
    let snapshot: SystemSnapshot
    /// The item's appearance and alert settings.
    let config: MenuBarItemConfig
    /// Recent samples per series, used by the sparkline and bar styles.
    let history: [HistorySeries: SampleHistory]
    /// Physical RAM in bytes. Zero when unknown.
    let physicalMemoryBytes: UInt64
    /// The RAM alert threshold, in percent of physical RAM.
    let ramThresholdPercent: Int
    /// How the CPU item is shown: CPU percent, or used RAM in GB.
    let cpuMode: CPUDisplayMode
    /// The network directions that are shown. The network item draws only these.
    let networkDirections: [NetworkDirection]
    /// The unit of the RAM value: GB, or a percentage.
    var ramUnit: RAMDisplayUnit = .gigabytes
    /// Whether the RAM value shows used or free memory.
    var ramBasis: UsageBasis = .used
    /// Whether the CPU value shows used or free CPU.
    var cpuBasis: UsageBasis = .used

    /// The item's display style.
    var style: MenuBarItemStyle { config.style }

    /// The percent series, flipped to the free share when the basis is free, for the bar and sparkline levels.
    func shownLevels(_ series: HistorySeries, basis: UsageBasis) -> [Double] {
        let values = levels(series, percentScale: true)
        return basis == .used ? values : values.map { 1 - $0 }
    }

    /// The CPU value text for the basis, without a "free" label: "12%" or "88%".
    func cpuValueText(_ cpuPercent: Double) -> String {
        Format.percent(cpuBasis.percent(fromUsed: cpuPercent))
    }

    /// The RAM value text in percent for the basis, without a "free" label: "56%" or "44%".
    func ramPercentText(usedPercent: Double) -> String {
        Format.percent(ramBasis.percent(fromUsed: usedPercent))
    }

    /// The RAM value text for the unit and basis, without a "free" label: "9.0 GB", "7.0 GB", "56%" or "44%".
    func ramValueText(usedBytes: UInt64, usedPercent: Double) -> String {
        switch ramUnit {
        case .gigabytes:
            let shown = ramBasis == .used ? usedBytes : physicalMemoryBytes - min(usedBytes, physicalMemoryBytes)
            return Format.gib(shown)
        case .percent:
            return ramPercentText(usedPercent: usedPercent)
        }
    }

    /**
     Returns whether a value is above the item's alert threshold.

     Alerts apply only when the user set a threshold for the item.

     - Parameters:
       - value: The value, in the item's own unit.
     - Returns: True when the item has a threshold and `value` is above it.
     */
    func isAlert(_ value: Double) -> Bool {
        guard let threshold = config.alertAbove else { return false }
        return value > threshold
    }

    /// Used RAM as a percentage of physical RAM. Nil until the Mac's physical memory is known.
    var ramUsedPercent: Double? {
        snapshot.memoryUsedBytes.flatMap {
            RAMAlertLevel.usedPercent(usedBytes: $0, physicalBytes: physicalMemoryBytes)
        }
    }

    /**
     Maps a history series to values scaled to 0...1.

     Percent series use a fixed 0...100 scale. Rate series scale to their own peak, so a quiet network still shows
     its shape. Empty history gives no levels.

     - Parameters:
       - series: The series to read.
       - percentScale: True to scale from 0...100. False to scale to the series' own peak.
     - Returns: One level per sample, oldest first.
     */
    func levels(_ series: HistorySeries, percentScale: Bool) -> [Double] {
        guard let values = history[series]?.values, !values.isEmpty else { return [] }
        if percentScale {
            return values.map { min(1, max(0, $0 / 100)) }
        }
        let peak = values.max() ?? 0
        guard peak > 0 else { return values.map { _ in 0 } }
        return values.map { $0 / peak }
    }
}
