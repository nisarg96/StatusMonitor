import Foundation
import Testing
@testable import StatusMonitorCore

/// Keeps what the traffic throttle writes, so the tests can count and inspect the saves.
private final class RecordingTrafficStore: DailyTrafficStore {
    var initial: DailyTraffic?
    private(set) var saved: [DailyTraffic] = []

    func load() -> DailyTraffic? { initial }
    func save(_ traffic: DailyTraffic) { saved.append(traffic) }
}

/// A wall clock the tests move by hand.
private final class ManualWallClock {
    var date: Date
    init(_ date: Date) { self.date = date }
}

@MainActor
@Suite("MonitorViewModel clock and traffic saves")
struct MonitorViewModelClockTests {
    @MainActor
    private struct Rig {
        let fakes = FakeSources()
        let store = RecordingTrafficStore()
        let wall: ManualWallClock
        let monitor: MonitorViewModel

        init(start: Date, physicalMemoryBytes: UInt64 = 8 * 1_024 * 1_024 * 1_024, initial: DailyTraffic? = nil) {
            wall = ManualWallClock(start)
            store.initial = initial
            let wallClock = wall
            monitor = MonitorViewModel(
                useCase: SampleSystemMetricsUseCase(sources: fakes.sources),
                settings: SettingsViewModel(repository: InMemorySettingsRepository()),
                scheduler: FakeRefreshScheduler(),
                physicalMemoryBytes: physicalMemoryBytes,
                trafficStore: store,
                now: { wallClock.date }
            )
            fakes.interfaces.interfaces = [.active("en0", rx: 0, tx: 0)]
        }

        /// Moves both clocks forward, sets the cumulative receive counter, and takes one sample.
        func tick(after seconds: Double, rxBytes: UInt32) {
            wall.date = wall.date.addingTimeInterval(seconds)
            fakes.clock.advance(seconds: seconds)
            fakes.interfaces.interfaces = [.active("en0", rx: rxBytes, tx: 0)]
            monitor.refresh()
        }
    }

    private let start = Date(timeIntervalSince1970: 1_700_000_000)

    @Test("the store is written at most once per interval, while the in-memory total updates every tick")
    func savesAreThrottled() {
        let rig = Rig(start: start)
        rig.monitor.refresh()
        #expect(rig.store.saved.count == 1)

        rig.tick(after: 2, rxBytes: 100)
        #expect(rig.monitor.dailyTraffic?.downBytes == 100)
        rig.tick(after: 2, rxBytes: 300)
        #expect(rig.monitor.dailyTraffic?.downBytes == 300)
        #expect(rig.store.saved.count == 1)

        rig.tick(after: MonitorViewModel.trafficSaveInterval, rxBytes: 400)
        #expect(rig.store.saved.count == 2)
        #expect(rig.store.saved.last?.downBytes == 400)
    }

    @Test("stop writes the totals the throttle was holding back")
    func stopFlushes() {
        let rig = Rig(start: start)
        rig.monitor.refresh()
        rig.tick(after: 2, rxBytes: 500)
        #expect(rig.store.saved.count == 1)

        rig.monitor.stop()
        #expect(rig.store.saved.count == 2)
        #expect(rig.store.saved.last?.downBytes == 500)

        rig.monitor.stop()
        #expect(rig.store.saved.count == 2)
    }

    @Test("a day rollover resets the total and is saved at once, inside the throttle window")
    func dayRollover() throws {
        let calendar = Calendar.current
        let midnight = try #require(calendar.date(
            byAdding: .day, value: 1, to: calendar.startOfDay(for: start)))
        let beforeMidnight = midnight.addingTimeInterval(-1)
        let yesterday = DailyTraffic.dayKey(for: beforeMidnight)
        let rig = Rig(start: beforeMidnight, initial: DailyTraffic(day: yesterday, downBytes: 900, upBytes: 0))

        rig.monitor.refresh()
        #expect(rig.monitor.dailyTraffic?.day == yesterday)
        #expect(rig.store.saved.count == 1)

        rig.tick(after: 2, rxBytes: 700)
        let today = DailyTraffic.dayKey(for: midnight.addingTimeInterval(1))
        #expect(today != yesterday)
        #expect(rig.monitor.dailyTraffic?.day == today)
        #expect(rig.monitor.dailyTraffic?.downBytes == 700)
        #expect(rig.store.saved.count == 2)
        #expect(rig.store.saved.last?.day == today)
    }

    @Test("history is stamped with the injected clock")
    func historyUsesInjectedClock() {
        let rig = Rig(start: start)
        rig.monitor.refresh()
        #expect(rig.monitor.timedHistories[.cpu]?.times.last == start)
    }

    @Test("the popover RAM accent uses the injected physical memory")
    func ramAccentUsesInjectedMemory() {
        var settings = MetricSettings()
        settings.autoCleanThresholdPercent = 75
        let rig = Rig(start: start, physicalMemoryBytes: 16)
        func accent(used: UInt64) -> ReadoutAccent? {
            rig.fakes.memory.usedBytes = used
            rig.monitor.refresh()
            return rig.monitor.readoutRows(settings: settings).first { $0.id == "ram" }?.accent
        }
        #expect(accent(used: 10) == .normal)
        #expect(accent(used: 11) == .warning)
        #expect(accent(used: 12) == .critical)
    }
}

@Suite("ReadoutBuilder RAM accent")
struct ReadoutBuilderRAMAccentTests {
    private var settings: MetricSettings {
        var settings = MetricSettings()
        settings.autoCleanThresholdPercent = 75
        return settings
    }

    private func accent(used: UInt64, physical: UInt64) -> ReadoutAccent? {
        ReadoutBuilder.rows(
            for: SystemSnapshot(memoryUsedBytes: used), settings: settings, physicalMemoryBytes: physical
        ).first { $0.id == "ram" }?.accent
    }

    @Test("normal below the warning band, warning from 10 points under the threshold, critical at the threshold")
    func boundaries() {
        #expect(accent(used: 10, physical: 16) == .normal)
        #expect(accent(used: 11, physical: 16) == .warning)
        #expect(accent(used: 11, physical: 16) != .critical)
        #expect(accent(used: 12, physical: 16) == .critical)
        #expect(accent(used: 16, physical: 16) == .critical)
    }

    @Test("unknown physical memory gives no accent")
    func unknownMemory() {
        #expect(accent(used: 12, physical: 0) == nil)
    }

    @Test("a charging battery with minutes set labels its time as time to full")
    func timeToFull() {
        let charging = BatteryReading(
            currentPercent: 50, healthPercent: nil, cycleCount: nil,
            isCharging: true, isOnACPower: true, minutesRemaining: 75)
        let rows = ReadoutBuilder.rows(for: SystemSnapshot(battery: charging), settings: MetricSettings())
        let time = rows.first { $0.id == "time" }
        #expect(time?.label == "Time to full")
        #expect(time?.value == "1h 15m")

        var onBattery = charging
        onBattery.isCharging = false
        let other = ReadoutBuilder.rows(for: SystemSnapshot(battery: onBattery), settings: MetricSettings())
        #expect(other.first { $0.id == "time" }?.label == "Time left")
    }
}
