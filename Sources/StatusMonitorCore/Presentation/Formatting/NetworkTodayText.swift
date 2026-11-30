import Foundation

/// The "Today" totals line on the popover's Network card.
public enum NetworkTodayText {
    /**
     Builds the line for the shown directions.

     - Parameters:
       - today: Today's totals.
       - directions: The directions the user has switched on.
     - Returns: For example "Today ↑ 1.0 MB · ↓ 2.0 MB", or nil when no direction is shown.
     */
    public static func line(today: DailyTraffic, directions: [NetworkDirection]) -> String? {
        var parts: [String] = []
        if directions.contains(.upload) { parts.append("↑ \(ByteCountFormat.text(today.upBytes))") }
        if directions.contains(.download) { parts.append("↓ \(ByteCountFormat.text(today.downBytes))") }
        return parts.isEmpty ? nil : "Today " + parts.joined(separator: " · ")
    }
}
