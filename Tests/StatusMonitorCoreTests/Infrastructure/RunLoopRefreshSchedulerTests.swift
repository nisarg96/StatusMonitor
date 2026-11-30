import Foundation
import Testing
@testable import StatusMonitorCore

@Suite("RunLoopRefreshScheduler")
struct RunLoopRefreshSchedulerTests {
    /// Runs the main run loop for a short time, so a timer scheduled on it can fire.
    @MainActor
    private func spin(_ seconds: TimeInterval) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    @MainActor
    @Test("a second schedule replaces the first, and cancel stops further calls")
    func replaceAndCancel() {
        let scheduler = RunLoopRefreshScheduler()
        var first = 0
        var second = 0
        scheduler.schedule(every: 0.02) { first += 1 }
        scheduler.schedule(every: 0.02) { second += 1 }
        spin(0.3)
        #expect(first == 0)
        #expect(second > 0)

        scheduler.cancel()
        let atCancel = second
        spin(0.2)
        #expect(second == atCancel)
    }
}
