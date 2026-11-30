import Foundation

/**
 Runs Standard and Extreme Clean.

 Each step is measured and logged, so reported deltas are real measurements.

 One instance is shared by Auto Clean and the Clean now buttons. Its clean slot allows one clean at a time: a clean
 that starts while another runs returns a skipped outcome.
 */
public final class MemoryCleanUseCase {
    private let purge: PrivilegedPurgeExecutor
    private let pressure: MemoryPressureRunner
    private let memory: AvailableMemorySource
    private let log: RemediationLogWriter
    private let now: () -> Date
    /**
     Called with the epoch second of each clean that ran. Skipped attempts are excluded.

     The composition root stores it as the last-clean time, so the Auto Clean cooldown counts from manual cleans too.
     */
    private let recordClean: (Double) -> Void

    /// Guards `cleanRunning` and `executedCleans`. Read and written from any thread.
    private let slotLock = NSLock()
    private var cleanRunning = false
    private var autoCleanPending = false
    private var executedCleans = 0

    /**
     Creates the use case.

     - Parameters:
       - purge: Runs the privileged purge.
       - pressure: Runs `memory_pressure -l warn`.
       - memory: Reads the available memory before and after each step.
       - log: Receives one entry per clean attempt, including skipped attempts.
       - now: Returns the current time, used for log timestamps and the clean time. Injectable for tests.
       - recordClean: Receives the epoch second of each clean that ran. The composition root stores it as the last-clean
         time.
     */
    public init(
        purge: PrivilegedPurgeExecutor,
        pressure: MemoryPressureRunner,
        memory: AvailableMemorySource,
        log: RemediationLogWriter,
        now: @escaping () -> Date = Date.init,
        recordClean: @escaping (Double) -> Void = { _ in }
    ) {
        self.purge = purge
        self.pressure = pressure
        self.memory = memory
        self.log = log
        self.now = now
        self.recordClean = recordClean
    }

    /// True while a clean holds the slot.
    public var isCleaning: Bool {
        slotLock.lock()
        defer { slotLock.unlock() }
        return cleanRunning
    }

    /// The number of cleans that ran, skips excluded. Auto Clean compares it between ticks to notice a manual clean.
    public var executedCleanCount: Int {
        slotLock.lock()
        defer { slotLock.unlock() }
        return executedCleans
    }

    /**
     Runs `body` while holding the shared clean slot, and gives the slot back when `body` returns.

     The slot is released on every exit from `body`, so a caller cannot leave it taken.

     - Parameter body: The work to run while the slot is held. It runs on the calling thread.
     - Returns: The result of `body`, or nil when a clean already holds the slot and `body` did not run.
     */
    public func withReservedSlot<T>(_ body: () -> T) -> T? {
        reserveSlot(allowingAutoReservation: false, body)
    }

    /**
     Marks an automatic clean as queued, or clears the mark.

     While the mark is set, a manual clean is skipped, so a manual and an automatic clean share one in-flight guard even
     before the automatic clean starts running. The queued automatic clean itself is not blocked by the mark.

     - Parameter pending: True when an automatic clean is queued or running, false once it has finished.
     */
    func setAutoCleanPending(_ pending: Bool) {
        slotLock.lock()
        autoCleanPending = pending
        slotLock.unlock()
    }

    private func reserveSlot<T>(allowingAutoReservation: Bool, _ body: () -> T) -> T? {
        slotLock.lock()
        guard !cleanRunning, allowingAutoReservation || !autoCleanPending else {
            slotLock.unlock()
            return nil
        }
        cleanRunning = true
        slotLock.unlock()
        defer { releaseCleanSlot() }
        return body()
    }

    /**
     Runs a clean.

     - Parameters:
       - preset: The clean to run.
       - trigger: What started the clean, such as `manual` or `auto`. It is recorded in the log and the outcome.
     - Returns: The outcome. It is skipped, with no steps, when another clean is running or the purge helper is not
       available.
     */
    public func clean(_ preset: CleanPreset, trigger: String) -> CleanOutcome {
        reserveSlot(allowingAutoReservation: trigger == AutoCleanCoordinator.trigger) {
            runClean(preset, trigger: trigger)
        } ?? logged(CleanOutcome(
            preset: preset, trigger: trigger,
            skippedReason: AutoCleanDecision.SkipReason.cleanInProgress.message, steps: []
        ))
    }

    private func runClean(_ preset: CleanPreset, trigger: String) -> CleanOutcome {
        guard purge.isAvailable() else {
            return logged(CleanOutcome(
                preset: preset, trigger: trigger,
                skippedReason: AutoCleanDecision.SkipReason.helperNotAvailable.message, steps: []
            ))
        }
        let steps = executeSteps(preset)
        recordCleanRan()
        return logged(CleanOutcome(preset: preset, trigger: trigger, skippedReason: nil, steps: steps))
    }

    /**
     Runs the steps of a preset in order, measuring each one.

     Standard purges inactive file-backed memory. It does not free wired memory or stop runaway processes. Extreme runs
     purge, then `memory_pressure -l warn`, then a second purge.

     - Parameter preset: The preset whose steps to run.
     - Returns: The measured steps, in order.
     */
    private func executeSteps(_ preset: CleanPreset) -> [CleanStep] {
        switch preset {
        case .standard:
            return [measured(name: "purge") { purge.purge() }]
        case .extreme:
            return [
                measured(name: "purge") { purge.purge() },
                measured(name: "memory_pressure -l warn") { pressure.run() },
                measured(name: "purge (second pass)") { purge.purge() }
            ]
        }
    }

    private func recordCleanRan() {
        recordClean(now().timeIntervalSince1970)
        slotLock.lock()
        executedCleans += 1
        slotLock.unlock()
    }

    private func releaseCleanSlot() {
        slotLock.lock()
        cleanRunning = false
        slotLock.unlock()
    }

    private func measured(name: String, _ action: () -> Int32) -> CleanStep {
        let before = memory.readAvailableBytes()
        let exitCode = action()
        let after = memory.readAvailableBytes()
        return CleanStep(name: name, exitCode: exitCode, availableBeforeBytes: before, availableAfterBytes: after)
    }

    private func logged(_ outcome: CleanOutcome) -> CleanOutcome {
        let message: String
        if let reason = outcome.skippedReason {
            message = "skipped: \(reason) [\(outcome.preset.rawValue), trigger: \(outcome.trigger)]"
        } else {
            let steps = outcome.steps.map { step -> String in
                let exit = step.exitCode.map(String.init) ?? "n/a"
                let delta = step.deltaBytes.map { "\($0) bytes" } ?? "unmeasured"
                return "\(step.name) exit=\(exit) delta=\(delta)"
            }
            let total = outcome.totalDeltaBytes.map { "\($0) bytes" } ?? "unmeasured"
            message = "clean \(outcome.preset.rawValue) [trigger: \(outcome.trigger)] total delta=\(total); "
                + steps.joined(separator: "; ")
        }
        log.write(RemediationLogEntry(timestamp: now(), message: message))
        return outcome
    }
}
