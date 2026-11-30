import Foundation

/**
 Builds the value text for chart tooltips.

 Uses the same units as the readouts, so a tooltip and its card never disagree.
 */
public enum ChartTooltipText {
    /**
     Builds the tooltip values for network throughput.

     - Parameters:
       - upBps: The upload rate, in bytes per second.
       - downBps: The download rate, in bytes per second.
     - Returns: Two strings: the upload, then the download, such as "↑ 1.2 MB/s" then "↓ 340.0 KB/s".
     */
    public static func network(upBps: Double, downBps: Double) -> [String] {
        ["↑ \(Format.rate(upBps))", "↓ \(Format.rate(downBps))"]
    }

    /**
     Builds the tooltip values for the network directions that are shown.

     Upload comes before download, as in `network(upBps:downBps:)`.

     - Parameters:
       - upBps: The upload rate, in bytes per second.
       - downBps: The download rate, in bytes per second.
       - directions: The directions that are shown.
     - Returns: One string per shown direction, such as "↓ 340.0 KB/s" when only download is shown.
     */
    public static func network(upBps: Double, downBps: Double, directions: [NetworkDirection]) -> [String] {
        [NetworkDirection.upload, .download]
            .filter { directions.contains($0) }
            .map { "\($0.arrow) \(Format.rate($0.rate(upBps: upBps, downBps: downBps)))" }
    }

    /**
     Builds the tooltip values for disk I/O.

     - Parameters:
       - readBps: The read rate, in bytes per second.
       - writeBps: The write rate, in bytes per second.
     - Returns: Two strings: the read, then the write, such as "R 2.0 KB/s" then "W 0 B/s".
     */
    public static func disk(readBps: Double, writeBps: Double) -> [String] {
        ["\(DiskMarker.read) \(Format.rate(readBps))", "\(DiskMarker.write) \(Format.rate(writeBps))"]
    }

    /**
     Builds the tooltip value for CPU load.

     - Parameters:
       - percent: The CPU load, in percent. Clamped to 0...100 by `Format.percent`.
     - Returns: One string, such as "CPU 12%".
     */
    public static func cpu(percent: Double) -> [String] {
        ["CPU \(Format.percent(percent))"]
    }
}
