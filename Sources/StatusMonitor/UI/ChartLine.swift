import StatusMonitorCore
import SwiftUI

/// One line of an interactive chart: its own timed samples, colour and dash style.
struct ChartLine: Identifiable {
    /// The line's identifier, which is also used as its dot's identity.
    let id: String
    /// The timed samples of this line.
    let history: TimedSampleHistory
    /// The line's colour.
    let color: Color
    /// Draws the line dashed when true.
    var dashed = false
}
