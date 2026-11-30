import Foundation
@testable import StatusMonitorCore

final class FakePressureRunner: MemoryPressureRunner {
    var exitCode: Int32 = 0
    private(set) var runs = 0

    func run() -> Int32 {
        runs += 1
        return exitCode
    }
}
