import Foundation

/**
 DebounceScheduling backed by a one-shot Timer on the main run loop.

 Each `schedule` call invalidates the previous timer, so only the last action runs.
 */
public final class RunLoopDebouncer: DebounceScheduling {
    private var timer: Timer?

    /// Creates a debouncer with nothing pending.
    public init() {}

    /**
     Runs `action` on the main run loop after `delay`, replacing any pending action.

     - Parameters:
       - delay: Seconds to wait.
       - action: Closure called once when the delay ends.
     */
    public func schedule(after delay: TimeInterval, action: @escaping () -> Void) {
        timer?.invalidate()
        let newTimer = Timer(timeInterval: delay, repeats: false) { _ in action() }
        RunLoop.main.add(newTimer, forMode: .common)
        timer = newTimer
    }

    /// Drops the pending action, if there is one.
    public func cancel() {
        timer?.invalidate()
        timer = nil
    }
}
