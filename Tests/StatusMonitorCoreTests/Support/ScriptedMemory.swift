import Foundation
@testable import StatusMonitorCore

/// Returns a scripted sequence of available-memory readings, one per call. Empty means nil.
final class ScriptedMemory: AvailableMemorySource {
    var readings: [UInt64?]

    init(_ readings: [UInt64?]) {
        self.readings = readings
    }

    func readAvailableBytes() -> UInt64? {
        guard !readings.isEmpty else { return nil }
        return readings.removeFirst()
    }
}
