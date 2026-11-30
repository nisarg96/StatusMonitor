import Foundation

/**
 One AF_LINK record, reduced to what the domain needs.

 `rxBytes` and `txBytes` come from `if_data.ifi_ibytes` and `if_data.ifi_obytes`. They are 32-bit and wrap on overflow.
 */
public struct InterfaceCounters: Equatable, Sendable {
    /// The interface name, such as `en0`.
    public let name: String
    /// True when the interface is up.
    public let isUp: Bool
    /// True when the interface is running.
    public let isRunning: Bool
    /// True for the loopback interface.
    public let isLoopback: Bool
    /// Cumulative bytes received, as a 32-bit counter.
    public let rxBytes: UInt32
    /// Cumulative bytes sent, as a 32-bit counter.
    public let txBytes: UInt32

    /**
     Creates an interface record.

     - Parameters:
       - name: The interface name, such as `en0`.
       - isUp: True when the interface is up.
       - isRunning: True when the interface is running.
       - isLoopback: True for the loopback interface.
       - rxBytes: Cumulative bytes received, as a 32-bit counter.
       - txBytes: Cumulative bytes sent, as a 32-bit counter.
     */
    public init(name: String, isUp: Bool, isRunning: Bool, isLoopback: Bool, rxBytes: UInt32, txBytes: UInt32) {
        self.name = name
        self.isUp = isUp
        self.isRunning = isRunning
        self.isLoopback = isLoopback
        self.rxBytes = rxBytes
        self.txBytes = txBytes
    }
}
