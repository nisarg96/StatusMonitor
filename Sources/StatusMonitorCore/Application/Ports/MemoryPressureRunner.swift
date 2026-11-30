import Foundation

/**
 Runs `memory_pressure -l warn`.

 This is the middle step of Extreme Clean.
 */
public protocol MemoryPressureRunner: AnyObject {
    /**
     Runs the memory pressure command once.

     - Returns: The process exit code.
     */
    func run() -> Int32
}
