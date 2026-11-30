import Foundation

/**
 One executed step of a clean, with its exit code and the available-memory delta it produced.
 */
public struct CleanStep: Equatable, Sendable {
    /// The step's label, such as `purge`, `memory_pressure -l warn` or `purge (second pass)`.
    public let name: String
    /// The exit code of the step's command.
    public let exitCode: Int32?
    /// Available memory in bytes before the step, or nil when that reading is missing.
    public let availableBeforeBytes: UInt64?
    /// Available memory in bytes after the step, or nil when that reading is missing.
    public let availableAfterBytes: UInt64?

    /// Change in available memory across this step. Nil when either reading is missing. Never estimated.
    public var deltaBytes: Int64? {
        guard let before = availableBeforeBytes, let after = availableAfterBytes else { return nil }
        return Int64(bitPattern: after &- before)
    }
}
