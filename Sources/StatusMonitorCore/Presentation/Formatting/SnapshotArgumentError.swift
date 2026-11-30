import Foundation

/// Why `--snapshot` arguments were rejected.
public enum SnapshotArgumentError: Error, Equatable, Sendable {
    /// No usable folder follows the flag: none is given, or it is empty or another flag.
    case missingFolder

    /**
     The message for stderr: the reason, then the usage line.
     */
    public var message: String {
        "--snapshot expects a folder to write the PNG files into.\n\(SnapshotArguments.usage)"
    }
}
