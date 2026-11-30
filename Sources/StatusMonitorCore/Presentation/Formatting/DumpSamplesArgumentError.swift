import Foundation

/// Why `--dump-samples` arguments were rejected.
public enum DumpSamplesArgumentError: Error, Equatable, Sendable {
    /// The value after the flag is not a whole number.
    case notAnInteger
    /// The value after the flag is outside `DumpSamplesArguments.range`.
    case outOfRange

    /**
     The message for stderr: the reason, then the usage line.
     */
    public var message: String {
        let reason: String
        switch self {
        case .notAnInteger:
            reason = "--dump-samples expects a whole number."
        case .outOfRange:
            reason = "--dump-samples count must be between 1 and 1000."
        }
        return "\(reason)\n\(DumpSamplesArguments.usage)"
    }
}
