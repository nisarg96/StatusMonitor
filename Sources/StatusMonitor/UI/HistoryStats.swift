import Charts
import StatusMonitorCore
import SwiftUI

/// Summary figures for a history, shown as small text under the chart. Hidden when there is no history.
struct HistoryStats: View {
    /// The minimum, average and maximum of the history, or nil when there is no history.
    let stats: SeriesStatistics?
    /// Formats one figure for display, such as a percent or a rate.
    let format: (Double) -> String

    var body: some View {
        if let stats {
            HStack(spacing: 12) {
                stat("Min", format(stats.minimum))
                stat("Avg", format(stats.average))
                stat("Max", format(stats.maximum))
                Spacer(minLength: 0)
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
    }

    private func stat(_ label: String, _ value: String) -> some View {
        HStack(spacing: 3) {
            Text(label)
            Text(value).monospacedDigit().foregroundStyle(.primary)
        }
    }
}
