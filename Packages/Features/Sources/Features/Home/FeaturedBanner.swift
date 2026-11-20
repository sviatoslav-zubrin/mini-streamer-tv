import DesignSystem
import Domain
import SwiftUI

/// Full-width hero for the featured title: backdrop, title, metadata and overview.
/// Platform-specific controls (e.g. a focusable button on tvOS) go in `actions`.
struct FeaturedBanner<Actions: View>: View {
  let item: MediaItem
  private let actions: Actions

  @Environment(\.imageURLResolver) private var resolver
  @Environment(\.displayScale) private var displayScale

  init(item: MediaItem, @ViewBuilder actions: () -> Actions) {
    self.item = item
    self.actions = actions()
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      Text(item.title)
        .font(Typography.bannerTitle)
        .foregroundStyle(Palette.primaryText)
        .lineLimit(2)

      if let metadata {
        Text(metadata)
          .font(Typography.bannerMetadata)
          .foregroundStyle(Palette.secondaryText)
      }

      Text(item.overview)
        .font(Typography.bannerOverview)
        .foregroundStyle(Palette.secondaryText)
        .lineLimit(2)

      actions
        .padding(.top, 8)
    }
    .frame(maxWidth: Layout.bannerTextMaxWidth, alignment: .leading)
    .padding(.horizontal, Layout.screenHorizontalInset)
    .padding(.bottom, Layout.screenVerticalInset)
    .frame(maxWidth: .infinity, minHeight: Layout.bannerHeight, alignment: .bottomLeading)
    .background { backdrop }
  }

  private var backdrop: some View {
    GeometryReader { proxy in
      RemoteImage(
        url: resolver.url(for: item.backdrop, pointWidth: proxy.size.width, displayScale: displayScale),
        size: proxy.size
      ) {
        Rectangle().fill(Palette.placeholder)
      }
      .overlay { Rectangle().fill(Palette.scrim) }
    }
    .accessibilityHidden(true)
  }

  /// e.g. "2024 · Series · ★ 8.1"
  private var metadata: String? {
    var parts: [String] = []
    if let year = item.releaseYear { parts.append(String(year)) }
    parts.append(item.id.kind == .movie ? "Movie" : "Series")
    if let rating = item.rating { parts.append("★ \(rating.formatted(.number.precision(.fractionLength(1))))") }
    return parts.joined(separator: " · ")
  }
}

#Preview {
  FeaturedBanner(item: HomeFeed.sample.featured) {
    Button("More Info") {}
  }
  .background(Palette.background)
}
