import SwiftUI

/// A label on the left, a monospaced value on the right.
struct PopoverValueRow: View {
    /// The label on the left.
    let label: String
    /// The value on the right, already formatted.
    let value: String
    /// The value's colour.
    var accent: Color = PopoverPalette.text

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(label)
                .font(.system(size: 13))
                .foregroundStyle(PopoverPalette.text)
            Spacer(minLength: 8)
            Text(value)
                .font(.system(size: 13, design: .monospaced))
                .foregroundStyle(accent)
                .lineLimit(1)
        }
    }
}
