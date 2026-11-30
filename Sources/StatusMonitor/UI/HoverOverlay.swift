import StatusMonitorCore
import SwiftUI

/// The guide, dots and tooltip for one hovered sample.
struct HoverOverlay: View {
    /// The hovered sample's index and its tooltip text.
    let readout: ChartHover.Readout
    /// The lines whose dots are drawn at the hovered sample.
    let lines: [ChartLine]
    /// The y scale that the dots are placed with.
    let domain: ClosedRange<Double>
    /// The chart's width, in points.
    let width: Double
    /// The chart's height, in points.
    let height: Double
    /// The pointer's x position, in points, used when the guide has no sample time to snap to.
    let pointerX: Double

    var body: some View {
        let times = lines.first?.history.times ?? []
        let guideX = guideXPosition(times: times)
        ZStack(alignment: .topLeading) {
            Path { path in
                path.move(to: CGPoint(x: guideX, y: 0))
                path.addLine(to: CGPoint(x: guideX, y: height))
            }
            .stroke(PopoverPalette.secondaryText.opacity(0.6), lineWidth: 1)

            ForEach(dots(), id: \.id) { dot in
                Circle()
                    .fill(dot.color)
                    .frame(width: 6, height: 6)
                    .position(x: dot.xPos, y: dot.yPos)
            }

            ChartTooltipBox(readout: readout, guideX: guideX, width: width)
        }
        .frame(width: width, height: height, alignment: .topLeading)
    }

    private func guideXPosition(times: [Date]) -> Double {
        guard readout.index < times.count else { return pointerX }
        return ChartHover.xPosition(forTime: times[readout.index], width: width, times: times) ?? pointerX
    }

    private func dots() -> [HoverDot] {
        lines.compactMap { line in
            guard let sample = line.history.samples[safe: readout.index] else { return nil }
            let times = line.history.times
            let xPos = ChartHover.xPosition(forTime: sample.time, width: width, times: times) ?? 0
            let yPos = ChartHover.yPosition(value: sample.value, domain: domain, height: height)
            return HoverDot(id: line.id, color: line.color, xPos: xPos, yPos: yPos)
        }
    }
}
