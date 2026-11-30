import Testing
@testable import StatusMonitorCore

@Suite("RAMReadoutText")
struct RAMReadoutTextTests {
    @Test("shows used of total in GiB")
    func text() {
        let gib: UInt64 = 1024 * 1024 * 1024
        #expect(RAMReadoutText.text(usedBytes: 8 * gib, physicalBytes: 16 * gib)
            == "\(Format.gib(8 * gib)) of \(Format.gib(16 * gib))")
    }

    @Test("is nil when the physical total is zero")
    func zeroTotal() {
        #expect(RAMReadoutText.text(usedBytes: 1, physicalBytes: 0) == nil)
    }
}
