import SwiftUI

/// Thin watched-progress bar, drawn over the bottom of a poster card.
public struct ProgressBar: View {
  private let fraction: Double

  /// - Parameter fraction: Watched part, clamped to `0...1`.
  public init(fraction: Double) {
    self.fraction = min(max(fraction, 0), 1)
  }

  public var body: some View {
    GeometryReader { proxy in
      ZStack(alignment: .leading) {
        Capsule().fill(Palette.progressTrack)
        Capsule()
          .fill(Palette.progressFill)
          .frame(width: proxy.size.width * fraction)
      }
    }
    .frame(height: Layout.progressBarHeight)
    .accessibilityElement()
    .accessibilityLabel("Watched")
    .accessibilityValue(Text(fraction, format: .percent.precision(.fractionLength(0))))
  }
}

#Preview {
  ZStack(alignment: .bottom) {
    PosterPlaceholder(title: "Inception")
    ProgressBar(fraction: 0.4)
      .padding(12)
  }
  .frame(width: LayoutMetrics.platformDefault.posterSize.width, height: LayoutMetrics.platformDefault.posterSize.height)
  .clipShape(RoundedRectangle(cornerRadius: Layout.cardCornerRadius))
}
