import StatusMonitorCore
import SwiftUI

/// The item's recent history, drawn the same way as on its card. Shown only once there are samples.
struct SettingsItemHistory: View {
    /// The menu bar item whose history is shown.
    let item: MetricItemID
    /// The monitor that supplies the histories.
    @ObservedObject var monitor: MonitorViewModel

    var body: some View {
        let series = Self.series(for: item, histories: monitor.histories)
        if series.contains(where: { !$0.values.isEmpty }) {
            let domain = HistoryDomain.domain(for: item)
            SettingsGroup(title: "History") {
                HistoryChart(series: series, yDomain: domain)
                HistoryStats(stats: SeriesStatistics.of(series.first?.values ?? []),
                             format: { HistoryDomain.format(item, $0) })
            }
        }
    }

    /**
     Returns the chart series for an item, with their colours and dash styles.

     - Parameter item: The menu bar item.
     - Parameter histories: The histories keyed by series.
     - Returns: The series to chart. Items with no history return an empty list.
     */
    static func series(for item: MetricItemID, histories: [HistorySeries: SampleHistory]) -> [ChartSeries] {
        HistoryDomain.lines(for: item).map { line in
            ChartSeries(
                id: line.id,
                values: histories[line.series]?.values ?? [],
                color: line.isSecondary ? SettingsPalette.chartSecondary : SettingsPalette.chartPrimary,
                dashed: line.isSecondary
            )
        }
    }
}
