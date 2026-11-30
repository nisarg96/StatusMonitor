import Testing
@testable import StatusMonitorCore

@Suite("HistoryDomain")
struct HistoryDomainTests {
    @Test("CPU and GPU use 0...100, others auto-scale")
    func domain() {
        #expect(HistoryDomain.domain(for: .cpu) == 0...100)
        #expect(HistoryDomain.domain(for: .gpu) == 0...100)
        #expect(HistoryDomain.domain(for: .network) == nil)
        #expect(HistoryDomain.domain(for: .thermal) == nil)
    }

    @Test("format picks rate, temperature or percent")
    func format() {
        #expect(HistoryDomain.format(.network, 1024) == Format.rate(1024))
        #expect(HistoryDomain.format(.disk, 2048) == Format.rate(2048))
        #expect(HistoryDomain.format(.thermal, 50) == Format.celsius(50))
        #expect(HistoryDomain.format(.cpu, 50) == Format.percent(50))
    }

    @Test("lines map each item to its series, the second of a pair secondary")
    func lines() {
        #expect(HistoryDomain.lines(for: .cpu).map(\.series) == [.cpu])
        #expect(HistoryDomain.lines(for: .network).map(\.series) == [.networkDown, .networkUp])
        #expect(HistoryDomain.lines(for: .network).map(\.isSecondary) == [false, true])
        #expect(HistoryDomain.lines(for: .disk).map(\.series) == [.diskRead, .diskWrite])
        #expect(HistoryDomain.lines(for: .thermal).map(\.series) == [.temperature])
        #expect(HistoryDomain.lines(for: .ram).isEmpty)
        #expect(HistoryDomain.lines(for: .battery).isEmpty)
    }
}
