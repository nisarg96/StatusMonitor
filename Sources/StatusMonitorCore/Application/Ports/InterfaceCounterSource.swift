import Foundation

/// Source of per-interface link-layer counters.
public protocol InterfaceCounterSource {
    /**
     Reads the link-layer counters for each network interface.

     - Returns: One record per interface.
     */
    func readInterfaces() -> [InterfaceCounters]
}
