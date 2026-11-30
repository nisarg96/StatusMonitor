import Foundation
import Testing
@testable import StatusMonitorCore

@Suite("Format boundaries")
struct FormatBoundaryTests {
    @Test("a rate that rounds up to 1024 B/s moves to the next unit")
    func rateRoundsIntoNextUnit() {
        #expect(Format.rate(1023.7) == "1.0 KB/s")
        #expect(Format.rate(1023.4) == "1023 B/s")
    }

    @Test("a KB/s rate that rounds up to 1024.0 moves to MB/s")
    func rateRoundsFromKilobytes() {
        #expect(Format.rate(1023.96 * 1024) == "1.0 MB/s")
    }

    @Test("rates at exact unit steps")
    func rateSteps() {
        #expect(Format.rate(0) == "0 B/s")
        #expect(Format.rate(1024) == "1.0 KB/s")
        #expect(Format.rate(1_073_741_824) == "1.0 GB/s")
        #expect(Format.rate(-5) == "0 B/s")
    }

    @Test("byte totals round into the next unit the same way")
    func byteCountRounds() {
        #expect(ByteCountFormat.text(1023.7) == "1.0 KB")
        #expect(ByteCountFormat.text(1023.4) == "1023 B")
    }

    @Test("durations at zero and at an exact hour")
    func durations() {
        #expect(Format.duration(minutes: 0) == "0m")
        #expect(Format.duration(minutes: 60) == "1h 0m")
        #expect(Format.duration(minutes: 134) == "2h 14m")
    }

    @Test("the battery icon changes at the documented boundaries", arguments: [
        (12, "battery.0"), (13, "battery.25"), (37, "battery.25"), (38, "battery.50"),
        (62, "battery.50"), (63, "battery.75"), (87, "battery.75"), (88, "battery.100")
    ])
    func batteryBoundaries(percent: Int, symbol: String) {
        #expect(MetricSymbol.battery(percent: percent, charging: false) == symbol)
    }

    @Test("a charging battery always uses the bolt icon")
    func batteryCharging() {
        #expect(MetricSymbol.battery(percent: 5, charging: true) == "battery.100.bolt")
    }

    @Test("a temperature that is not a finite number shows a dash instead of trapping")
    func celsiusNotFinite() {
        #expect(Format.celsius(.nan) == "--")
        #expect(Format.celsius(.infinity) == "--")
        #expect(Format.celsius(1e300) == "--")
        #expect(Format.celsius(54.4) == "54 °C")
        #expect(MenuBarGlyphItems.degrees(.nan) == "--")
        #expect(MenuBarGlyphItems.degrees(54.6) == "55°")
    }

    @Test("a battery health that is not finite shows a dash in the readout")
    func healthNotFinite() {
        var battery = BatteryReading(
            currentPercent: 80, healthPercent: .nan, cycleCount: nil,
            isCharging: false, isOnACPower: false, minutesRemaining: nil)
        var rows = ReadoutBuilder.rows(for: SystemSnapshot(battery: battery), settings: MetricSettings())
        #expect(rows.first { $0.id == "health" }?.value == ReadoutBuilder.emptyValue)
        battery.healthPercent = 91.4
        rows = ReadoutBuilder.rows(for: SystemSnapshot(battery: battery), settings: MetricSettings())
        #expect(rows.first { $0.id == "health" }?.value == "91%")
    }

    @Test("the chart hover time is zero padded")
    func hoverTimePadding() {
        let utc = TimeZone(secondsFromGMT: 0) ?? .current
        #expect(ChartHover.timeText(Date(timeIntervalSince1970: 3_725), timeZone: utc) == "01:02:05")
    }
}

@Suite("RecentCleanRows rounding")
struct RecentCleanRowsRoundingTests {
    private func outcome(freedMiB: Double) -> CleanOutcome {
        let step = CleanStep(
            name: "purge", exitCode: 0, availableBeforeBytes: 0,
            availableAfterBytes: UInt64(freedMiB * 1_048_576))
        return CleanOutcome(preset: .standard, trigger: "manual", skippedReason: nil, steps: [step])
    }

    @Test("1023.6 MiB shows as 1.0 GB, not 1024 MB")
    func roundsUpToGigabyte() {
        #expect(RecentCleanRows.freedLabel(outcome(freedMiB: 1023.6)) == "1.0 GB")
    }

    @Test("1023.4 MiB still shows in MB")
    func staysInMegabytes() {
        #expect(RecentCleanRows.freedLabel(outcome(freedMiB: 1023.4)) == "1023 MB")
    }

    @Test("a skipped clean has no freed amount")
    func skippedHasNoBytes() {
        let skipped = CleanOutcome(preset: .standard, trigger: "auto", skippedReason: "busy", steps: [])
        #expect(RecentCleanRows.freedBytes(skipped) == nil)
        #expect(RecentCleanRows.freedLabel(skipped) == "—")
    }
}
