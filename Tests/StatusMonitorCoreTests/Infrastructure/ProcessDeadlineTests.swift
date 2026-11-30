import Foundation
import Testing
@testable import StatusMonitorCore

/**
 These tests start a real `/bin/sleep` as a stand-in for `memory_pressure`. They never run `sudo` or `purge`.
 */
@Suite("Child process deadlines")
struct ProcessDeadlineTests {
    @Test("memory_pressure that never returns is killed after its deadline")
    func memoryPressureDeadline() {
        let started = Date()
        let command = MemoryPressureCommand(executablePath: "/bin/sleep", arguments: ["30"], timeout: 0.5)
        #expect(command.run() == -1)
        #expect(Date().timeIntervalSince(started) < 10)
    }
}
