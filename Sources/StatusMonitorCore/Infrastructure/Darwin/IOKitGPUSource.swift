import Foundation
import IOKit
import IOKit.ps

/// Reads GPU utilization and VRAM from the IOAccelerator service's PerformanceStatistics.
public struct IOKitGPUSource: GPUSource {
    /// Creates a source. It holds no state, so instances are interchangeable.
    public init() {}

    /**
     Reads the first IOAccelerator that reports usable statistics.

     - Returns: Utilization in percent and VRAM in bytes, or nil when no service reports a usable utilization value.
     */
    public func read() -> GPUReading? {
        var result: GPUReading?
        forEachService(matching: "IOAccelerator") { service in
            guard result == nil,
                  let stats = dictionaryProperty(service, "PerformanceStatistics") else { return }
            result = GPUStatisticsParser.parse(stats)
        }
        return result
    }
}
