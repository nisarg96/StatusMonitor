import StatusMonitorCore
import SwiftUI

/**
 CPU and memory: CPU percent with a bar, used RAM as "used of total" with a bar, and the hoverable CPU chart.

 The total is the Mac's real physical RAM, so it is never a guess.
 */
struct PopoverCPUSection: View {
    /// The latest reading, which supplies the CPU percent and the used RAM.
    let snapshot: SystemSnapshot
    /// The settings, which supply the card's visibility.
    let settings: MetricSettings
    /// The RAM colour from the readout rules: orange or red as used RAM nears the Auto Clean threshold.
    let ramAccent: ReadoutAccent?
    /// The Mac's physical RAM in bytes. The RAM rows are hidden when this is zero.
    let physicalBytes: UInt64
    /// The CPU history charted by the hover chart.
    let history: TimedSampleHistory
    /// Called with the new visibility when the section's checkbox changes.
    let onToggle: (Bool) -> Void

    var body: some View {
        PopoverSectionCard(title: "CPU and memory", shown: settings.showCPU, onToggle: onToggle) {
            VStack(alignment: .leading, spacing: 8) {
                PopoverValueRow(label: "CPU", value: Format.percent(snapshot.cpuPercent))
                PopoverBar(fraction: BarFraction.percent(snapshot.cpuPercent))
                if let usedBytes = snapshot.memoryUsedBytes,
                   let ramText = RAMReadoutText.text(usedBytes: usedBytes, physicalBytes: physicalBytes) {
                    PopoverValueRow(
                        label: "RAM",
                        value: ramText,
                        accent: PopoverPalette.color(for: ramAccent)
                    )
                    PopoverBar(
                        fraction: BarFraction.ratio(used: usedBytes, total: physicalBytes),
                        fill: PopoverPalette.color(for: ramAccent)
                    )
                } else if snapshot.memoryUsedBytes == nil, physicalBytes > 0 {
                    PopoverValueRow(label: "RAM", value: ReadoutBuilder.emptyValue)
                }
                if !history.samples.isEmpty {
                    ChartHoverChart(
                        lines: [ChartLine(id: "cpu", history: history, color: PopoverPalette.fill)],
                        yDomain: 0...100,
                        accessibilityName: "CPU history",
                        tooltip: { index in
                            history.value(at: index).map { ChartTooltipText.cpu(percent: $0) } ?? []
                        }
                    )
                }
            }
        }
    }
}
