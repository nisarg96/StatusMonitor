import Testing
@testable import StatusMonitorCore

@Suite("ReadoutRowID")
struct ReadoutRowIDTests {
    @Test("each battery row id keeps its stable string and maps to its detail toggle")
    func rawValuesAndDetails() {
        #expect(ReadoutRowID.charge.rawValue == "batt")
        #expect(ReadoutRowID.lowPowerMode.rawValue == "lpm")
        #expect(ReadoutRowID(rawValue: "flow")?.batteryDetail == .powerFlow)
        #expect(ReadoutRowID(rawValue: "temp") == nil)
    }
}
