import AppKit
import SwiftUI

/// A light or dark menu bar specimen, 36 pt tall, holding one item's glyph.
struct SettingsPreviewTile: View {
    /// The glyph image to show on the specimen.
    let image: NSImage
    /// True for the dark specimen, false for the light one.
    let dark: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(dark ? SettingsPalette.previewDark : SettingsPalette.previewLight)
            SettingsAppearanceImage(image: image, dark: dark)
        }
        .frame(height: 36)
        .frame(maxWidth: .infinity)
        .accessibilityLabel(dark ? "Dark menu bar preview" : "Light menu bar preview")
    }
}
