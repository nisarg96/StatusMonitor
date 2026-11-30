import Testing
@testable import StatusMonitorCore

@MainActor
@Suite("Menu bar layout")
struct MenuBarLayoutTests {
    @Test("candidates include idle items, so they keep their slot")
    func candidatesIncludeIdle() {
        let fakes = FakeSources()
        fakes.disk.counters = DiskCounters(readBytes: 0, writeBytes: 0)
        let settings = SettingsViewModel(repository: InMemorySettingsRepository(MetricSettings(
            collectorOverrides: [.disk: true], hiddenMenuBarItems: [],
            menuBarItemConfigs: [.disk: MenuBarItemConfig(style: .stacked, hideWhenIdle: true)]
        )))
        let monitor = MonitorViewModel(
            useCase: SampleSystemMetricsUseCase(sources: fakes.sources),
            settings: settings,
            scheduler: FakeRefreshScheduler(),
            physicalMemoryBytes: 8 * 1_024 * 1_024 * 1_024
        )
        monitor.applyCapabilities(MetricCapabilities(available: Set(CollectorKind.allCases)))
        monitor.refresh()
        #expect(monitor.candidateItems.contains(.disk))
    }

    @Test("a disk that stays idle between two samples is hidden but keeps its slot")
    func idleDiskHidden() {
        let fakes = FakeSources()
        fakes.disk.counters = DiskCounters(readBytes: 0, writeBytes: 0)
        let settings = SettingsViewModel(repository: InMemorySettingsRepository(MetricSettings(
            collectorOverrides: [.disk: true], hiddenMenuBarItems: [],
            menuBarItemConfigs: [.disk: MenuBarItemConfig(style: .stacked, hideWhenIdle: true)]
        )))
        let monitor = MonitorViewModel(
            useCase: SampleSystemMetricsUseCase(sources: fakes.sources),
            settings: settings,
            scheduler: FakeRefreshScheduler(),
            physicalMemoryBytes: 8 * 1_024 * 1_024 * 1_024
        )
        monitor.applyCapabilities(MetricCapabilities(available: Set(CollectorKind.allCases)))
        monitor.refresh()
        fakes.clock.advance(seconds: 2)
        monitor.refresh()
        #expect(monitor.snapshot.disk != nil)
        #expect(!monitor.visibleItems.contains(.disk))
        #expect(monitor.candidateItems.contains(.disk))
    }
}
