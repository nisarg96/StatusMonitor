import Testing
@testable import StatusMonitorCore

@Suite("MenuBarGlyphBuilder.isIdle")
struct MenuBarIdleTests {
    private let config = MenuBarItemConfig(hideWhenIdle: true, idleBelow: 1_000)

    private func idle(
        _ item: MetricItemID, _ snapshot: SystemSnapshot,
        config override: MenuBarItemConfig? = nil,
        directions: [NetworkDirection] = NetworkDirection.allCases
    ) -> Bool {
        MenuBarGlyphBuilder.isIdle(
            item, snapshot: snapshot, config: override ?? config, networkDirections: directions)
    }

    @Test("network is idle when both directions are below the threshold")
    func networkBothBelow() {
        #expect(idle(.network, SystemSnapshot(downBps: 500, upBps: 900)))
    }

    @Test("network is not idle when one direction is above the threshold")
    func networkOneAbove() {
        #expect(!idle(.network, SystemSnapshot(downBps: 5_000, upBps: 0)))
        #expect(!idle(.network, SystemSnapshot(downBps: 0, upBps: 5_000)))
    }

    @Test("only the shown directions count toward idle")
    func networkShownDirectionsOnly() {
        let snapshot = SystemSnapshot(downBps: 5_000, upBps: 0)
        #expect(idle(.network, snapshot, directions: [.upload]))
        #expect(!idle(.network, snapshot, directions: [.download]))
    }

    @Test("network with no direction shown is never idle")
    func networkNoDirections() {
        #expect(!idle(.network, SystemSnapshot(), directions: []))
    }

    @Test("the threshold is strict: a rate equal to it is not idle")
    func strictBoundary() {
        #expect(!idle(.network, SystemSnapshot(downBps: 1_000, upBps: 0)))
        #expect(idle(.network, SystemSnapshot(downBps: 999.9, upBps: 0)))
        #expect(!idle(.disk, SystemSnapshot(disk: DiskRates(readBps: 0, writeBps: 1_000))))
        #expect(idle(.disk, SystemSnapshot(disk: DiskRates(readBps: 0, writeBps: 999))))
    }

    @Test("nothing is idle unless hide when idle is on")
    func requiresOptIn() {
        let off = MenuBarItemConfig(hideWhenIdle: false, idleBelow: 1_000)
        #expect(!idle(.network, SystemSnapshot(), config: off))
    }

    @Test("a disk without a reading is not idle, and other items never are")
    func diskAndOthers() {
        #expect(!idle(.disk, SystemSnapshot()))
        #expect(!idle(.cpu, SystemSnapshot()))
    }
}

@Suite("MenuBarGlyphInputs.isAlert")
struct MenuBarAlertBoundaryTests {
    private func inputs(alertAbove: Double?) -> MenuBarGlyphInputs {
        MenuBarGlyphInputs(
            snapshot: SystemSnapshot(), config: MenuBarItemConfig(alertAbove: alertAbove), history: [:],
            physicalMemoryBytes: 0, ramThresholdPercent: 85, cpuMode: .percent,
            networkDirections: NetworkDirection.allCases)
    }

    @Test("a value exactly at the threshold is not an alert, and one above it is")
    func strictlyAbove() {
        let subject = inputs(alertAbove: 80)
        #expect(!subject.isAlert(80))
        #expect(subject.isAlert(80.1))
        #expect(!subject.isAlert(79.9))
    }

    @Test("without a threshold nothing is an alert")
    func noThreshold() {
        #expect(!inputs(alertAbove: nil).isAlert(1_000_000))
    }
}

@Suite("MenuBarItemFormatter segments")
struct MenuBarItemSegmentTests {
    private func segment(_ item: MetricItemID, _ snapshot: SystemSnapshot) -> TitleSegment? {
        MenuBarItemFormatter.segment(for: item, snapshot: snapshot)
    }

    @Test("disk shows read then write, and nothing without a reading")
    func disk() {
        let snapshot = SystemSnapshot(disk: DiskRates(readBps: 2_048, writeBps: 1_024))
        #expect(segment(.disk, snapshot) == TitleSegment(
            symbol: MetricSymbol.disk, plainLabel: "Disk", value: "↓ 2.0 KB/s ↑ 1.0 KB/s"))
        #expect(segment(.disk, SystemSnapshot()) == nil)
    }

    @Test("thermal shows whole degrees, and nothing without a temperature")
    func thermal() {
        let snapshot = SystemSnapshot(thermal: ThermalReading(cpuTemperatureC: 61.4))
        #expect(segment(.thermal, snapshot) == TitleSegment(
            symbol: MetricSymbol.thermal, plainLabel: "", value: "61 °C"))
        #expect(segment(.thermal, SystemSnapshot(thermal: ThermalReading())) == nil)
        #expect(segment(.thermal, SystemSnapshot()) == nil)
    }

    @Test("battery uses the charge icon and the charging label")
    func battery() {
        func reading(charging: Bool, percent: Int?) -> SystemSnapshot {
            SystemSnapshot(battery: BatteryReading(
                currentPercent: percent, healthPercent: nil, cycleCount: nil,
                isCharging: charging, isOnACPower: charging, minutesRemaining: nil))
        }
        #expect(segment(.battery, reading(charging: true, percent: 84)) == TitleSegment(
            symbol: "battery.100.bolt", plainLabel: "⚡", value: "84%"))
        #expect(segment(.battery, reading(charging: false, percent: 84)) == TitleSegment(
            symbol: "battery.75", plainLabel: "🔋", value: "84%"))
        #expect(segment(.battery, reading(charging: false, percent: nil)) == nil)
        #expect(segment(.battery, SystemSnapshot()) == nil)
    }

    @Test("memory pressure shows its level, and nothing without one")
    func memoryPressure() {
        #expect(segment(.memoryPressure, SystemSnapshot(memoryPressure: .warning)) == TitleSegment(
            symbol: MetricSymbol.memoryPressure, plainLabel: "Mem", value: "Warning"))
        #expect(segment(.memoryPressure, SystemSnapshot()) == nil)
    }

    @Test("gpu shows its percent, and nothing without a reading")
    func gpu() {
        #expect(segment(.gpu, SystemSnapshot(gpu: GPUReading(utilizationPercent: 40)))?.value == "40%")
        #expect(segment(.gpu, SystemSnapshot()) == nil)
    }
}
