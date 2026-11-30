import Foundation

/**
 Thermal and fan readings from the SMC.

 Reads run off the main thread. `latest()` returns the most recent completed reading without blocking, and
 `requestRefresh()` schedules the next one.
 */
public protocol ThermalSource: AnyObject {
    /**
     Opens the sensor connection and checks whether any reading works.

     Call once, off the main thread.

     - Returns: True when at least one thermal reading works.
     */
    func probe() -> Bool

    /**
     Returns the most recent completed reading.

     - Returns: The reading, or nil when none is available. Nil is never converted to 0.
     */
    func latest() -> ThermalReading?

    /**
     Starts a background read if none is in flight.

     This never blocks.
     */
    func requestRefresh()
}
