import Foundation
@testable import StatusMonitorCore

/// Keeps background work until the test runs it, so the caller's thread can be observed.
final class DeferredRunner {
    private(set) var pending: [() -> Void] = []

    func run(_ work: @escaping () -> Void, _ done: @escaping () -> Void) {
        pending.append {
            work()
            done()
        }
    }

    func drain() {
        let queued = pending
        pending = []
        queued.forEach { $0() }
    }
}
