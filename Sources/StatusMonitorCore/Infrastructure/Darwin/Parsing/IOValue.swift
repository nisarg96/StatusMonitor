import Foundation

/// Reads an IOKit numeric value defensively. Anything that is not a non-negative finite number is nil.
enum IOValue {
    /// 2^64 as a Double. Any value at or above it does not fit in a UInt64, and converting it would trap.
    private static let uint64Limit: Double = 18_446_744_073_709_551_616

    /**
     Converts an IOKit value to a finite Double.

     Accepts `NSNumber`, `Double` and `Int`.

     - Parameters:
       - value: The raw value from an IOKit dictionary.
     - Returns: The number, or nil for any other type or a non-finite value.
     */
    static func double(_ value: Any?) -> Double? {
        let number: Double?
        switch value {
        case let nsNumber as NSNumber: number = nsNumber.doubleValue
        case let doubleValue as Double: number = doubleValue
        case let intValue as Int: number = Double(intValue)
        default: number = nil
        }
        guard let number, number.isFinite else { return nil }
        return number
    }

    /**
     Converts an IOKit value to a UInt64.

     - Parameters:
       - value: The raw value from an IOKit dictionary.
     - Returns: The value, or nil when it is negative, non-finite, or 2^64 or larger.
     */
    static func unsigned(_ value: Any?) -> UInt64? {
        guard let number = double(value), number >= 0, number < uint64Limit else { return nil }
        return UInt64(number)
    }
}
