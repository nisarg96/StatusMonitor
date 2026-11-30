import Foundation
import Testing
@testable import StatusMonitorCore

@Suite("SeriesStatistics")
struct SeriesStatisticsTests {
    @Test("an empty series has no summary")
    func emptyIsNil() {
        #expect(SeriesStatistics.of([]) == nil)
    }

    @Test("minimum, maximum, average and latest of a short series")
    func shortSeries() {
        let stats = SeriesStatistics.of([1, 2, 3])
        #expect(stats == SeriesStatistics(minimum: 1, maximum: 3, average: 2, latest: 3))
    }

    @Test("a single value fills all four figures")
    func singleValue() {
        let stats = SeriesStatistics.of([7])
        #expect(stats == SeriesStatistics(minimum: 7, maximum: 7, average: 7, latest: 7))
    }
}

@Suite("DailyTraffic")
struct DailyTrafficTests {
    private static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .current
        return calendar
    }

    @Test("traffic accumulates within a day")
    func accumulatesWithinDay() {
        let first = DailyTraffic.accumulate(
            into: nil, day: "2026-11-26", downBytesPerSecond: 100, upBytesPerSecond: 10, seconds: 2
        )
        let second = DailyTraffic.accumulate(
            into: first, day: "2026-11-26", downBytesPerSecond: 50, upBytesPerSecond: 5, seconds: 2
        )
        #expect(second == DailyTraffic(day: "2026-11-26", downBytes: 300, upBytes: 30))
    }

    @Test("a new day starts a fresh total")
    func newDayReplacesTotal() {
        let yesterday = DailyTraffic(day: "2026-11-25", downBytes: 900, upBytes: 90)
        let today = DailyTraffic.accumulate(
            into: yesterday, day: "2026-11-26", downBytesPerSecond: 10, upBytesPerSecond: 1, seconds: 3
        )
        #expect(today == DailyTraffic(day: "2026-11-26", downBytes: 30, upBytes: 3))
    }

    @Test("negative rates count as zero")
    func negativeRatesClamp() {
        let total = DailyTraffic.accumulate(
            into: nil, day: "2026-11-26", downBytesPerSecond: -5, upBytesPerSecond: -1, seconds: 4
        )
        #expect(total == DailyTraffic(day: "2026-11-26"))
    }

    @Test("a zero or negative interval returns the current total unchanged")
    func nonPositiveSecondsKeepsCurrent() {
        let current = DailyTraffic(day: "2026-11-26", downBytes: 5, upBytes: 6)
        #expect(DailyTraffic.accumulate(
            into: current, day: "2026-11-26", downBytesPerSecond: 100, upBytesPerSecond: 100, seconds: 0
        ) == current)
        #expect(DailyTraffic.accumulate(
            into: current, day: "2026-11-26", downBytesPerSecond: 100, upBytesPerSecond: 100, seconds: -1
        ) == current)
    }

    @Test("a zero interval on a new day returns a fresh total for that day, not the old one")
    func nonPositiveSecondsOnNewDay() {
        let yesterday = DailyTraffic(day: "2026-11-25", downBytes: 900, upBytes: 90)
        let today = DailyTraffic.accumulate(
            into: yesterday, day: "2026-11-26", downBytesPerSecond: 100, upBytesPerSecond: 100, seconds: 0
        )
        #expect(today == DailyTraffic(day: "2026-11-26"))
    }

    @Test("the day key is zero-padded")
    func dayKeyPads() {
        let date = Self.calendar.date(from: DateComponents(year: 2026, month: 3, day: 7)) ?? Date()
        #expect(DailyTraffic.dayKey(for: date, calendar: Self.calendar) == "2026-03-07")
    }
}
