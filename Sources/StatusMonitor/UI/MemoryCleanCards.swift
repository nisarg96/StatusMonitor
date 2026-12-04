import StatusMonitorCore
import SwiftUI

/**
 The Clean card.

 `onClean` nil hides the Clean now button.
 */
struct MemoryCleanCards: View {
    /// Disables the Clean now button while a clean runs.
    let isBusy: Bool
    /// Runs the clean, or nil to hide the button.
    let onClean: ((CleanPreset) -> Void)?

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            MemoryCleanCard(
                title: "Clean",
                description: "Purges, applies memory pressure until macOS reaches its warning level, "
                    + "then purges again. Takes up to about 30 s.",
                isBusy: isBusy,
                action: onClean.map { clean in { clean(.memory) } }
            )
        }
    }
}
