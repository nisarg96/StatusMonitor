import Testing
@testable import StatusMonitorCore

@Suite("RAMDisplayMode")
struct RAMDisplayModeTests {
    private let gib: UInt64 = 1024 * 1024 * 1024

    @Test("percent used shows used as a share of physical RAM")
    func percentUsed() {
        #expect(RAMReadoutText.text(usedBytes: 8 * gib, physicalBytes: 16 * gib, unit: .percent, basis: .used)
            == "50% used")
    }

    @Test("percent free shows physical RAM minus used as a share")
    func percentFree() {
        #expect(RAMReadoutText.text(usedBytes: 4 * gib, physicalBytes: 16 * gib, unit: .percent, basis: .free)
            == "75% free")
    }

    @Test("gigabytes free shows free of total")
    func gigabytesFree() {
        #expect(RAMReadoutText.text(usedBytes: 4 * gib, physicalBytes: 16 * gib, unit: .gigabytes, basis: .free)
            == "\(Format.gib(12 * gib)) free of \(Format.gib(16 * gib))")
    }

    @Test("defaults are gigabytes and used for RAM, used for CPU")
    func defaults() {
        #expect(MetricSettings().ramUnit == .gigabytes)
        #expect(MetricSettings().ramBasis == .used)
        #expect(MetricSettings().cpuBasis == .used)
    }

    @Test("zero physical total is nil for every unit and basis")
    func zeroTotal() {
        #expect(RAMReadoutText.text(usedBytes: 1, physicalBytes: 0, unit: .percent, basis: .free) == nil)
        #expect(RAMReadoutText.text(usedBytes: 1, physicalBytes: 0, unit: .gigabytes, basis: .used) == nil)
    }

    @Test("free share is 100 minus used; used share is unchanged")
    func basisConversion() {
        #expect(UsageBasis.used.percent(fromUsed: 30) == 30)
        #expect(UsageBasis.free.percent(fromUsed: 30) == 70)
    }
}
