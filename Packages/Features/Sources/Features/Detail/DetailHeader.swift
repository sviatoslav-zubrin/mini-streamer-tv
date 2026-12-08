import DesignSystem
import Domain
import SwiftUI

/// Title, metadata, tagline, overview and actions of the Detail screen.
/// Platform-specific controls (e.g. focusable buttons on tvOS) go in `actions`.
struct DetailSummary<Actions: View>: View {
  let item: MediaItem
  let metadata: String
  let tagline: String?
  /// `nil` shows the whole overview; use that only where the screen can scroll to it.
  let overviewLineLimit: Int?
  private let actions: Actions

  init(
    item: MediaItem,
    metadata: String,
    tagline: String?,
    overviewLineLimit: Int?,
    @ViewBuilder actions: () -> Actions
  ) {
    self.item = item
    self.metadata = metadata
    self.tagline = tagline
    self.overviewLineLimit = overviewLineLimit
    self.actions = actions()
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      Text(item.title)
        .font(Typography.detailTitle)
        .foregroundStyle(Palette.primaryText)
        .lineLimit(2)
        .accessibilityIdentifier("detail.title")
        .accessibilityAddTraits(.isHeader)

      if !metadata.isEmpty {
        Text(metadata)
          .font(Typography.detailMetadata)
          .foregroundStyle(Palette.secondaryText)
      }

      if let tagline {
        Text(tagline)
          .font(Typography.detailTagline)
          .foregroundStyle(Palette.primaryText)
      }

      Text(item.overview)
        .font(Typography.detailOverview)
        .foregroundStyle(Palette.secondaryText)
        .lineLimit(overviewLineLimit)
        .accessibilityIdentifier("detail.overview")

      actions
        .padding(.top, 8)
    }
  }
}

/// Top of the Detail screen: the summary over a full-width backdrop.
struct DetailHeader<Actions: View>: View {
  let item: MediaItem
  let metadata: String
  let tagline: String?
  let overviewLineLimit: Int?
  /// Kept free above the summary, however long it is.
  let minTopSpace: CGFloat
  private let actions: Actions

  @Environment(\.layoutMetrics) private var metrics

  init(
    item: MediaItem,
    metadata: String,
    tagline: String?,
    overviewLineLimit: Int? = 5,
    minTopSpace: CGFloat = 0,
    @ViewBuilder actions: () -> Actions
  ) {
    self.item = item
    self.metadata = metadata
    self.tagline = tagline
    self.overviewLineLimit = overviewLineLimit
    self.minTopSpace = minTopSpace
    self.actions = actions()
  }

  var body: some View {
    DetailSummary(
      item: item,
      metadata: metadata,
      tagline: tagline,
      overviewLineLimit: overviewLineLimit
    ) {
      actions
    }
    .frame(maxWidth: metrics.detailTextMaxWidth, alignment: .leading)
    .padding(.horizontal, metrics.screenHorizontalInset)
    .padding(.top, minTopSpace)
    .padding(.bottom, metrics.screenVerticalInset)
    .frame(maxWidth: .infinity, minHeight: metrics.detailHeaderMinHeight, alignment: .bottomLeading)
    .background { BackdropView(asset: item.backdrop) }
  }
}

#Preview {
  DetailHeader(
    item: MediaDetail.sample.item,
    metadata: "2024 · 2h 46m · Science Fiction, Adventure · ★ 8.1",
    tagline: MediaDetail.sample.tagline
  ) {
    Button("Play") {}
  }
  .background(Palette.background)
}
