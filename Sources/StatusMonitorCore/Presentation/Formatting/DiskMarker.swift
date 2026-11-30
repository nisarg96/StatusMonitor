/**
 The letters that label disk read and write rates.

 Disk traffic uses letters, not the up and down arrows, because the arrows mean upload and download for the network
 and are easily misread for the disk.
 */
public enum DiskMarker {
    /// Marks the disk read rate.
    public static let read = "R"
    /// Marks the disk write rate.
    public static let write = "W"
}
