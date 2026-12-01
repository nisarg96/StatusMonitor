import Foundation

/// User configuration. Pure value type; persistence is an infrastructure concern.
public struct MetricSettings: Equatable, Sendable {
    /// Whether the CPU item is shown in the menu bar.
    public var showCPU: Bool
    /// How the CPU item shows its value.
    public var cpuMode: CPUDisplayMode
    /// The unit of the popover's RAM row: GB, or a percentage of physical RAM.
    public var ramUnit: RAMDisplayUnit
    /// Whether the RAM value (card and menu bar) shows used or free memory.
    public var ramBasis: UsageBasis
    /// Whether the CPU value (card and menu bar) shows used or free CPU.
    public var cpuBasis: UsageBasis
    /// Whether the network item is shown in the menu bar.
    public var showNetwork: Bool
    /// Whether the download rate is shown on the network item and card. On by default.
    public var showDownload: Bool
    /// Whether the upload rate is shown on the network item and card. On by default.
    public var showUpload: Bool
    /// Off by default. When on, loopback (lo0) traffic is counted.
    public var includeLoopback: Bool
    /// Interface names to count. Empty = all active interfaces.
    public var allowedInterfaces: Set<String>
    /// Explicit user choices for optional collectors. A missing entry means "on, if the Mac supports it".
    public var collectorOverrides: [CollectorKind: Bool]
    /// Battery readings the user has hidden. Empty by default, so every battery detail is shown.
    public var hiddenBatteryDetails: Set<BatteryDetail>
    /// Items hidden from the menu bar. They stay available in the popover.
    public var hiddenMenuBarItems: Set<MetricItemID>
    /// User-chosen priority per status bar item. A missing entry uses `MenuBarPriorities.defaultPriority`.
    public var menuBarPriorities: [MetricItemID: MenuBarPriority]
    /// Off by default. When on, The Clean runs automatically once used RAM reaches the threshold.
    public var autoCleanEnabled: Bool
    /// Used-RAM percentage that triggers Auto Clean. Always a slider stop from 70 to 100.
    public var autoCleanThresholdPercent: Int {
        didSet {
            let snapped = AutoCleanThreshold.snapped(autoCleanThresholdPercent)
            if snapped != autoCleanThresholdPercent { autoCleanThresholdPercent = snapped }
        }
    }
    /// Per-item appearance and behaviour. A missing entry uses `MenuBarItemConfig.defaults`.
    public var menuBarItemConfigs: [MetricItemID: MenuBarItemConfig]
    /// The order of items in the Settings list, which is also the tie-break inside each priority level.
    public var menuBarOrder: [MetricItemID]
    /// Light, dark or follow the system. Applies to the popover and Settings window.
    public var appearance: AppearanceMode

    /**
     Creates settings. Every parameter has a default.

     The Auto Clean threshold is snapped to a slider stop when it is stored.

     - Parameters:
       - showCPU: Whether the CPU item is shown. Defaults to true.
       - cpuMode: How the CPU item shows its value. Defaults to `.percent`.
       - ramUnit: The unit of the popover's RAM row. Defaults to `.gigabytes`.
       - cpuBasis: Whether the CPU value shows used or free CPU. Defaults to `.used`.
       - ramBasis: Whether the RAM value shows used or free memory. Defaults to `.used`.
       - showNetwork: Whether the network item is shown. Defaults to true.
       - showDownload: Whether the download rate is shown. Defaults to true.
       - showUpload: Whether the upload rate is shown. Defaults to true.
       - includeLoopback: Whether loopback (lo0) traffic is counted. Defaults to false.
       - allowedInterfaces: Interface names to count. Empty counts all active interfaces.
       - collectorOverrides: Explicit on or off choices for optional collectors. Empty by default.
       - hiddenBatteryDetails: Battery readings to hide. Empty by default.
       - hiddenMenuBarItems: Items hidden from the menu bar. Defaults to `MetricItemID.defaultHidden`.
       - menuBarPriorities: The priority for each status bar item. Empty means the defaults.
       - autoCleanEnabled: Whether Auto Clean is on. Defaults to false.
       - autoCleanThresholdPercent: The used-RAM percentage that triggers Auto Clean. Defaults to 85.
       - menuBarItemConfigs: The appearance and behaviour of each item. Empty means the defaults.
       - menuBarOrder: The order of items in the Settings list. Defaults to every item in declaration order.
       - appearance: Light, dark or system. Defaults to `.system`.
     */
    public init(
        showCPU: Bool = true,
        cpuMode: CPUDisplayMode = .percent,
        ramUnit: RAMDisplayUnit = .gigabytes,
        cpuBasis: UsageBasis = .used,
        ramBasis: UsageBasis = .used,
        showNetwork: Bool = true,
        showDownload: Bool = true,
        showUpload: Bool = true,
        includeLoopback: Bool = false,
        allowedInterfaces: Set<String> = [],
        collectorOverrides: [CollectorKind: Bool] = [:],
        hiddenBatteryDetails: Set<BatteryDetail> = [],
        hiddenMenuBarItems: Set<MetricItemID> = MetricItemID.defaultHidden,
        menuBarPriorities: [MetricItemID: MenuBarPriority] = [:],
        autoCleanEnabled: Bool = false,
        autoCleanThresholdPercent: Int = AutoCleanThreshold.defaultPercent,
        menuBarItemConfigs: [MetricItemID: MenuBarItemConfig] = [:],
        menuBarOrder: [MetricItemID] = MetricItemID.allCases,
        appearance: AppearanceMode = .system
    ) {
        self.appearance = appearance
        self.menuBarOrder = menuBarOrder
        self.menuBarItemConfigs = menuBarItemConfigs
        self.autoCleanEnabled = autoCleanEnabled
        self.autoCleanThresholdPercent = AutoCleanThreshold.snapped(autoCleanThresholdPercent)
        self.menuBarPriorities = menuBarPriorities
        self.showCPU = showCPU
        self.cpuMode = cpuMode
        self.ramUnit = ramUnit
        self.cpuBasis = cpuBasis
        self.ramBasis = ramBasis
        self.showNetwork = showNetwork
        self.showDownload = showDownload
        self.showUpload = showUpload
        self.includeLoopback = includeLoopback
        self.allowedInterfaces = allowedInterfaces
        self.collectorOverrides = collectorOverrides
        self.hiddenBatteryDetails = hiddenBatteryDetails
        self.hiddenMenuBarItems = hiddenMenuBarItems
    }

    /**
     Reports whether a battery reading is shown.

     - Parameter detail: The battery reading to check.
     - Returns: True unless the user has hidden it.
     */
    public func isBatteryDetailShown(_ detail: BatteryDetail) -> Bool {
        !hiddenBatteryDetails.contains(detail)
    }

    /**
     Reports whether an item is shown in the menu bar.

     - Parameter item: The menu bar item to check.
     - Returns: True unless the user has hidden it.
     */
    public func isMenuBarItemShown(_ item: MetricItemID) -> Bool {
        !hiddenMenuBarItems.contains(item)
    }

    /**
     Reports whether an optional collector runs.

     A collector runs only when the Mac supports it AND the user has not switched it off. Unsupported collectors are
     always off, even if the user once enabled them. That covers hardware changes, such as an external display or a
     disk going away.

     - Parameters:
       - kind: The collector to check.
       - capabilities: What the Mac supports.
     - Returns: True when the collector is supported and not switched off.
     */
    public func isCollectorEnabled(_ kind: CollectorKind, capabilities: MetricCapabilities) -> Bool {
        capabilities.supports(kind) && (collectorOverrides[kind] ?? true)
    }

    /**
     Returns the optional collectors that run.

     - Parameter capabilities: What the Mac supports.
     - Returns: The collectors that are supported and not switched off.
     */
    public func enabledCollectors(capabilities: MetricCapabilities) -> Set<CollectorKind> {
        Set(CollectorKind.allCases.filter { isCollectorEnabled($0, capabilities: capabilities) })
    }
}
