import Foundation
@testable import StatusMonitorCore

/// Records each privileged command instead of showing the administrator prompt.
final class RecordingPrivilegedRunner {
    private(set) var commands: [String] = []

    func run(_ command: String) throws {
        commands.append(command)
    }
}
