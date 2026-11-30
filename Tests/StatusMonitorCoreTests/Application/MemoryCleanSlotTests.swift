import Foundation
import Testing
@testable import StatusMonitorCore

private final class SlotLog: RemediationLogWriter {
    func write(_ entry: RemediationLogEntry) {}
}

@Suite("MemoryCleanUseCase clean slot")
struct MemoryCleanSlotTests {
    private func makeUseCase() -> MemoryCleanUseCase {
        MemoryCleanUseCase(
            purge: FakePurge(), pressure: FakePressureRunner(), memory: ScriptedMemory([]), log: SlotLog()
        )
    }

    @Test("the slot is released when the body returns early")
    func releasesOnEarlyReturn() {
        let useCase = makeUseCase()
        func early() -> Int? {
            useCase.withReservedSlot {
                guard useCase.isCleaning else { return -1 }
                return 1
            }
        }
        #expect(early() == 1)
        #expect(useCase.isCleaning == false)
        #expect(useCase.withReservedSlot { 2 } == 2)
    }

    @Test("a second reservation during the body returns nil")
    func secondReservationReturnsNil() {
        let useCase = makeUseCase()
        let outer: String? = useCase.withReservedSlot {
            let inner: Int? = useCase.withReservedSlot { 9 }
            #expect(inner == nil)
            return "ran"
        }
        #expect(outer == "ran")
        #expect(useCase.isCleaning == false)
    }

    @Test("a clean started while the slot is held is skipped")
    func cleanSkippedWhileHeld() {
        let useCase = makeUseCase()
        let outcome = useCase.withReservedSlot { useCase.clean(.standard, trigger: "manual") }
        #expect(outcome?.skippedReason != nil)
        #expect(outcome?.steps.isEmpty == true)
    }
}
