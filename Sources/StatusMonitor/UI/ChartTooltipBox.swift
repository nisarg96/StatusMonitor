import StatusMonitorCore
import SwiftUI

/**
 The tooltip, placed on the side of the guide with the most room, so it stays inside the chart.

 It sits 6 points clear of the guide.
 */
struct ChartTooltipBox: View {
    /// The hovered sample's time and value text.
    let readout: ChartHover.Readout
    /// The guide's x position, in points.
    let guideX: Double
    /// The chart's width, in points.
    let width: Double

    var body: some View {
        let onLeft = guideX < width / 2
        let inset = onLeft ? guideX + 6 : width - guideX + 6
        box
            .padding(.leading, onLeft ? inset : 0)
            .padding(.trailing, onLeft ? 0 : inset)
            .frame(width: width, alignment: onLeft ? .leading : .trailing)
    }

    private var box: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(readout.timeText)
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(PopoverPalette.secondaryText)
            Text(readout.valueText)
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(PopoverPalette.text)
                .fixedSize(horizontal: true, vertical: false)
        }
        .fixedSize(horizontal: true, vertical: true)
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(RoundedRectangle(cornerRadius: 6).fill(PopoverPalette.tooltipFill))
        .overlay(RoundedRectangle(cornerRadius: 6).stroke(PopoverPalette.cardBorder, lineWidth: 1))
    }
}
