import Foundation
@testable import StatusMonitorCore

/// Scripted purge executor. Counts availability checks and purge runs, and never runs sudo.
final class FakePurge: PrivilegedPurgeExecutor {
    var available = true
    var purgeExitCode: Int32 = 0
    private(set) var availabilityChecks = 0
    private(set) var purgeCalls = 0

    func isAvailable() -> Bool {
        availabilityChecks += 1
        return available
    }

    func purge() -> Int32 {
        purgeCalls += 1
        return purgeExitCode
    }
}
