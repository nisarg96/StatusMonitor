import StatusMonitorCore
import SwiftUI

/// One clean: a title, a one-line description, and a Clean now button when cleaning is connected.
struct MemoryCleanCard: View {
    /// The card's heading, such as "Standard clean".
    let title: String
    /// A one-line description of what the clean does.
    let description: String
    /// Disables the Clean now button while a clean runs.
    let isBusy: Bool
    /// The Clean now action, or nil to hide the button.
    let action: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
            Text(description)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            if let action {
                Button("Clean now", action: action)
                    .disabled(isBusy)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 120, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: 10).strokeBorder(Color(nsColor: .separatorColor)))
    }
}
