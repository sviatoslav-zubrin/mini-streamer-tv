import DesignSystem
import Domain
import SwiftUI

/// Top of the Detail screen: backdrop, title, metadata, tagline and overview.
/// Platform-specific controls (e.g. focusable buttons on tvOS) go in `actions`.
struct DetailHeader<Actions: View>: View {
  let item: MediaItem
  let metadata: String
  let tagline: String?
  private let actions: Actions

  init(item: MediaItem, metadata: String, tagline: String?, @ViewBuilder actions: () -> Actions) {
    self.item = item
    self.metadata = metadata
    self.tagline = tagline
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
        .lineLimit(5)
        .accessibilityIdentifier("detail.overview")

      actions
        .padding(.top, 8)
    }
    .frame(maxWidth: Layout.detailTextMaxWidth, alignment: .leading)
    .padding(.horizontal, Layout.screenHorizontalInset)
    .padding(.bottom, Layout.screenVerticalInset)
    .frame(maxWidth: .infinity, minHeight: Layout.detailHeaderMinHeight, alignment: .bottomLeading)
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
