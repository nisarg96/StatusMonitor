import Foundation

/// The speed of one fan.
public struct FanSpeed: Equatable, Sendable {
    /// Zero-based fan index, matching the SMC key F<index>Ac.
    public var index: Int
    /// Fan speed in revolutions per minute.
    public var rpm: Int

    /**
     Creates a fan speed.

     - Parameters:
       - index: Zero-based fan index.
       - rpm: Fan speed in revolutions per minute.
     */
    public init(index: Int, rpm: Int) {
        self.index = index
        self.rpm = rpm
    }
}
