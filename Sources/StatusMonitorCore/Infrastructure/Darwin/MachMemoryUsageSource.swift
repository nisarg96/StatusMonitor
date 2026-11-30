import Darwin

/**
 Reads used RAM with `host_statistics64(HOST_VM_INFO64)`.

 It uses the same definition of "used" as Activity Monitor.
 */
public struct MachMemoryUsageSource: MemoryUsageSource {
    /// Creates a source. It holds no state, so instances are interchangeable.
    public init() {}

    /**
     Reads used RAM in bytes.

     Used = app memory + wired + compressed. App memory = internal pages - purgeable pages. File-backed cache is
     excluded. The page count is multiplied by the system page size.

     - Returns: Used bytes, or nil when the kernel call fails.
     */
    public func readUsedBytes() -> UInt64? {
        var stats = vm_statistics64_data_t()
        var count = mach_msg_type_number_t(
            MemoryLayout<vm_statistics64_data_t>.size / MemoryLayout<integer_t>.size
        )
        let capacity = Int(count)
        let host = mach_host_self()
        defer { mach_port_deallocate(mach_task_self_, host) }
        let kernelResult = withUnsafeMutablePointer(to: &stats) { ptr in
            ptr.withMemoryRebound(to: integer_t.self, capacity: capacity) {
                host_statistics64(host, HOST_VM_INFO64, $0, &count)
            }
        }
        guard kernelResult == KERN_SUCCESS else { return nil }

        let internalPages = UInt64(stats.internal_page_count)
        let purgeable = UInt64(stats.purgeable_count)
        let appPages = internalPages > purgeable ? internalPages - purgeable : 0
        let pages = appPages + UInt64(stats.wire_count) + UInt64(stats.compressor_page_count)
        return pages * UInt64(getpagesize())
    }
}
