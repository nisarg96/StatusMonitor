import Foundation

/**
 The optional collectors.

 CPU, RAM, and network are always available and are not listed here. Each one is probed once at launch. If its probe
 fails, it is hidden everywhere and never shown as 0 or N/A.
 */
public enum CollectorKind: String, CaseIterable, Hashable, Sendable {
    /// GPU utilization and VRAM.
    case gpu
    /// The kernel memory pressure level.
    case memoryPressure
    /// Disk throughput.
    case disk
    /// The internal battery.
    case battery
    /// Thermal sensors and fans.
    case thermal
}
