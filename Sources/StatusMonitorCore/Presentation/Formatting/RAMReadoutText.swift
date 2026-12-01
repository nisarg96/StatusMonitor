import Foundation

/// The "used of total" text for the popover's RAM row.
public enum RAMReadoutText {
    /**
     Builds the RAM row text.

     - Parameters:
       - usedBytes: Used RAM, in bytes (GiB steps of 1024³ when shown).
       - physicalBytes: The Mac's physical RAM, in bytes.
       - unit: GB or percent. Defaults to `.gigabytes`.
       - basis: Used or free memory. Defaults to `.used`.
     - Returns: For example "9.0 GB of 16.0 GB", "7.0 GB free of 16.0 GB", "56% used" or "44% free". Nil when the
       physical total is zero.
     */
    public static func text(
        usedBytes: UInt64,
        physicalBytes: UInt64,
        unit: RAMDisplayUnit = .gigabytes,
        basis: UsageBasis = .used
    ) -> String? {
        guard physicalBytes > 0 else { return nil }
        let clampedUsed = min(usedBytes, physicalBytes)
        let freeBytes = physicalBytes - clampedUsed
        let shownBytes = basis == .used ? clampedUsed : freeBytes
        switch (unit, basis) {
        case (.gigabytes, .used):
            return "\(Format.gib(usedBytes)) of \(Format.gib(physicalBytes))"
        case (.gigabytes, .free):
            return "\(Format.gib(freeBytes)) free of \(Format.gib(physicalBytes))"
        case (.percent, _):
            let percent = Double(shownBytes) / Double(physicalBytes) * 100
            return "\(Format.percent(percent)) \(basis.rawValue)"
        }
    }
}
