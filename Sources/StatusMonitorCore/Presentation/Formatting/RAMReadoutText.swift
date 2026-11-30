import Foundation

/// The "used of total" text for the popover's RAM row.
public enum RAMReadoutText {
    /**
     Builds the RAM row text.

     - Parameters:
       - usedBytes: Used RAM, in bytes (GiB steps of 1024³ when shown).
       - physicalBytes: The Mac's physical RAM, in bytes.
     - Returns: For example "9.0 GB of 16.0 GB", or nil when the physical total is zero.
     */
    public static func text(usedBytes: UInt64, physicalBytes: UInt64) -> String? {
        guard physicalBytes > 0 else { return nil }
        return "\(Format.gib(usedBytes)) of \(Format.gib(physicalBytes))"
    }
}
