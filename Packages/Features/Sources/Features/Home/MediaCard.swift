import DesignSystem
import Domain
import SwiftUI

/// A poster card for one title. Shared by all platforms; the focus effect comes
/// from `FocusableCard` and only shows on tvOS.
struct MediaCard: View {
  let item: MediaItem
  let action: () -> Void

  @Environment(\.imageURLResolver) private var resolver
  @Environment(\.displayScale) private var displayScale

  var body: some View {
    FocusableCard(action: action) {
      RemoteImage(url: posterURL, size: Layout.posterSize) {
        PosterPlaceholder(title: item.title)
      }
    }
    .accessibilityLabel(item.title)
    .accessibilityIdentifier("home.card.\(item.id.kind.rawValue)-\(item.id.value)")
  }

  private var posterURL: URL? {
    resolver.url(for: item.poster, pointWidth: Layout.posterSize.width, displayScale: displayScale)
  }
}

#Preview {
  MediaCard(item: HomeFeed.sample.shelves[0].items[0], action: {})
    .padding(Layout.focusOverflow)
    .background(Palette.background)
}
