import Foundation

/**
 Runs an action once after a quiet period.

 Calling `schedule` again before the delay ends replaces the pending action, so a burst of calls runs the last one once.
 */
public protocol DebounceScheduling: AnyObject {
    /**
     Schedules `action` to run after `delay`, replacing any pending action.

     - Parameters:
       - delay: Seconds to wait with no further `schedule` call.
       - action: The closure to run on the main thread once the delay ends.
     */
    func schedule(after delay: TimeInterval, action: @escaping () -> Void)

    /// Drops the pending action without running it.
    func cancel()
}
