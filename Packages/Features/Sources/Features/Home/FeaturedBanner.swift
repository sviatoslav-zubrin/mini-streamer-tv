import DesignSystem
import Domain
import SwiftUI

/// Full-width hero for the featured title: backdrop, title, metadata and overview.
/// Platform-specific controls (e.g. a focusable button on tvOS) go in `actions`.
struct FeaturedBanner<Actions: View>: View {
  let item: MediaItem
  private let actions: Actions
  @Environment(\.layoutMetrics) private var metrics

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
    .frame(maxWidth: metrics.bannerTextMaxWidth, alignment: .leading)
    .padding(.horizontal, metrics.screenHorizontalInset)
    .padding(.bottom, metrics.screenVerticalInset)
    .frame(maxWidth: .infinity, minHeight: metrics.bannerHeight, alignment: .bottomLeading)
    .background { BackdropView(asset: item.backdrop) }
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
