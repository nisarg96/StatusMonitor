import Foundation

/// One status bar item per metric. Each item is shown or hidden on its own; hiding keeps its position.
public enum MetricItemID: String, CaseIterable, Codable, Sendable {
    /// The CPU item.
    case cpu
    /// The RAM item. It is never shown on its own. See `MetricSettings.isMenuBarItemVisible`.
    case ram
    /// The GPU item.
    case gpu
    /// The memory pressure item.
    case memoryPressure
    /// The network item.
    case network
    /// The disk item.
    case disk
    /// The battery item.
    case battery
    /// The thermal item.
    case thermal

    /// The bar is crowded, so these start hidden. Everything else starts visible.
    public static let defaultHidden: Set<MetricItemID> = [.memoryPressure, .disk, .battery, .thermal]

    /// The optional collector behind this item, or nil when the item has no collector of its own.
    public var collectorKind: CollectorKind? {
        switch self {
        case .cpu, .ram, .network: return nil
        case .gpu: return .gpu
        case .memoryPressure: return .memoryPressure
        case .disk: return .disk
        case .battery: return .battery
        case .thermal: return .thermal
        }
    }

    /// True for CPU and network, which keep their own switches (`showCPU`, `showNetwork`) instead of the hidden list.
    public var hasOwnSwitch: Bool {
        self == .cpu || self == .network
    }
}
