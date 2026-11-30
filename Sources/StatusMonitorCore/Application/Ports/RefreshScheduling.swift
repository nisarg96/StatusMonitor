import Foundation

/**
 Drives periodic refreshes. The Infrastructure adapter uses a RunLoop timer.

 Calling `schedule` replaces any previous cadence, so there is only ever one timer.
 */
public protocol RefreshScheduling: AnyObject {
    /**
     Starts calling `action` at a fixed interval, replacing any earlier schedule.

     - Parameters:
       - interval: Seconds between calls.
       - action: The closure to run on each tick.
     */
    func schedule(every interval: TimeInterval, action: @escaping () -> Void)

    /// Stops the timer.
    func cancel()
}
