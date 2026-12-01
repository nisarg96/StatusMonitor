import Foundation
import Testing
@testable import StatusMonitorCore

@Suite("MemoryCleanUseCase")
struct MemoryCleanUseCaseTests {
    @Test("the clean runs purge, memory_pressure, then a second purge, each measured")
    func memoryMeasures() {
        let purge = FakePurge()
        let pressure = FakePressureRunner()
        let log = RecordingLog()
        let useCase = MemoryCleanUseCase(
            purge: purge,
            pressure: pressure,
            memory: ScriptedMemory([100, 300, 300, 450, 450, 470]), log: log
        )
        let outcome = useCase.clean(.memory, trigger: "manual")

        #expect(purge.purgeCalls == 2)
        #expect(pressure.runs == 1)
        #expect(outcome.skippedReason == nil)
        #expect(outcome.steps.map(\.name) == ["purge", "memory_pressure -l warn", "purge (second pass)"])
        #expect(outcome.steps.map(\.deltaBytes) == [200, 150, 20])
        #expect(outcome.totalDeltaBytes == 370)
    }

    @Test("a negative delta (memory consumed meanwhile) is reported as negative, not clamped")
    func negativeDelta() {
        let useCase = MemoryCleanUseCase(
            purge: FakePurge(),
            pressure: FakePressureRunner(),
            memory: ScriptedMemory([2_000, 1_900, 1_900, 1_600, 1_600, 1_500]), log: RecordingLog()
        )
        #expect(useCase.clean(.memory, trigger: "manual").totalDeltaBytes == -500)
    }

    @Test("an unreadable memory value makes the delta unmeasured, never zero")
    func unmeasuredDelta() {
        let useCase = MemoryCleanUseCase(
            purge: FakePurge(),
            pressure: FakePressureRunner(),
            memory: ScriptedMemory([nil, 500, 500, 600, 600, 700]), log: RecordingLog()
        )
        let outcome = useCase.clean(.memory, trigger: "manual")
        #expect(outcome.totalDeltaBytes == nil)
        #expect(outcome.steps[0].deltaBytes == nil)
    }

    @Test("without the helper, the clean is skipped, no step runs, and the skip is logged")
    func helperMissingSkips() {
        let purge = FakePurge()
        purge.available = false
        let pressure = FakePressureRunner()
        let log = RecordingLog()
        let useCase = MemoryCleanUseCase(
            purge: purge,
            pressure: pressure,
            memory: ScriptedMemory([]), log: log
        )
        let outcome = useCase.clean(.memory, trigger: "auto")

        #expect(purge.purgeCalls == 0)
        #expect(pressure.runs == 0)
        #expect(outcome.skippedReason == "helper not available")
        #expect(outcome.steps.isEmpty)
        #expect(log.entries.count == 1)
        #expect(log.entries[0].message.contains("skipped: helper not available"))
    }

    @Test("the log line records the exit code of each step")
    func exitCodeLogged() {
        let purge = FakePurge()
        purge.purgeExitCode = 0
        let pressure = FakePressureRunner()
        pressure.exitCode = 3
        let log = RecordingLog()
        let useCase = MemoryCleanUseCase(
            purge: purge,
            pressure: pressure,
            memory: ScriptedMemory([1, 2, 2, 3, 3, 4]), log: log
        )
        _ = useCase.clean(.memory, trigger: "manual")
        #expect(log.entries.count == 1)
        #expect(log.entries[0].message.contains("memory_pressure -l warn exit=3"))
        #expect(log.entries[0].message.contains("purge exit=0"))
    }

    @Test("a failed first purge still runs all three steps")
    func failedFirstPurgeRunsAllSteps() {
        let purge = FakePurge()
        purge.purgeExitCode = 1
        let pressure = FakePressureRunner()
        let useCase = MemoryCleanUseCase(
            purge: purge,
            pressure: pressure,
            memory: ScriptedMemory([1, 2, 2, 3, 3, 4]), log: RecordingLog()
        )
        let outcome = useCase.clean(.memory, trigger: "manual")

        #expect(purge.purgeCalls == 2)
        #expect(pressure.runs == 1)
        #expect(outcome.steps.count == 3)
    }

    @Test("the log line names the preset and the trigger")
    func logNamesPresetAndTrigger() {
        let log = RecordingLog()
        let useCase = MemoryCleanUseCase(
            purge: FakePurge(),
            pressure: FakePressureRunner(),
            memory: ScriptedMemory([1, 2, 2, 3, 3, 4]), log: log
        )
        _ = useCase.clean(.memory, trigger: "manual")
        #expect(log.entries[0].message.contains("clean memory [trigger: manual]"))
    }
}
