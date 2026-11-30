import Charts
import StatusMonitorCore
import SwiftUI

/// Line chart of recent samples. Axes are hidden, so the chart stays compact in a card.
struct HistoryChart: View {
    /// The lines to draw, all sharing one y scale.
    let series: [ChartSeries]
    /// Fixed scale for percentages. Nil lets the chart fit its data.
    let yDomain: ClosedRange<Double>?

    var body: some View {
        let peak = series.flatMap(\.values).max() ?? 1
        let domain = yDomain ?? 0...max(1, peak)
        Chart {
            ForEach(series) { line in
                ForEach(Array(line.values.enumerated()), id: \.offset) { index, value in
                    LineMark(
                        x: .value("Sample", index),
                        y: .value(line.id, value),
                        series: .value("Series", line.id)
                    )
                    .foregroundStyle(line.color)
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: line.dashed ? [4, 3] : []))
                    .interpolationMethod(.linear)
                }
            }
        }
        .chartYScale(domain: domain)
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
        .frame(height: 40)
    }
}
