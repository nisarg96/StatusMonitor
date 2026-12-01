import Foundation

/**
 Runs `memory_pressure -l warn`.

 This is the middle step of the memory clean.
 */
public protocol MemoryPressureRunner: AnyObject {
    /**
     Runs the memory pressure command once.

     - Returns: 0 when the command was stopped by the runner (the kernel reached warning and the settle time
       passed, or the cap was hit), the tool's own exit code if it exited by itself, or -1 if it could not be
       launched.
     */
    func run() -> Int32
}
