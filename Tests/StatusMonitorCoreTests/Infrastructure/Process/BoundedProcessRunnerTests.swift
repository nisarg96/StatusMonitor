import Foundation
import Testing
@testable import StatusMonitorCore

/**
 These tests start real, harmless child processes (`/bin/sleep`, `/usr/bin/true`, `/usr/bin/false`, `/bin/echo`).
 They never run `sudo`, `purge` or `osascript`.
 */
@Suite("BoundedProcessRunner")
struct BoundedProcessRunnerTests {
    @Test("a sleep process that never returns is stopped at its deadline and reported as timed out")
    func deadline() {
        let started = Date()
        let result = BoundedProcessRunner.run(executable: "/bin/sleep", arguments: ["30"], timeout: 0.5)
        #expect(result.status == -1)
        #expect(result.timedOut)
        #expect(Date().timeIntervalSince(started) < 10)
    }

    @Test("a command that finishes in time returns its exit status and is not timed out")
    func exitStatus() {
        let result = BoundedProcessRunner.run(executable: "/usr/bin/true", arguments: [], timeout: 5)
        #expect(result.status == 0)
        #expect(!result.timedOut)
        #expect(BoundedProcessRunner.run(executable: "/usr/bin/false", arguments: [], timeout: 5).status == 1)
    }

    @Test("a missing executable returns -1 without a timeout")
    func launchFailure() {
        let result = BoundedProcessRunner.run(executable: "/nonexistent/tool", arguments: [], timeout: 5)
        #expect(result.status == -1)
        #expect(!result.timedOut)
    }

    @Test("output is captured only when requested")
    func outputCapture() {
        let captured = BoundedProcessRunner.run(
            executable: "/bin/echo", arguments: ["hello"], timeout: 5, captureOutput: true
        )
        #expect(captured.output.trimmingCharacters(in: .whitespacesAndNewlines) == "hello")
        let discarded = BoundedProcessRunner.run(executable: "/bin/echo", arguments: ["hello"], timeout: 5)
        #expect(discarded.output.isEmpty)
    }
}
