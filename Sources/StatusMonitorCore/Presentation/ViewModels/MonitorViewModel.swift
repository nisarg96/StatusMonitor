import Combine
import Foundation

/**
 Presentation state for live metrics. Owns the refresh cadence, the capability result, and the status bar title.

 Refresh policy:
 - 2 s while the popover is open (live readout).
 - 5 s while it is closed (status bar only), to reduce wakeups and battery use.
 All collectors share this single timer. None of them gets its own.
 */
@MainActor
public final class MonitorViewModel: ObservableObject {
    /// The refresh interval, in seconds, while the popover is open.
    public nonisolated static let openInterval: TimeInterval = 2
    /// The refresh interval, in seconds, while the popover is closed.
    public nonisolated static let closedInterval: TimeInterval = 5

    /// Unsampled until the first refresh, so nothing is drawn as a real value before there is one.
    @Published public private(set) var snapshot = SystemSnapshot(isSampled: false)
    /// Status bar items that should be visible now, in Settings list order.
    @Published public private(set) var visibleItems: [MetricItemID] = []
    /// What each visible status bar item should draw. The AppKit adapter draws these.
    @Published public private(set) var itemGlyphs: [MetricItemID: MenuBarGlyph] = [:]
    /**
     Every item the user has switched on and the Mac supports, idle or not, in list order.

     The status bar creates all of these up front, so each keeps a fixed slot even while idle.
     */
    @Published public private(set) var candidateItems: [MetricItemID] = []
    /// Recent samples per series. Published so the cards and their charts redraw as values arrive.
    @Published public private(set) var histories: [HistorySeries: SampleHistory] = [:]
    /**
     The same series as `histories`, with each value's wall-clock time.

     The popover charts use these, so hover tooltips show the real time of a sample, including across a sleep gap.
     */
    @Published public private(set) var timedHistories: [HistorySeries: TimedSampleHistory] = [:]
    /// Network totals for the current day, shown on the network card.
    @Published public private(set) var dailyTraffic: DailyTraffic?
    /// The shortest gap, in seconds, between two writes of the traffic totals to the store.
    public nonisolated static let trafficSaveInterval: TimeInterval = 30

    /// Physical RAM, in bytes. The popover readout uses it to colour used RAM.
    public let physicalMemoryBytes: UInt64
    private let trafficStore: DailyTrafficStore?
    private let now: () -> Date
    private var lastTrafficSave: Date?
    private var trafficUnsaved = false
    private var popoverOpen = false
    /// Empty until the launch probe finishes, so no optional section appears before its availability is known.
    @Published public private(set) var capabilities = MetricCapabilities()

    private let useCase: SampleSystemMetricsUseCase
    private let scheduler: RefreshScheduling
    private let autoClean: AutoCleanCoordinator?
    private var currentSettings: MetricSettings
    private var enabledCollectors: Set<CollectorKind> = []
    private var cancellables = Set<AnyCancellable>()

    /**
     Creates the view model and subscribes to settings changes.

     Settings are applied immediately. `$settings` emits its current value on subscribe, so the filter and title are
     set up right away.

     - Parameters:
       - useCase: Samples the system metrics on each refresh.
       - settings: The settings view model. Changes to it are applied as they happen.
       - scheduler: Drives the refresh timer.
       - autoClean: Runs the Auto Clean check on each refresh. Nil disables it.
       - physicalMemoryBytes: Physical RAM, in bytes. Used to compute the RAM percentage.
       - trafficStore: Persists today's network totals. Nil keeps them in memory only.
       - now: Returns the current time. It stamps the history and picks the traffic day.
     */
    public init(
        useCase: SampleSystemMetricsUseCase,
        settings: SettingsViewModel,
        scheduler: RefreshScheduling,
        autoClean: AutoCleanCoordinator? = nil,
        physicalMemoryBytes: UInt64,
        trafficStore: DailyTrafficStore? = nil,
        now: @escaping () -> Date = Date.init
    ) {
        self.now = now
        self.useCase = useCase
        self.scheduler = scheduler
        self.autoClean = autoClean
        self.trafficStore = trafficStore
        self.dailyTraffic = trafficStore?.load()
        self.physicalMemoryBytes = physicalMemoryBytes
        self.currentSettings = settings.settings

        settings.$settings
            .sink { [weak self] newSettings in
                self?.currentSettings = newSettings
                self?.reconfigure()
            }
            .store(in: &cancellables)
    }

    /// Begins sampling at the closed-popover cadence and takes one reading immediately.
    public func start() {
        scheduler.schedule(every: Self.closedInterval) { [weak self] in self?.refresh() }
        refresh()
    }

    /**
     Records whether the popover is open and switches the refresh cadence to match.

     - Parameters:
       - open: True when the popover is open.
     */
    public func setPopoverOpen(_ open: Bool) {
        popoverOpen = open
        let interval = open ? Self.openInterval : Self.closedInterval
        scheduler.schedule(every: interval) { [weak self] in self?.refresh() }
    }

    /// Stops the refresh timer and writes any traffic totals the throttle is holding back.
    public func stop() {
        scheduler.cancel()
        flushTraffic()
    }

    /**
     Returns the popover readout rows for the latest snapshot.

     Uses the physical memory this view model was given, so the RAM colour matches the Auto Clean percentage.

     - Parameters:
       - settings: The user's settings.
     - Returns: The rows, in display order.
     */
    public func readoutRows(settings: MetricSettings) -> [ReadoutRow] {
        ReadoutBuilder.rows(for: snapshot, settings: settings, physicalMemoryBytes: physicalMemoryBytes)
    }

    /**
     Applies the capabilities found by the launch probe.

     Collectors the Mac lacks stay off for good.

     - Parameters:
       - newCapabilities: The capabilities found by the launch probe.
     */
    public func applyCapabilities(_ newCapabilities: MetricCapabilities) {
        capabilities = newCapabilities
        reconfigure()
    }

    /// Takes one sample and republishes the snapshot and title.
    public func refresh() {
        snapshot = useCase.execute()
        let tick = now()
        recordHistory(at: tick)
        recordTraffic(at: tick)
        publishTitle()
        checkAutoClean()
    }

    /**
     Compares used RAM with the Auto Clean threshold on each refresh.

     Used RAM is computed as a percentage of physical RAM.
     */
    private func checkAutoClean() {
        guard let autoClean, let usedBytes = snapshot.memoryUsedBytes, let usedPercent = RAMAlertLevel.usedPercent(
            usedBytes: usedBytes, physicalBytes: physicalMemoryBytes
        ) else { return }
        autoClean.tick(usedPercent: usedPercent, settings: currentSettings)
    }

    private func publishTitle() {
        publishItems()
    }

    /// The network directions the user has switched on. Empty hides the Network item from the bar.
    private var networkDirections: [NetworkDirection] {
        NetworkDirection.shown(in: currentSettings)
    }

    /// Whether an item is on the bar, before idle hiding. The Network item needs at least one direction switched on.
    private func isOnBar(_ item: MetricItemID) -> Bool {
        currentSettings.isMenuBarItemVisible(item, capabilities: capabilities)
            && (item != .network || !networkDirections.isEmpty)
    }

    /**
     Publishes the per-item state for the status bar.

     Visibility is decided here, and a hidden item keeps its position. Visible items are listed in Settings list order,
     which is the bar order. Priority does not change an item's position.
     */
    private func publishItems() {
        let canonical = MetricItemID.allCases
        let visible = canonical
            .filter { item in
                isOnBar(item) && !MenuBarGlyphBuilder.isIdle(
                    item, snapshot: snapshot, config: currentSettings.itemConfig(for: item),
                    networkDirections: networkDirections
                )
            }
            .sorted { lhs, rhs in
                let order = currentSettings.menuBarOrder
                return (order.firstIndex(of: lhs) ?? canonical.count) < (order.firstIndex(of: rhs) ?? canonical.count)
            }
        visibleItems = visible
        candidateItems = canonical
            .filter { isOnBar($0) }
            .sorted { lhs, rhs in
                let order = currentSettings.menuBarOrder
                return (order.firstIndex(of: lhs) ?? canonical.count) < (order.firstIndex(of: rhs) ?? canonical.count)
            }
        var glyphs: [MetricItemID: MenuBarGlyph] = [:]
        for item in visible {
            if let glyph = MenuBarGlyphBuilder.glyph(
                for: item,
                snapshot: snapshot,
                config: currentSettings.itemConfig(for: item),
                history: histories,
                physicalMemoryBytes: physicalMemoryBytes,
                ramThresholdPercent: currentSettings.autoCleanThresholdPercent,
                cpuMode: currentSettings.cpuMode,
                networkDirections: networkDirections,
                ramUnit: currentSettings.ramUnit,
                ramBasis: currentSettings.ramBasis,
                cpuBasis: currentSettings.cpuBasis
            ) {
                glyphs[item] = glyph
            }
        }
        itemGlyphs = glyphs
    }

    /**
     Adds the bytes that moved since the last sample to today's total.

     The use case measures the bytes from the clock, so a sleep or wake gap is counted by its real traffic rather than
     by the nominal interval. The per-sample values are already byte totals, so they are added with a window of one
     second.

     The in-memory total changes every tick. The store is written at most once per `trafficSaveInterval`, and at
     once when the day changes.

     - Parameters:
       - time: The time of this tick.
     */
    private func recordTraffic(at time: Date) {
        let previousDay = dailyTraffic?.day
        let day = DailyTraffic.dayKey(for: time)
        let updated = DailyTraffic.accumulate(
            into: dailyTraffic, day: day,
            downBytesPerSecond: snapshot.downBytesSinceLastSample,
            upBytesPerSecond: snapshot.upBytesSinceLastSample,
            seconds: 1
        )
        dailyTraffic = updated
        trafficUnsaved = true
        let dayChanged = previousDay != nil && previousDay != updated.day
        let due = lastTrafficSave.map { time.timeIntervalSince($0) >= Self.trafficSaveInterval } ?? true
        if dayChanged || due {
            flushTraffic(at: time)
        }
    }

    private func flushTraffic(at time: Date? = nil) {
        guard trafficUnsaved, let dailyTraffic, let trafficStore else { return }
        trafficStore.save(dailyTraffic)
        trafficUnsaved = false
        lastTrafficSave = time ?? now()
    }

    /**
     Appends this tick's values to each series that has a reading.

     Missing readings are skipped, not zero-filled. Every value from one tick shares one timestamp, so paired series
     (up and down, read and write) line up.

     - Parameters:
       - tick: The time shared by every value from this tick.
     */
    private func recordHistory(at tick: Date) {
        func record(_ series: HistorySeries, _ value: Double?) {
            guard let value else { return }
            histories[series, default: SampleHistory()].append(value)
            timedHistories[series, default: TimedSampleHistory()].append(value, at: tick)
        }
        record(.cpu, snapshot.cpuPercent)
        record(.ram, snapshot.memoryUsedBytes.flatMap {
            RAMAlertLevel.usedPercent(usedBytes: $0, physicalBytes: physicalMemoryBytes)
        })
        record(.gpu, snapshot.gpu?.utilizationPercent)
        record(.networkDown, snapshot.downBps)
        record(.networkUp, snapshot.upBps)
        record(.diskRead, snapshot.disk?.readBps)
        record(.diskWrite, snapshot.disk?.writeBps)
        record(.temperature, snapshot.thermal?.cpuTemperatureC)
    }

    /**
     Pushes the current settings and capabilities into the use case.

     Any collector that just turned off is cleared from the snapshot.
     */
    private func reconfigure() {
        enabledCollectors = currentSettings.enabledCollectors(capabilities: capabilities)
        useCase.updateConfiguration(
            filter: InterfaceFilter.from(currentSettings),
            enabled: enabledCollectors
        )
        snapshot = snapshot.retaining(enabledCollectors)
        publishTitle()
    }
}
