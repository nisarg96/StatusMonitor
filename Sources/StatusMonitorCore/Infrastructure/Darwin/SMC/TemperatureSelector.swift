import Foundation

/**
 Chooses the CPU temperature from the candidate sensors.

 Sensor key names differ between Intel and Apple Silicon generations, so this does not hardcode one key.
 It takes the hottest plausible reading from the CPU-prefixed sensors.
 */
enum TemperatureSelector {
    /**
     Returns the hottest plausible CPU temperature.

     Values outside 5...125 °C are rejected as bad reads.

     - Parameters:
       - values: Candidate temperatures in degrees Celsius.
     - Returns: The highest accepted value, or nil when none qualify.
     */
    static func hottestPlausible(_ values: [Double]) -> Double? {
        values.filter { $0 > 5 && $0 < 125 }.max()
    }

    /**
     Reports whether an SMC key name belongs to a CPU sensor.

     Only keys with the `TC`, `Tp` or `Te` prefix are considered CPU sensors.

     - Parameters:
       - key: The SMC key name.
     - Returns: True when the key has a CPU sensor prefix.
     */
    static func isCPUSensorKey(_ key: String) -> Bool {
        key.hasPrefix("TC") || key.hasPrefix("Tp") || key.hasPrefix("Te")
    }
}
