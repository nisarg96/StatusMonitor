import AppKit
import SwiftUI

/**
 Shows an image under a fixed appearance.

 A template image takes its colour from the view it is drawn in, so the view's appearance decides whether the glyph
 is drawn for a light or dark bar.
 */
struct SettingsAppearanceImage: NSViewRepresentable {
    /// The image to show.
    let image: NSImage
    /// True to draw under the dark appearance, false for the light one.
    let dark: Bool

    /// Creates the image view, centred and unscaled.
    func makeNSView(context: Context) -> NSImageView {
        let view = NSImageView()
        view.imageScaling = .scaleNone
        view.imageAlignment = .alignCenter
        view.setContentHuggingPriority(.defaultLow, for: .horizontal)
        return view
    }

    /// Applies the image and the fixed appearance to the image view.
    func updateNSView(_ view: NSImageView, context: Context) {
        view.image = image
        view.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
    }
}
