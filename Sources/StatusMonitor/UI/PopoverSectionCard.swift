import SwiftUI

/**
 One popover section as a card: a title with a show checkbox at the right, a divider, then the body.

 `shown` is nil for a section with no switch (Memory Clean). A section that is off keeps its header, so the user can
 switch it back on, and hides only its body.
 */
struct PopoverSectionCard<Body: View>: View {
    /// The section's heading.
    let title: String
    /// The checkbox state, or nil for a section with no switch.
    let shown: Bool?
    /// Called with the new state when the checkbox is pressed, or nil for a section with no switch.
    let onToggle: ((Bool) -> Void)?
    /// Builds the section's body, which is hidden while `shown` is false.
    @ViewBuilder let content: () -> Body

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            header
            if shown != false {
                Rectangle()
                    .fill(PopoverPalette.divider)
                    .frame(height: 1)
                content()
            }
        }
        .padding(.top, 12)
        .padding(.horizontal, 14)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12).fill(PopoverPalette.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12).stroke(PopoverPalette.cardBorder, lineWidth: 1)
        )
    }

    private var header: some View {
        HStack(spacing: 8) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(PopoverPalette.secondaryText)
            Spacer(minLength: 8)
            if let shown, let onToggle {
                PopoverCheckbox(label: "Show \(title)", isOn: shown, action: onToggle)
            }
        }
    }
}
