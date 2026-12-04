import Darwin
import Foundation

/**
 Runs one child process and stops it at a deadline, or earlier when an optional `stopWhen` check says so.

 Blocks the calling thread, so call it from a background queue. When stopped, the child gets SIGTERM, then
 SIGKILL two seconds later if it has not exited. The termination handler is set before launch, so an exit that
 happens at once is not missed.
 */
public enum BoundedProcessRunner {
    /// Seconds to wait after SIGTERM, and again after SIGKILL, before giving up on the child.
    static let killGrace: TimeInterval = 2
    /// Seconds to wait for output after the child has exited.
    static let drainGrace: TimeInterval = 1

    /**
     Runs an executable and waits for it, up to the deadline.

     SIGKILL goes only to the launched process. A grandchild it started as root (for example `purge` under
     `sudo`) is not signalled, because this process cannot signal root, and it may outlive the deadline.

     - Parameters:
       - executable: Absolute path of the executable.
       - arguments: Command-line arguments.
       - timeout: Seconds to wait before the child is stopped.
       - captureOutput: True to collect combined stdout and stderr. When false, both go to the null device.
       - stopWhen: Checked every `pollInterval` while the child runs. When it returns true, the child is stopped
         the same way as at the deadline. Nil means only the deadline stops the child.
       - pollInterval: Seconds between `stopWhen` checks.
     - Returns: The exit status (-1 if the process could not be launched or was stopped at the deadline or by
       `stopWhen`), the captured output, whether the deadline was hit, and whether `stopWhen` stopped it.
     */
    public static func run(
        executable: String,
        arguments: [String],
        timeout: TimeInterval,
        captureOutput: Bool = false,
        stopWhen: (() -> Bool)? = nil,
        pollInterval: TimeInterval = 0.25
    ) -> BoundedProcessRunnerResult {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        let pipe = captureOutput ? Pipe() : nil
        process.standardOutput = pipe ?? FileHandle.nullDevice
        process.standardError = pipe ?? FileHandle.nullDevice
        let exited = DispatchSemaphore(value: 0)
        process.terminationHandler = { _ in exited.signal() }
        do {
            try process.run()
        } catch {
            return BoundedProcessRunnerResult(status: -1, output: error.localizedDescription)
        }
        let collector = pipe.map { OutputCollector(handle: $0.fileHandleForReading) }

        let deadline = DispatchTime.now() + timeout
        var timedOut = false
        var stoppedEarly = false
        while true {
            let now = DispatchTime.now()
            if now >= deadline {
                timedOut = true
                break
            }
            let remaining = Double(deadline.uptimeNanoseconds - now.uptimeNanoseconds) / 1_000_000_000
            let slice = stopWhen == nil ? remaining : min(pollInterval, remaining)
            if exited.wait(timeout: .now() + slice) == .success {
                break
            }
            if stopWhen?() == true {
                stoppedEarly = true
                break
            }
        }
        if timedOut || stoppedEarly {
            process.terminate()
            if exited.wait(timeout: .now() + killGrace) == .timedOut {
                kill(process.processIdentifier, SIGKILL)
                _ = exited.wait(timeout: .now() + killGrace)
            }
        }
        let output = collector?.finish(waiting: drainGrace) ?? ""
        return BoundedProcessRunnerResult(
            status: timedOut || stoppedEarly ? -1 : process.terminationStatus,
            output: output,
            timedOut: timedOut,
            stoppedEarly: stoppedEarly
        )
    }
}
