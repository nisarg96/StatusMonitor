import Foundation

/**
 Monotonic time source, injectable so rate calculations can be tested deterministically.

 The absolute value has no meaning. Only the difference between two readings is used.
 */
public protocol MonotonicClock {
    /**
     Reads the monotonic clock.

     - Returns: Nanoseconds from the monotonic clock.
     */
    func nanoseconds() -> UInt64
}
