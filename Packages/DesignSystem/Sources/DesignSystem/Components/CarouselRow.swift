import SwiftUI

/// A titled, horizontally scrolling row of cards.
///
/// On tvOS the row also:
/// - is a focus section, so swiping up/down from anywhere lands in the row even
///   if no card sits directly above/below the currently focused view;
/// - remembers the last focused card and returns focus to it when focus comes
///   back into the row. `UICollectionView` does this automatically
///   (`remembersLastFocusedIndexPath`); SwiftUI stacks don't, so without this
///   focus would jump to whichever card is geometrically closest;
/// - moves focus to a specific card on request (`focusRequest`), e.g. to restore
///   focus after returning from another screen.
public struct CarouselRow<Item: Identifiable, Card: View>: View {
  private let title: String
  private let items: [Item]
  private let card: (Item) -> Card
  @Binding private var focusRequest: Item.ID?

  @FocusState private var focusedID: Item.ID?
  @State private var lastFocusedID: Item.ID?
  @Environment(\.layoutMetrics) private var metrics

  /// - Parameter focusRequest: Set it to an item's ID to focus that card (tvOS).
  ///   The row clears it back to `nil` once applied, so a request is used once
  ///   and isn't re-applied when a lazily loaded row scrolls back into view.
  public init(
    title: String,
    items: [Item],
    focusRequest: Binding<Item.ID?> = .constant(nil),
    @ViewBuilder card: @escaping (Item) -> Card
  ) {
    self.title = title
    self.items = items
    self._focusRequest = focusRequest
    self.card = card
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: metrics.rowTitleSpacing) {
      Text(title)
        .font(Typography.rowTitle)
        .foregroundStyle(Palette.primaryText)
        .padding(.horizontal, metrics.screenHorizontalInset)
        .accessibilityAddTraits(.isHeader)

      ScrollView(.horizontal, showsIndicators: false) {
        LazyHStack(spacing: metrics.cardSpacing) {
          ForEach(items) { item in
            card(item)
              #if os(tvOS)
              .focused($focusedID, equals: item.id)
              #endif
          }
        }
        .padding(.horizontal, metrics.screenHorizontalInset)
        .padding(.vertical, metrics.focusOverflow)
      }
      // A scaled-up focused card and its shadow extend past the scroll view's
      // bounds; without this they'd be clipped. The vertical padding above leaves room.
      .scrollClipDisabled()
      #if os(tvOS)
      .focusSection()
      // `.userInitiated` makes this apply when the user swipes into the row,
      // not only when the screen first appears.
      .defaultFocus($focusedID, lastFocusedID ?? items.first?.id, priority: .userInitiated)
      .onChange(of: focusedID) { _, newID in
        if let newID { lastFocusedID = newID }
      }
      // `initial: true` also handles a request that's already set when the row appears.
      .onChange(of: focusRequest, initial: true) { _, requestedID in
        guard let requestedID, items.contains(where: { $0.id == requestedID }) else { return }
        lastFocusedID = requestedID
        focusedID = requestedID
        focusRequest = nil
      }
      #endif
    }
  }
}

private struct PreviewItem: Identifiable {
  let id: Int
}

#Preview {
  VStack(alignment: .leading, spacing: LayoutMetrics.platformDefault.rowSpacing) {
    ForEach(["Trending", "Popular"], id: \.self) { title in
      CarouselRow(title: title, items: (1...10).map(PreviewItem.init)) { item in
        FocusableCard(action: {}) {
          PosterPlaceholder(title: "\(title) \(item.id)")
            .frame(width: LayoutMetrics.platformDefault.posterSize.width, height: LayoutMetrics.platformDefault.posterSize.height)
        }
      }
    }
  }
  .background(Palette.background)
}
