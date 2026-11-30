import StatusMonitorCore
import SwiftUI

/**
 A sparkline that follows the pointer.

 Hovering shows a guide at the nearest sample, a dot on each line, and a tooltip with that sample's time and values.
 The nearest sample and the tooltip text come from `ChartHover`. It uses `onContinuousHover`, so it runs on macOS 13.
 */
struct ChartHoverChart: View {
    /// The lines to draw. The tooltip's time comes from the first line.
    let lines: [ChartLine]
    /// Fixed scale for percentages. Nil fits the data.
    let yDomain: ClosedRange<Double>?
    /// The accessible name of the chart, such as "CPU history".
    var accessibilityName = "History"
    /// The height of the chart, in points.
    var height: CGFloat = 34
    /// Returns the value text for the sample at an index of the first line.
    let tooltip: (Int) -> [String]

    @StateObject private var pointer = ChartPointerTracker()

    var body: some View {
        GeometryReader { proxy in
            let width = Double(proxy.size.width)
            ZStack(alignment: .topLeading) {
                ForEach(lines) { line in
                    SparklineShape(history: line.history, domain: domain)
                        .stroke(line.color, style: StrokeStyle(
                            lineWidth: 1.5, lineCap: .round, lineJoin: .round,
                            dash: line.dashed ? [4, 3] : []
                        ))
                }
                if let pointerX = pointer.position, let readout = ChartHover.readout(
                    atX: pointerX, width: width, times: primaryTimes, parts: tooltip
                ) {
                    HoverOverlay(
                        readout: readout, lines: lines, domain: domain,
                        width: width, height: Double(height), pointerX: pointerX
                    )
                }
            }
            .frame(width: proxy.size.width, height: height, alignment: .topLeading)
            .contentShape(Rectangle())
            .onContinuousHover { phase in
                switch phase {
                case .active(let location): pointer.position = Double(location.x)
                case .ended: pointer.position = nil
                }
            }
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityName)
        .accessibilityValue(latestText)
    }

    /// The tooltip text of the newest sample, spoken as the chart's value.
    private var latestText: String {
        guard !primaryTimes.isEmpty else { return "No data" }
        return "latest " + tooltip(primaryTimes.count - 1).joined(separator: ", ")
    }

    private var primaryTimes: [Date] {
        lines.first?.history.times ?? []
    }

    /// The fixed domain, or 0 to the peak across all lines (at least 1, so a flat line is not divided by zero).
    private var domain: ClosedRange<Double> {
        if let yDomain { return yDomain }
        let peak = lines.flatMap { $0.history.values }.max() ?? 1
        return 0...max(1, peak)
    }
}
