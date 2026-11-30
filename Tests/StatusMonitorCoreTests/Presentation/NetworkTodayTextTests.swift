import Testing
@testable import StatusMonitorCore

@Suite("NetworkTodayText")
struct NetworkTodayTextTests {
    private let today = DailyTraffic(day: "2026-01-01", downBytes: 2 * 1024 * 1024, upBytes: 1024 * 1024)

    @Test("both directions")
    func both() {
        #expect(NetworkTodayText.line(today: today, directions: [.upload, .download])
            == "Today ↑ 1.0 MB · ↓ 2.0 MB")
    }

    @Test("one direction")
    func one() {
        #expect(NetworkTodayText.line(today: today, directions: [.download]) == "Today ↓ 2.0 MB")
    }

    @Test("no direction gives nil")
    func none() {
        #expect(NetworkTodayText.line(today: today, directions: []) == nil)
    }
}
