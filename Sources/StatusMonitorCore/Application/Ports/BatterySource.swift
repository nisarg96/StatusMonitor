import Foundation

/// Internal battery state.
public protocol BatterySource {
    /**
     Reads the internal battery state.

     - Returns: The reading, or nil on a Mac without an internal battery or when it cannot be read. Nil is never
       converted to 0.
     */
    func read() -> BatteryReading?
}
