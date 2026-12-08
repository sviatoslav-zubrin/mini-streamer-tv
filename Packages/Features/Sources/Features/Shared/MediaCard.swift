import DesignSystem
import Domain
import SwiftUI

/// A poster card for one title. Shared by all platforms; the focus effect comes
/// from `FocusableCard` and only shows on tvOS.
struct MediaCard: View {
  let item: MediaItem
  /// Screen-specific prefix for the accessibility identifier, e.g. "home.card"
  /// → "home.card.movie-27205". Used by UI tests.
  var identifierPrefix = "home.card"
  /// Watched fraction; shows a progress bar over the poster when set (Continue Watching).
  var progress: Double?
  let action: () -> Void

  @Environment(\.imageURLResolver) private var resolver
  @Environment(\.displayScale) private var displayScale
  @Environment(\.layoutMetrics) private var metrics

  var body: some View {
    FocusableCard(action: action) {
      RemoteImage(url: posterURL, size: metrics.posterSize) {
        PosterPlaceholder(title: item.title)
      }
      .overlay(alignment: .bottom) {
        if let progress {
          ProgressBar(fraction: progress)
            .padding(12)
        }
      }
    }
    .accessibilityLabel(item.title)
    .accessibilityIdentifier("\(identifierPrefix).\(item.id.kind.rawValue)-\(item.id.value)")
  }

  private var posterURL: URL? {
    resolver.url(for: item.poster, pointWidth: metrics.posterSize.width, displayScale: displayScale)
  }
}

#Preview {
  MediaCard(item: HomeFeed.sample.shelves[0].items[0], action: {})
    .padding(LayoutMetrics.platformDefault.focusOverflow)
    .background(Palette.background)
}
