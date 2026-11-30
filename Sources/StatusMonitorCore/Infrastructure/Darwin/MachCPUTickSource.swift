import Darwin

/**
 Reads cumulative CPU tick counters with `host_statistics(HOST_CPU_LOAD_INFO)`.

 Does not shell out to `top` or `ps`.
 */
public struct MachCPUTickSource: CPUTickSource {
    /// Creates a source. It holds no state, so instances are interchangeable.
    public init() {}

    /**
     Reads the current cumulative CPU ticks.

     The kernel tuple is ordered user, system, idle, nice. The counters are 32-bit and wrap, so callers take
     deltas with wrapping subtraction.

     - Returns: The counters, or nil when the kernel call fails.
     */
    public func readTicks() -> CPUTicks? {
        var info = host_cpu_load_info_data_t()
        var count = mach_msg_type_number_t(
            MemoryLayout<host_cpu_load_info_data_t>.size / MemoryLayout<integer_t>.size
        )
        let capacity = Int(count)
        let host = mach_host_self()
        defer { mach_port_deallocate(mach_task_self_, host) }
        let kernelResult = withUnsafeMutablePointer(to: &info) { ptr in
            ptr.withMemoryRebound(to: integer_t.self, capacity: capacity) {
                host_statistics(host, HOST_CPU_LOAD_INFO, $0, &count)
            }
        }
        guard kernelResult == KERN_SUCCESS else { return nil }

        let ticks = info.cpu_ticks
        return CPUTicks(user: ticks.0, system: ticks.1, idle: ticks.2, nice: ticks.3)
    }
}
