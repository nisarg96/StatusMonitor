import Foundation

/// Kernel memory pressure level.
public protocol MemoryPressureSource {
    /**
     Reads the kernel memory pressure level.

     - Returns: The level, or nil when it cannot be read. Nil is never converted to a zero value.
     */
    func readLevel() -> MemoryPressureLevel?
}
