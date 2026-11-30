import Foundation

/**
 Available memory in bytes: free + inactive + purgeable pages, times the page size.

 This is the single formula used everywhere. The Clean report and Auto Clean both use it, so their numbers agree.
 */
public enum AvailableMemoryCalculator {
    /**
     Returns the available memory in bytes.

     - Parameters:
       - freePages: The number of free pages.
       - inactivePages: The number of inactive pages.
       - purgeablePages: The number of purgeable pages.
       - pageSize: The page size in bytes.
     - Returns: Available memory in bytes.
     */
    public static func availableBytes(
        freePages: UInt64,
        inactivePages: UInt64,
        purgeablePages: UInt64,
        pageSize: UInt64
    ) -> UInt64 {
        (freePages + inactivePages + purgeablePages) * pageSize
    }
}
