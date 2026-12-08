import SwiftUI

/// Shown while artwork loads or when a title has no artwork.
public struct PosterPlaceholder: View {
  private let title: String

  public init(title: String) {
    self.title = title
  }

  public var body: some View {
    ZStack {
      Rectangle().fill(Palette.placeholder)
      Text(title)
        .font(Typography.placeholderTitle)
        .foregroundStyle(Palette.secondaryText)
        .multilineTextAlignment(.center)
        .lineLimit(3)
        .padding()
    }
    .accessibilityHidden(true)
  }
}

#Preview {
  PosterPlaceholder(title: "The Long Title of a Movie")
    .frame(width: LayoutMetrics.platformDefault.posterSize.width, height: LayoutMetrics.platformDefault.posterSize.height)
}
