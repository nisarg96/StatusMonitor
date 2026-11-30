@testable import StatusMonitorCore

extension ReadoutBuilder {
    /// Builds rows with 8 GiB of physical RAM, so tests that do not care about the RAM accent stay short.
    static func rows(for snapshot: SystemSnapshot, settings: MetricSettings) -> [ReadoutRow] {
        rows(for: snapshot, settings: settings, physicalMemoryBytes: 8 * 1_024 * 1_024 * 1_024)
    }
}
