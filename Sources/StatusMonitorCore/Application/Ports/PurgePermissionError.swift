import Foundation

/// Reasons an install or uninstall of the purge permission fails. Each case has a user-facing `errorDescription`.
public enum PurgePermissionError: LocalizedError, Equatable {
    /// The user name contains characters that are not allowed in a sudoers rule.
    case unsafeUserName
    /// The administrator prompt was cancelled. Nothing was changed.
    case cancelled
    /// The administrator prompt was not answered before the deadline. Nothing was changed.
    case timedOut
    /// The system refused the change. The associated value is the output of the failed command.
    case commandFailed(String)

    /// A message that describes the failure and can be shown to the user.
    public var errorDescription: String? {
        switch self {
        case .unsafeUserName:
            return "The user name contains characters that are not allowed in a sudoers rule."
        case .cancelled:
            return "Cancelled. No change was made."
        case .timedOut:
            return "The administrator prompt timed out. No change was made."
        case .commandFailed(let detail):
            return "The system refused the change. \(detail)"
        }
    }
}
