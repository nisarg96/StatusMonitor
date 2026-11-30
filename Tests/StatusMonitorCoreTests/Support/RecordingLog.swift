import Foundation
@testable import StatusMonitorCore

final class RecordingLog: RemediationLogWriter {
    private(set) var entries: [RemediationLogEntry] = []

    func write(_ entry: RemediationLogEntry) {
        entries.append(entry)
    }
}
