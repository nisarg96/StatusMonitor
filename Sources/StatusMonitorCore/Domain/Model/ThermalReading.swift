import Foundation

/// Thermal sensors and fans from the SMC. Fanless Macs report an empty fan list.
public struct ThermalReading: Equatable, Sendable {
    /// CPU temperature in degrees Celsius, or nil when unavailable.
    public var cpuTemperatureC: Double?
    /// The fans the SMC reports. Empty on a fanless Mac.
    public var fans: [FanSpeed]

    /**
     Creates a thermal reading.

     - Parameters:
       - cpuTemperatureC: CPU temperature in degrees Celsius, or nil when unavailable.
       - fans: The fans the SMC reports. Empty by default.
     */
    public init(cpuTemperatureC: Double? = nil, fans: [FanSpeed] = []) {
        self.cpuTemperatureC = cpuTemperatureC
        self.fans = fans
    }
}
