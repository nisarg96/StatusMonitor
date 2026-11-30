import Testing
@testable import StatusMonitorCore

@Suite("BarFraction")
struct BarFractionTests {
    @Test("percent divides by 100 and clamps to 0...1")
    func percent() {
        #expect(BarFraction.percent(50) == 0.5)
        #expect(BarFraction.percent(-5) == 0)
        #expect(BarFraction.percent(250) == 1)
        #expect(BarFraction.percent(.nan) == 0)
    }

    @Test("ratio is used over total, clamped, and 0 for a zero total")
    func ratio() {
        #expect(BarFraction.ratio(used: 4, total: 16) == 0.25)
        #expect(BarFraction.ratio(used: 20, total: 16) == 1)
        #expect(BarFraction.ratio(used: 4, total: 0) == 0)
    }
}
