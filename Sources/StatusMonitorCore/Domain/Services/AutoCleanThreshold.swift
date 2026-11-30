import Foundation

/**
 Auto Clean threshold, expressed as a percentage of physical RAM in use.

 Auto Clean runs when used RAM reaches the threshold. The slider offers 70% to 100% in 5% steps.
 */
public enum AutoCleanThreshold {
    /// The default threshold, in percent of physical RAM in use.
    public static let defaultPercent = 85
    /// The lowest threshold the slider offers, in percent.
    public static let minimumPercent = 70
    /// The highest threshold the slider offers, in percent.
    public static let maximumPercent = 100
    /// The slider step, in percentage points.
    public static let stepPercent = 5

    /// Every stop on the slider, in order.
    public static let stops: [Int] = Array(stride(from: minimumPercent, through: maximumPercent, by: stepPercent))

    /**
     Snaps a percentage to the nearest slider stop.

     Clamps to 70...100 and snaps to the nearest 5% step, so a stored or typed value always lands on a slider stop.

     - Parameter percent: The percentage to snap.
     - Returns: The slider stop, from 70 to 100 in 5-point steps.
     */
    public static func snapped(_ percent: Int) -> Int {
        let clamped = min(maximumPercent, max(minimumPercent, percent))
        let steps = Int((Double(clamped - minimumPercent) / Double(stepPercent)).rounded())
        return min(maximumPercent, minimumPercent + steps * stepPercent)
    }

    /**
     Returns the free memory left at a threshold, in GiB.

     Shown next to the slider so the percentage has a concrete meaning.

     - Parameters:
       - percent: The threshold as a whole percentage of physical RAM.
       - physicalRAMBytes: Total physical memory in bytes.
     - Returns: Free memory in GiB (1 GiB is 1024^3 bytes).
     */
    public static func freeGBAt(percent: Int, physicalRAMBytes: UInt64) -> Double {
        let free = Double(physicalRAMBytes) * Double(100 - percent) / 100
        return free / 1_073_741_824
    }
}
