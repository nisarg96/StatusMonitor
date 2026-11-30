import StatusMonitorCore
import SwiftUI

/**
 The Standard and Extreme clean cards.

 `onClean` nil hides the Clean now buttons.
 */
struct MemoryCleanCards: View {
    /// Disables the Clean now buttons while a clean runs.
    let isBusy: Bool
    /// Runs the clean for a preset, or nil to hide the buttons.
    let onClean: ((CleanPreset) -> Void)?

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            MemoryCleanCard(
                title: "Standard clean",
                description: "Purges inactive file cache once. Quick, and open apps keep running.",
                isBusy: isBusy,
                action: onClean.map { clean in { clean(.standard) } }
            )
            MemoryCleanCard(
                title: "Extreme clean",
                description: "Purges, runs memory_pressure -l warn, then purges again. Frees more and takes longer.",
                isBusy: isBusy,
                action: onClean.map { clean in { clean(.extreme) } }
            )
        }
    }
}
