import Foundation
import Testing
@testable import StatusMonitorCore

/**
 These tests start a real `/bin/sleep` as a stand-in for a child process. They never run `sudo` or `purge`.
 */
@Suite("Child process deadlines")
struct ProcessDeadlineTests {
    @Test("a child process that never returns is killed after its deadline")
    func childDeadline() {
        let started = Date()
        let result = BoundedProcessRunner.run(executable: "/bin/sleep", arguments: ["30"], timeout: 0.5)
        #expect(result.status == -1)
        #expect(Date().timeIntervalSince(started) < 10)
    }

    @Test("a child is stopped early when stopWhen returns true, before its deadline")
    func stopWhenStopsEarly() {
        let started = Date()
        let result = BoundedProcessRunner.run(
            executable: "/bin/sleep", arguments: ["30"], timeout: 10, stopWhen: { true }
        )
        #expect(result.stoppedEarly)
        #expect(!result.timedOut)
        #expect(result.status == -1)
        #expect(Date().timeIntervalSince(started) < 5)
    }

    @Test("memory_pressure is stopped 0.2 s after the level reaches warning and returns 0")
    func warningStopsAfterSettle() {
        let level = FakeMemoryPressureSource()
        level.level = .warning
        let started = Date()
        let command = MemoryPressureCommand(
            executablePath: "/bin/sleep", arguments: ["30"], timeout: 10, settle: 0.2, level: level
        )
        #expect(command.run() == 0)
        #expect(Date().timeIntervalSince(started) < 5)
    }

    @Test("memory_pressure is stopped at the cap and returns 0 when the level stays normal")
    func normalStopsAtCap() {
        let level = FakeMemoryPressureSource()
        level.level = .normal
        let started = Date()
        let command = MemoryPressureCommand(
            executablePath: "/bin/sleep", arguments: ["30"], timeout: 0.5, settle: 0.2, level: level
        )
        #expect(command.run() == 0)
        #expect(Date().timeIntervalSince(started) < 10)
    }

    @Test("memory_pressure is stopped at the cap and returns 0 when the level cannot be read")
    func unreadableLevelStopsAtCap() {
        let level = FakeMemoryPressureSource()
        level.level = nil
        let command = MemoryPressureCommand(
            executablePath: "/bin/sleep", arguments: ["30"], timeout: 0.5, settle: 0.2, level: level
        )
        #expect(command.run() == 0)
    }

    @Test("memory_pressure that cannot be launched returns -1")
    func missingExecutableReturnsNegativeOne() {
        let level = FakeMemoryPressureSource()
        level.level = .normal
        let command = MemoryPressureCommand(
            executablePath: "/nonexistent/memory_pressure", arguments: ["-l", "warn"],
            timeout: 0.5, settle: 0.2, level: level
        )
        #expect(command.run() == -1)
    }
}
