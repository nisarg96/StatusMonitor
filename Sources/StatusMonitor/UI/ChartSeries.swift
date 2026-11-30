import Charts
import StatusMonitorCore
import SwiftUI

/// One line on a chart. Used by the Settings history preview; the popover uses `ChartLine` for its hover charts.
struct ChartSeries: Identifiable {
    /// The series' identifier, which names it in the chart's data.
    let id: String
    /// The samples, oldest first.
    let values: [Double]
    /// The line's colour.
    let color: Color
    /// Draws the line dashed when true.
    var dashed = false
}
