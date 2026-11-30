import Foundation
import IOKit
import IOKit.ps

/**
 Reads cumulative disk read and write bytes, summed across IOBlockStorageDriver services.

 Summing per driver instance may double-count if a virtual disk stacks on another driver. Physical disks are the
 main case.

 The registry lookup of the driver services is cached and repeated every `lookupInterval` reads, or at once when a
 cached service can no longer be read. The `Statistics` dictionary itself is read on every call.
 */
public final class IOKitDiskCounterSource: DiskCounterSource, @unchecked Sendable {
    /// Number of reads between two registry lookups of the driver services.
    static let lookupInterval = 30

    private let lock = NSLock()
    private var services: [io_service_t] = []
    private var readsSinceLookup = 0

    /// Creates a source with no cached services.
    public init() {}

    deinit {
        releaseServices()
    }

    /**
     Reads the summed cumulative disk byte counters.

     - Returns: Read and write totals in bytes since boot, or nil when no driver reports a counter.
     */
    public func readCounters() -> DiskCounters? {
        lock.lock()
        defer { lock.unlock() }
        if services.isEmpty || readsSinceLookup >= Self.lookupInterval {
            lookUpServices()
        }
        readsSinceLookup += 1
        var drivers = readStatistics()
        if drivers.count < services.count {
            lookUpServices()
            drivers = readStatistics()
        }
        return DiskStatisticsParser.counters(from: drivers)
    }

    private func readStatistics() -> [[String: Any]] {
        services.compactMap { dictionaryProperty($0, "Statistics") }
    }

    private func lookUpServices() {
        releaseServices()
        readsSinceLookup = 0
        forEachService(matching: "IOBlockStorageDriver") { service in
            IOObjectRetain(service)
            services.append(service)
        }
    }

    private func releaseServices() {
        for service in services { IOObjectRelease(service) }
        services.removeAll()
    }
}
