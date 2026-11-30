import Foundation

/// Turns readings into bar fractions in 0...1, so the views never do the division themselves.
public enum BarFraction {
    /**
     Converts a percent to a bar fraction.

     - Parameters:
       - value: A percent, nominally 0 to 100.
     - Returns: `value / 100`, clamped to 0...1. A non-finite value gives 0.
     */
    public static func percent(_ value: Double) -> Double {
        guard value.isFinite else { return 0 }
        return min(max(value / 100, 0), 1)
    }

    /**
     Converts a used and a total byte count to a bar fraction.

     - Parameters:
       - used: The used bytes.
       - total: The total bytes.
     - Returns: `used / total`, clamped to 0...1. A zero total gives 0.
     */
    public static func ratio(used: UInt64, total: UInt64) -> Double {
        guard total > 0 else { return 0 }
        return min(Double(used) / Double(total), 1)
    }
}
