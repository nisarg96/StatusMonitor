import Foundation

/**
 Fixed-length history of recent values, oldest first.

 Used for sparklines and bars. Holds at most `capacity` values.
 */
public struct SampleHistory: Equatable, Sendable {
    /// The maximum number of values kept.
    public static let capacity = 60

    /// The stored values, oldest first.
    public private(set) var values: [Double] = []

    /// Creates an empty history.
    public init() {}

    /**
     Appends a value, dropping the oldest value once `capacity` is reached.

     - Parameters:
       - value: The value to record.
     */
    public mutating func append(_ value: Double) {
        values.append(value)
        if values.count > Self.capacity {
            values.removeFirst(values.count - Self.capacity)
        }
    }
}
