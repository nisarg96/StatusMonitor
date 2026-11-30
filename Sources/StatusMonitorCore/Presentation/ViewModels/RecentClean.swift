import Foundation

/**
 One finished clean and when it ran.

 `CleanOutcome` has no time of its own, so the caller supplies it.
 */
public struct RecentClean: Equatable, Sendable {
    /// When the clean ran.
    public let date: Date
    /// What the clean freed, or why it was skipped.
    public let outcome: CleanOutcome

    /**
     Creates a recent clean from its time and outcome.

     - Parameters:
       - date: When the clean ran.
       - outcome: What the clean freed, or why it was skipped.
     */
    public init(date: Date, outcome: CleanOutcome) {
        self.date = date
        self.outcome = outcome
    }
}
