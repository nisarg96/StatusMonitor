import Foundation

/// How the CPU item is rendered in the status bar.
public enum CPUDisplayMode: String, CaseIterable, Equatable, Sendable {
    /// Busy CPU percentage, e.g. "CPU 12%".
    case percent
    /**
     Used RAM in GiB (1024^3 bytes), shown with the label "GB", e.g. "RAM 3.2 GB".

     "GB" means used memory (app + wired + compressed), not CPU load. The bar label is "RAM" so the number is not
     mistaken for CPU.
     */
    case memoryGB
}
