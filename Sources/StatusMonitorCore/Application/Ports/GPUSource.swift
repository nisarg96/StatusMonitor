import Foundation

/// GPU utilization and VRAM, read from IOAccelerator.
public protocol GPUSource {
    /**
     Reads the GPU utilization and, when the GPU reports them, its VRAM.

     - Returns: The reading, or nil when no usable utilization value is available. Nil is never converted to 0.
     */
    func read() -> GPUReading?
}
