import Foundation

/// Result of one clean attempt. A skipped attempt has no steps and carries the reason.
public struct CleanOutcome: Equatable, Sendable {
    /// The preset that was requested.
    public let preset: CleanPreset
    /// What started the clean. The Clean now buttons pass `manual` and Auto Clean passes `auto`.
    public let trigger: String
    /// Why the clean did not run, or nil when it ran.
    public let skippedReason: String?
    /// The executed steps, in order. Empty when the clean was skipped.
    public let steps: [CleanStep]

    /// Total change from before the first step to after the last. Nil when skipped or unmeasurable.
    public var totalDeltaBytes: Int64? {
        guard skippedReason == nil,
              let first = steps.first?.availableBeforeBytes,
              let last = steps.last?.availableAfterBytes else { return nil }
        return Int64(bitPattern: last &- first)
    }
}
