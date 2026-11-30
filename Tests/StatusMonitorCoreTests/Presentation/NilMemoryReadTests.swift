import Foundation
import Testing
@testable import StatusMonitorCore

@MainActor
@Suite("A failed RAM read")
struct NilMemoryReadTests {
    private static let physical: UInt64 = 100

    @MainActor
    private struct Rig {
        let fakes = FakeSources()
        let purge = FakePurge()
        let mono = FakeClock()
        let monitor: MonitorViewModel

        init() {
            let clock = CoordinatorClock(epoch: 1_000_000)
            let clean = MemoryCleanUseCase(
                purge: purge,
                pressure: FakePressureRunner(),
                memory: ScriptedMemory([]),
                log: RecordingLog(),
                now: { Date(timeIntervalSince1970: clock.epoch) },
                recordClean: { clock.storedLastClean = $0 }
            )
            let coordinator = AutoCleanCoordinator(
                purge: purge,
                clean: clean,
                lastCleanAt: { clock.storedLastClean },
                recordClean: { clock.storedLastClean = $0 },
                monotonic: mono,
                now: { Date(timeIntervalSince1970: clock.epoch) },
                runner: { work, done in
                    work()
                    done()
                }
            )
            coordinator.primeAvailability()
            let settings = SettingsViewModel(repository: InMemorySettingsRepository(
                MetricSettings(autoCleanEnabled: true, autoCleanThresholdPercent: 90)))
            monitor = MonitorViewModel(
                useCase: SampleSystemMetricsUseCase(sources: fakes.sources),
                settings: settings,
                scheduler: FakeRefreshScheduler(),
                autoClean: coordinator,
                physicalMemoryBytes: NilMemoryReadTests.physical
            )
        }
    }

    @Test("the use case reports nil memory, not 0")
    func useCaseKeepsNil() {
        let fakes = FakeSources()
        fakes.memory.usedBytes = nil
        let snapshot = SampleSystemMetricsUseCase(sources: fakes.sources).execute()
        #expect(snapshot.memoryUsedBytes == nil)
    }

    @Test("the RAM readout shows the empty value")
    func readoutShowsEmptyValue() {
        let rows = ReadoutBuilder.rows(
            for: SystemSnapshot(memoryUsedBytes: nil), settings: MetricSettings(), physicalMemoryBytes: 100)
        let ram = rows.first { $0.id == "ram" }
        #expect(ram?.value == ReadoutBuilder.emptyValue)
        #expect(ram?.accent == nil)
    }

    @Test("the RAM title segment shows the empty value")
    func titleSegmentShowsEmptyValue() {
        let segment = MenuBarItemFormatter.segment(for: .ram, snapshot: SystemSnapshot(memoryUsedBytes: nil))
        #expect(segment?.value == ReadoutBuilder.emptyValue)
    }

    @Test("the RAM history does not record 0")
    func historySkipsNil() {
        let rig = Rig()
        rig.fakes.memory.usedBytes = nil
        rig.monitor.refresh()
        #expect(rig.monitor.histories[.ram] == nil)
        #expect(rig.monitor.timedHistories[.ram] == nil)
        rig.fakes.memory.usedBytes = 50
        rig.monitor.refresh()
        #expect(rig.monitor.histories[.ram]?.values == [50])
    }

    @Test("the Auto Clean tick is skipped, so the sustain timer is not reset")
    func autoCleanSkipsNil() {
        let rig = Rig()
        rig.fakes.memory.usedBytes = 95
        rig.monitor.refresh()
        rig.mono.advance(seconds: 30)
        rig.fakes.memory.usedBytes = nil
        rig.monitor.refresh()
        rig.fakes.memory.usedBytes = 95
        rig.monitor.refresh()
        #expect(rig.purge.purgeCalls == 1)
    }
}
