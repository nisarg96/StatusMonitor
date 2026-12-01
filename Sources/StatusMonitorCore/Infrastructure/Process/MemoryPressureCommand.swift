import Foundation

/**
 Runs `/usr/bin/memory_pressure -l warn`, the middle step of the memory clean.

 This is a real allocation: the tool holds memory at the warning level so macOS compresses or swaps idle memory.
 The command never exits on its own, so the runner stops it 2 seconds after the kernel level first reaches
 warning or critical, and in any case after a 30-second cap.

 Blocks until the command is stopped or exits, so it must be called from a background queue.
 `MemoryCleanUseCase` is only called from the coordinator's background runner.
 */
public final class MemoryPressureCommand: MemoryPressureRunner {
    /// Seconds after the kernel level first reaches warning or critical before the tool is stopped.
    static let settleSeconds: TimeInterval = 2
    /// Hard cap in seconds on how long the tool may run, whatever the kernel level does.
    static let capSeconds: TimeInterval = 30

    private let executablePath: String
    private let arguments: [String]
    private let timeout: TimeInterval
    private let settle: TimeInterval
    private let level: MemoryPressureSource

    /**
     Creates a command that runs `memory_pressure -l warn`, stopped at warning plus 2 seconds, with a 30-second cap.

     - Parameter level: Source of the kernel memory pressure level.
     */
    public init(level: MemoryPressureSource) {
        self.executablePath = "/usr/bin/memory_pressure"
        self.arguments = ["-l", "warn"]
        self.timeout = Self.capSeconds
        self.settle = Self.settleSeconds
        self.level = level
    }

    /**
     Creates a command that runs a given executable, so tests can use a stand-in with a short deadline.

     - Parameters:
       - executablePath: Absolute path of the executable.
       - arguments: Command-line arguments.
       - timeout: Seconds before the process is stopped.
       - settle: Seconds after the kernel level first reaches warning or critical before the process is stopped.
       - level: Source of the kernel memory pressure level.
     */
    init(
        executablePath: String,
        arguments: [String],
        timeout: TimeInterval,
        settle: TimeInterval,
        level: MemoryPressureSource
    ) {
        self.executablePath = executablePath
        self.arguments = arguments
        self.timeout = timeout
        self.settle = settle
        self.level = level
    }

    /**
     Runs the command and waits until it is stopped or exits.

     The kernel level is polled every 0.25 seconds. Once it reaches warning or critical, the command is stopped
     after the settle time. The 30-second cap applies throughout. The child gets SIGTERM, then SIGKILL two seconds
     later if it has not exited.

     - Returns: 0 when the runner stopped the command (settle time passed or the cap was hit), the tool's own exit
       code if it exited by itself, or -1 if the command could not be launched.
     */
    public func run() -> Int32 {
        var warnedAt: DispatchTime?
        let result = BoundedProcessRunner.run(
            executable: executablePath,
            arguments: arguments,
            timeout: timeout,
            stopWhen: { [level, settle] in
                if let warnedAt {
                    return DispatchTime.now() >= warnedAt + settle
                }
                let current = level.readLevel()
                if current == .warning || current == .critical {
                    warnedAt = DispatchTime.now()
                }
                return false
            }
        )
        if result.timedOut || result.stoppedEarly {
            return 0
        }
        return result.status
    }
}
