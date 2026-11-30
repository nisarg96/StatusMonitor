import Foundation

/// Parses the `--speed-test` diagnostic flag from the process arguments.
public enum SpeedTestArguments {
    /// The command-line flag that runs one speed test and prints the result.
    public static let flag = "--speed-test"

    private static let valueTakingFlags: Set<String> = [DumpSamplesArguments.flag, SnapshotArguments.flag]

    /**
     Reports whether the diagnostic was requested.

     The flag counts only in flag position. An argument that directly follows `--dump-samples` or `--snapshot` is
     that flag's value, so it is never read as `--speed-test`.

     - Parameter arguments: The process arguments, including the program name.
     - Returns: True when the flag appears after the program name and is not another flag's value.
     */
    public static func isRequested(_ arguments: [String]) -> Bool {
        arguments.enumerated().contains { index, argument in
            index > 0 && argument == flag && !valueTakingFlags.contains(arguments[index - 1])
        }
    }
}
