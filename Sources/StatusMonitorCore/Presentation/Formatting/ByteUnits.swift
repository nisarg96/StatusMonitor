import Foundation

/**
 Byte unit constants and the scaling step shared by the formatters.

 Every unit uses 1024 steps, so a GB is a GiB (1024³ bytes).
 */
enum ByteUnits {
    /// Bytes in one KiB, and the step between two units.
    static let step = 1024.0
    /// Bytes in one MiB.
    static let mib = step * step
    /// Bytes in one GiB.
    static let gib = step * step * step

    /**
     Scales a value into the largest unit that keeps its rounded display below one step.

     The check uses the value as it will be displayed: whole numbers for the first unit, one decimal after that. So
     1023.7 B scales to 1.0 KB, not "1024 B".

     - Parameters:
       - value: The value in the first unit. Negative values count as zero.
       - unitCount: How many units there are.
     - Returns: The scaled value and the index of its unit, where 0 is the first unit.
     */
    static func scaled(_ value: Double, unitCount: Int) -> (value: Double, index: Int) {
        var scaledValue = max(0, value)
        var index = 0
        while index < unitCount - 1 && displayed(scaledValue, index: index) >= step {
            scaledValue /= step
            index += 1
        }
        return (scaledValue, index)
    }

    /**
     Formats a scaled value with the precision its unit uses.

     - Parameters:
       - value: The scaled value.
       - index: The unit index. 0 shows whole numbers, anything else one decimal.
     - Returns: The number, such as "340" or "1.5".
     */
    static func number(_ value: Double, index: Int) -> String {
        String(format: index == 0 ? "%.0f" : "%.1f", value)
    }

    private static func displayed(_ value: Double, index: Int) -> Double {
        let factor = index == 0 ? 1.0 : 10.0
        return (value * factor).rounded() / factor
    }
}
