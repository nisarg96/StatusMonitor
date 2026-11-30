import Foundation

/// Which collectors the current Mac can provide. Filled in by the capability probe at launch.
public struct MetricCapabilities: Equatable, Sendable {
    /// The collectors the Mac can provide.
    public var available: Set<CollectorKind>

    /**
     Creates the capabilities.

     - Parameter available: The collectors the Mac can provide. Empty by default.
     */
    public init(available: Set<CollectorKind> = []) {
        self.available = available
    }

    /**
     Reports whether the Mac can provide a collector.

     - Parameter kind: The collector to check.
     - Returns: True when the collector is in `available`.
     */
    public func supports(_ kind: CollectorKind) -> Bool {
        available.contains(kind)
    }
}
