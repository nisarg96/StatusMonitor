import Foundation

/// The outcome of one bounded child-process run.
public struct BoundedProcessRunnerResult: Equatable {
    /// The exit status, or -1 if the process could not be launched or was stopped at the deadline or early.
    public let status: Int32
    /// Combined stdout and stderr, decoded as UTF-8. Empty unless output capture was requested.
    public let output: String
    /// True when the process had not exited by the deadline and was stopped.
    public let timedOut: Bool
    /// True when a `stopWhen` check ended the process before it exited or the deadline passed.
    public let stoppedEarly: Bool

    /**
     Creates a result.

     - Parameters:
       - status: The exit status, or -1 when there is none.
       - output: Combined stdout and stderr.
       - timedOut: True when the deadline stopped the process.
       - stoppedEarly: True when the `stopWhen` check stopped the process.
     */
    public init(status: Int32, output: String, timedOut: Bool = false, stoppedEarly: Bool = false) {
        self.status = status
        self.output = output
        self.timedOut = timedOut
        self.stoppedEarly = stoppedEarly
    }
}
