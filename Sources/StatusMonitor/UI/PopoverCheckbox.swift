import SwiftUI

/**
 A 14 pt checkbox drawn in the accent colour.

 It is drawn as a symbol so the colour is the app's, not the system's.
 */
struct PopoverCheckbox: View {
    /// The accessibility label, such as "Show CPU and memory".
    let label: String
    /// The checkbox state.
    let isOn: Bool
    /// Called with the requested state when the checkbox is pressed.
    let action: (Bool) -> Void

    var body: some View {
        Button {
            action(!isOn)
        } label: {
            Image(systemName: isOn ? "checkmark.square.fill" : "square")
                .font(.system(size: 14))
                .foregroundStyle(isOn ? PopoverPalette.accent : PopoverPalette.secondaryText)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityValue(isOn ? "On" : "Off")
    }
}
