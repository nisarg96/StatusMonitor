import Darwin
import Foundation

/**
 Runs one child process and stops it at a deadline.

 Blocks the calling thread, so call it from a background queue. At the deadline the child gets SIGTERM, then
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
     - Returns: The exit status (-1 if the process could not be launched or was stopped at the deadline),
       the captured output, and whether the deadline was hit.
     */
    public static func run(
        executable: String,
        arguments: [String],
        timeout: TimeInterval,
        captureOutput: Bool = false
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

        var timedOut = false
        if exited.wait(timeout: .now() + timeout) == .timedOut {
            timedOut = true
            process.terminate()
            if exited.wait(timeout: .now() + killGrace) == .timedOut {
                kill(process.processIdentifier, SIGKILL)
                _ = exited.wait(timeout: .now() + killGrace)
            }
        }
        let output = collector?.finish(waiting: drainGrace) ?? ""
        return BoundedProcessRunnerResult(
            status: timedOut ? -1 : process.terminationStatus,
            output: output,
            timedOut: timedOut
        )
    }
}
