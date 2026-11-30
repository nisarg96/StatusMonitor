import Foundation

/// GPU load from the accelerator's PerformanceStatistics. VRAM is optional: some GPUs do not report it.
public struct GPUReading: Equatable, Sendable {
    /// GPU utilization in percent, 0...100.
    public var utilizationPercent: Double
    /// VRAM in use, in bytes. Nil when the GPU does not report it.
    public var vramUsedBytes: UInt64?
    /// Total VRAM in bytes, which is used plus free. Nil when the GPU does not report it.
    public var vramTotalBytes: UInt64?

    /**
     Creates a GPU reading.

     - Parameters:
       - utilizationPercent: GPU utilization in percent, 0...100.
       - vramUsedBytes: VRAM in use, in bytes, or nil when not reported.
       - vramTotalBytes: Total VRAM in bytes, or nil when not reported.
     */
    public init(utilizationPercent: Double, vramUsedBytes: UInt64? = nil, vramTotalBytes: UInt64? = nil) {
        self.utilizationPercent = utilizationPercent
        self.vramUsedBytes = vramUsedBytes
        self.vramTotalBytes = vramTotalBytes
    }
}
