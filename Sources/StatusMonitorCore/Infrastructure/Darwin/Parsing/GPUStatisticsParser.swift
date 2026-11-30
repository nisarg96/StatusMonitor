import Foundation

/// Parses the IOAccelerator `PerformanceStatistics` dictionary, keeping the key-name knowledge out of the adapter.
enum GPUStatisticsParser {
    /**
     Builds a GPU reading from an IOAccelerator's `PerformanceStatistics` dictionary.

     VRAM is reported only when both used and free are present, because total = used + free.

     - Parameters:
       - stats: The `PerformanceStatistics` dictionary.
     - Returns: The reading, or nil when there is no usable utilization value.
     */
    static func parse(_ stats: [String: Any]) -> GPUReading? {
        guard let utilization = utilization(stats) else { return nil }

        var used: UInt64?
        var total: UInt64?
        if let usedBytes = IOValue.unsigned(stats["vramUsedBytes"]),
           let freeBytes = IOValue.unsigned(stats["vramFreeBytes"]) {
            used = usedBytes
            let sum = usedBytes.addingReportingOverflow(freeBytes)
            total = sum.overflow ? nil : sum.partialValue
        }
        return GPUReading(utilizationPercent: utilization, vramUsedBytes: used, vramTotalBytes: total)
    }

    /// Accepts a key only when its value is a valid percentage. Other values are discarded, not rescaled.
    private static func utilization(_ stats: [String: Any]) -> Double? {
        for key in ["Device Utilization %", "GPU Core Utilization"] {
            if let value = IOValue.double(stats[key]), (0...100).contains(value) {
                return value
            }
        }
        return nil
    }
}
