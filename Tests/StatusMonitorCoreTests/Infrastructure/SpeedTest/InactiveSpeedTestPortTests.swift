import Testing
@testable import StatusMonitorCore

@Suite("InactiveSpeedTestPort")
struct InactiveSpeedTestPortTests {
    @Test("a run fails at once with serviceUnavailable and reports no progress")
    func runThrowsServiceUnavailable() async {
        await #expect(throws: SpeedTestError.serviceUnavailable) {
            try await InactiveSpeedTestPort().run { _ in
                Issue.record("progress must never be called")
            }
        }
    }
}
