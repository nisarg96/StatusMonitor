import Foundation
@testable import StatusMonitorCore

/// Stands in for `sudo -n -l`. The exit status changes only when a test says so.
final class ScriptedSudoRunner {
    var status: Int32
    /// Runs inside each call, before the status is returned. Lets a test act mid-check.
    var onRun: (() -> Void)?
    private(set) var calls = 0
    private(set) var lastArguments: [String] = []
    private(set) var lastTimeout: TimeInterval = 0

    init(status: Int32) {
        self.status = status
    }

    func run(_ arguments: [String], _ timeout: TimeInterval) -> Int32 {
        calls += 1
        lastArguments = arguments
        lastTimeout = timeout
        onRun?()
        return status
    }
}
