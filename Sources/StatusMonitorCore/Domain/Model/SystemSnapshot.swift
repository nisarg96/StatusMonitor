import Foundation

/**
 Everything the app can display, sampled at one instant.

 A nil optional field means "not shown". It never means zero.
 */
public struct SystemSnapshot: Equatable, Sendable {
    /// Busy CPU percentage, 0...100.
    public var cpuPercent: Double
    /// Used RAM in bytes (app + wired + compressed).
    public var memoryUsedBytes: UInt64?
    /// Bytes per second received on the included interfaces.
    public var downBps: Double
    /// Bytes per second sent on the included interfaces.
    public var upBps: Double
    /**
     Bytes received since the previous sample.

     Traffic totals add these directly, so a long gap (sleep, or a paused collector) is counted by the bytes that moved,
     not by rate times the nominal interval.
     */
    public var downBytesSinceLastSample: Double
    /// Bytes sent since the previous sample. See `downBytesSinceLastSample`.
    public var upBytesSinceLastSample: Double

    /// The GPU reading, or nil when not shown.
    public var gpu: GPUReading?
    /// The memory pressure level, or nil when not shown.
    public var memoryPressure: MemoryPressureLevel?
    /// The disk throughput, or nil when not shown.
    public var disk: DiskRates?
    /// The battery reading, or nil when not shown.
    public var battery: BatteryReading?
    /// The thermal reading, or nil when not shown.
    public var thermal: ThermalReading?
    /**
     False until a reading has its CPU and rate baselines, so the values above are not yet real.

     Unsampled items show their icon alone, and the popover shows "--". Snapshots built by hand count as sampled.
     */
    public var isSampled: Bool

    /**
     Creates a snapshot. Every parameter has a default.

     - Parameters:
       - cpuPercent: Busy CPU percentage, 0...100. Defaults to 0.
       - memoryUsedBytes: Used RAM in bytes, or nil when the read failed. Defaults to 0.
       - downBps: Bytes per second received. Defaults to 0.
       - upBps: Bytes per second sent. Defaults to 0.
       - downBytesSinceLastSample: Bytes received since the previous sample. Defaults to 0.
       - upBytesSinceLastSample: Bytes sent since the previous sample. Defaults to 0.
       - gpu: The GPU reading, or nil when not shown.
       - memoryPressure: The memory pressure level, or nil when not shown.
       - disk: The disk throughput, or nil when not shown.
       - battery: The battery reading, or nil when not shown.
       - thermal: The thermal reading, or nil when not shown.
       - isSampled: Whether the values are real readings. Defaults to true, because hand-built snapshots count as
         sampled.
     */
    public init(
        cpuPercent: Double = 0,
        memoryUsedBytes: UInt64? = 0,
        downBps: Double = 0,
        upBps: Double = 0,
        downBytesSinceLastSample: Double = 0,
        upBytesSinceLastSample: Double = 0,
        gpu: GPUReading? = nil,
        memoryPressure: MemoryPressureLevel? = nil,
        disk: DiskRates? = nil,
        battery: BatteryReading? = nil,
        thermal: ThermalReading? = nil,
        isSampled: Bool = true
    ) {
        self.isSampled = isSampled
        self.cpuPercent = cpuPercent
        self.memoryUsedBytes = memoryUsedBytes
        self.downBps = downBps
        self.upBps = upBps
        self.downBytesSinceLastSample = downBytesSinceLastSample
        self.upBytesSinceLastSample = upBytesSinceLastSample
        self.gpu = gpu
        self.memoryPressure = memoryPressure
        self.disk = disk
        self.battery = battery
        self.thermal = thermal
    }

    /**
     Returns a copy with every optional collector that is not enabled cleared.

     A just-disabled collector disappears immediately instead of lingering until the next sample.

     - Parameter enabled: The optional collectors that are still enabled.
     - Returns: The copy, with each collector outside `enabled` set to nil.
     */
    public func retaining(_ enabled: Set<CollectorKind>) -> SystemSnapshot {
        var copy = self
        if !enabled.contains(.gpu) { copy.gpu = nil }
        if !enabled.contains(.memoryPressure) { copy.memoryPressure = nil }
        if !enabled.contains(.disk) { copy.disk = nil }
        if !enabled.contains(.battery) { copy.battery = nil }
        if !enabled.contains(.thermal) { copy.thermal = nil }
        return copy
    }
}
