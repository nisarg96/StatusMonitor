import StatusMonitorCore
import SwiftUI

/**
 CPU and memory: CPU percent with a bar, RAM in the chosen unit with a bar, an optional Quick clean button, and the
 hoverable CPU chart. The CPU and RAM rows show used or free share, as chosen in Settings.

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
    /// Memory Clean. When set, the card shows a Quick clean button that runs the clean. Nil hides it.
    let quickClean: MemoryCleanViewModel?
    /// The unit of the RAM row: GB, or a percentage of physical RAM.
    let ramUnit: RAMDisplayUnit
    /// Whether the RAM row and its bar show used or free memory.
    let ramBasis: UsageBasis
    /// Whether the CPU row and its bar show used or free CPU.
    let cpuBasis: UsageBasis
    /// Called with the new visibility when the section's checkbox changes.
    let onToggle: (Bool) -> Void

    /// The CPU percent for the basis: used CPU, or 100 minus it when showing free.
    private var cpuShownPercent: Double {
        cpuBasis.percent(fromUsed: snapshot.cpuPercent)
    }

    /// The CPU value text for the basis: "12%" or "88% free".
    private var cpuText: String {
        Format.percent(cpuShownPercent) + (cpuBasis == .free ? " free" : "")
    }

    var body: some View {
        PopoverSectionCard(title: "CPU and memory", shown: settings.showCPU, onToggle: onToggle) {
            VStack(alignment: .leading, spacing: 8) {
                PopoverValueRow(label: "CPU", value: cpuText)
                PopoverBar(fraction: BarFraction.percent(cpuShownPercent))
                if let usedBytes = snapshot.memoryUsedBytes,
                   let ramText = RAMReadoutText.text(
                       usedBytes: usedBytes, physicalBytes: physicalBytes, unit: ramUnit, basis: ramBasis
                   ) {
                    PopoverValueRow(
                        label: "RAM",
                        value: ramText,
                        accent: PopoverPalette.color(for: ramAccent)
                    )
                    PopoverBar(
                        fraction: BarFraction.ratio(
                            used: ramBasis.bytes(fromUsed: usedBytes, physicalBytes: physicalBytes),
                            total: physicalBytes
                        ),
                        fill: PopoverPalette.color(for: ramAccent)
                    )
                    if let quickClean {
                        PopoverQuickCleanButton(clean: quickClean)
                    }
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

/**
 Quick clean: runs the clean from the CPU card. It observes the clean view model, so it disables while a
 clean runs. While a clean runs it shows an animated spinner, because the clean reports no progress fraction.
 */
struct PopoverQuickCleanButton: View {
    /// The clean view model that runs the clean and reports whether one is running.
    @ObservedObject var clean: MemoryCleanViewModel

    var body: some View {
        HStack(spacing: 8) {
            Spacer()
            if clean.isCleaning {
                ProgressView()
                    .progressViewStyle(.circular)
                    .controlSize(.small)
                Text("Cleaning…")
                    .font(.system(size: 12))
                    .foregroundStyle(PopoverPalette.secondaryText)
            }
            Button("Quick clean") { clean.clean(.memory) }
                .buttonStyle(PopoverButtonStyle(prominent: false))
                .disabled(clean.isCleaning)
                .accessibilityLabel("Quick clean memory")
                .help("Runs the memory clean: purge, memory pressure, purge. Takes up to about 30 s.")
        }
    }
}
