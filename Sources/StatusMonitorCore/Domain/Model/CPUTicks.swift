import Foundation

/**
 Cumulative CPU tick counters since boot, from `host_cpu_load_info`.

 The counters are 32-bit and wrap on overflow.
 */
public struct CPUTicks: Equatable, Sendable {
    /// Ticks spent in user mode.
    public var user: UInt32
    /// Ticks spent in kernel mode.
    public var system: UInt32
    /// Ticks spent idle.
    public var idle: UInt32
    /// Ticks spent in user mode at nice priority.
    public var nice: UInt32

    /**
     Creates tick counters.

     - Parameters:
       - user: Ticks spent in user mode.
       - system: Ticks spent in kernel mode.
       - idle: Ticks spent idle.
       - nice: Ticks spent in user mode at nice priority.
     */
    public init(user: UInt32, system: UInt32, idle: UInt32, nice: UInt32) {
        self.user = user
        self.system = system
        self.idle = idle
        self.nice = nice
    }
}
