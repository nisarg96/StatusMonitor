import SwiftUI

/// A 4 pt bar with a 2 pt radius. The fraction is clamped to 0...1.
struct PopoverBar: View {
    /// The filled share of the bar. Values outside 0...1 are clamped, and non-finite values draw empty.
    let fraction: Double
    /// The colour of the filled part.
    var fill: Color = PopoverPalette.fill

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 2).fill(PopoverPalette.track)
                RoundedRectangle(cornerRadius: 2)
                    .fill(fill)
                    .frame(width: proxy.size.width * clamped)
            }
        }
        .frame(height: 4)
    }

    private var clamped: Double {
        guard fraction.isFinite else { return 0 }
        return min(1, max(0, fraction))
    }
}
