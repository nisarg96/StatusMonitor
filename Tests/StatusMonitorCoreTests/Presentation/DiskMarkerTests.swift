import Testing
@testable import StatusMonitorCore

@Suite("DiskMarker")
struct DiskMarkerTests {
    @Test("disk read and write use letters, so they are not mistaken for network upload and download")
    func lettersNotArrows() {
        #expect(DiskMarker.read == "R")
        #expect(DiskMarker.write == "W")
    }

    @Test("disk rows use their own icons, not the network arrows")
    func rowIcons() {
        let snapshot = SystemSnapshot(disk: DiskRates(readBps: 2_048, writeBps: 1_024))
        let rows = ReadoutBuilder.rows(for: snapshot, settings: MetricSettings())
        #expect(rows.first { $0.id == "diskRead" }?.symbol == MetricSymbol.diskRead)
        #expect(rows.first { $0.id == "diskWrite" }?.symbol == MetricSymbol.diskWrite)
        #expect(MetricSymbol.diskRead != MetricSymbol.download)
        #expect(MetricSymbol.diskWrite != MetricSymbol.upload)
    }

    @Test("no disk text uses the up and down arrows")
    func noArrowsInDiskText() {
        let snapshot = SystemSnapshot(disk: DiskRates(readBps: 2_048, writeBps: 1_024))
        let segment = MenuBarItemFormatter.segment(for: .disk, snapshot: snapshot)
        #expect(segment?.value.contains("↑") == false)
        #expect(segment?.value.contains("↓") == false)
        let tooltip = ChartTooltipText.disk(readBps: 2_048, writeBps: 1_024)
        #expect(!tooltip.joined().contains("↑") && !tooltip.joined().contains("↓"))
    }
}
