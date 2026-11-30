import Foundation
import Testing
@testable import StatusMonitorCore

final class SpeedTestStubBook: @unchecked Sendable {
    static let shared = SpeedTestStubBook()

    private let lock = NSLock()
    private var handler: SpeedTestStubHandler = { _, _ in .respond(status: 200, bodyBytes: 0) }
    private var started = 0
    private var stopped = 0
    private var unexpected: [String] = []

    func reset(handler: @escaping SpeedTestStubHandler) {
        lock.lock()
        defer { lock.unlock() }
        self.handler = handler
        started = 0
        stopped = 0
        unexpected = []
    }

    func currentHandler() -> SpeedTestStubHandler {
        lock.lock()
        defer { lock.unlock() }
        return handler
    }

    func recordStart() {
        lock.lock()
        defer { lock.unlock() }
        started += 1
    }

    func recordStop() {
        lock.lock()
        defer { lock.unlock() }
        stopped += 1
    }

    func recordUnexpected(_ description: String) {
        lock.lock()
        defer { lock.unlock() }
        unexpected.append(description)
    }

    var requestsStarted: Int {
        lock.lock()
        defer { lock.unlock() }
        return started
    }

    var requestsStopped: Int {
        lock.lock()
        defer { lock.unlock() }
        return stopped
    }

    var unexpectedRequests: [String] {
        lock.lock()
        defer { lock.unlock() }
        return unexpected
    }
}
