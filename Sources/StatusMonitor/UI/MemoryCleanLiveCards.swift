import StatusMonitorCore
import SwiftUI

/// The same cards, observing the clean view model so the buttons disable while a clean runs.
struct MemoryCleanLiveCards: View {
    /// The clean view model whose `isCleaning` state disables the buttons.
    @ObservedObject var model: MemoryCleanViewModel

    var body: some View {
        MemoryCleanCards(isBusy: model.isCleaning, onClean: { model.clean($0) })
    }
}
