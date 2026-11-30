import Foundation
import Testing
@testable import StatusMonitorCore

final class SpeedTestProgressLog: @unchecked Sendable {
    private let lock = NSLock()
    private var events: [(progress: SpeedTestProgress, at: Date)] = []

    func record(_ progress: SpeedTestProgress) {
        lock.lock()
        defer { lock.unlock() }
        events.append((progress, Date()))
    }

    var all: [(progress: SpeedTestProgress, at: Date)] {
        lock.lock()
        defer { lock.unlock() }
        return events
    }

    var phases: [String] {
        all.map { event in
            switch event.progress {
            case .latency: return "latency"
            case .download: return "download"
            case .upload: return "upload"
            }
        }
    }
}
