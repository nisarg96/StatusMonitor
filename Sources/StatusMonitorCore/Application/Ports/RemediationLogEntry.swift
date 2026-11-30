import Foundation

/// One line of the remediation log: when it was written and what happened.
public struct RemediationLogEntry: Equatable, Sendable {
    /// When the clean attempt was logged.
    public let timestamp: Date
    /**
     The log text.

     A skipped attempt reads `skipped: <reason> [<preset>, trigger: <trigger>]`. A clean that ran lists its total change
     in bytes, then each step's exit code and change. A missing reading is shown as `unmeasured`.
     */
    public let message: String

    /**
     Creates a log entry.

     - Parameters:
       - timestamp: When the clean attempt was logged.
       - message: The log text.
     */
    public init(timestamp: Date, message: String) {
        self.timestamp = timestamp
        self.message = message
    }
}
