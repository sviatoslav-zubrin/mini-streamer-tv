import SwiftUI

/// A titled, horizontally scrolling row of cards.
///
/// On tvOS the row also:
/// - is a focus section, so swiping up/down from anywhere lands in the row even
///   if no card sits directly above/below the currently focused view;
/// - remembers the last focused card and returns focus to it when focus comes
///   back into the row. `UICollectionView` does this automatically
///   (`remembersLastFocusedIndexPath`); SwiftUI stacks don't, so without this
///   focus would jump to whichever card is geometrically closest.
public struct CarouselRow<Item: Identifiable, Card: View>: View {
  private let title: String
  private let items: [Item]
  private let card: (Item) -> Card

  @FocusState private var focusedID: Item.ID?
  @State private var lastFocusedID: Item.ID?

  public init(title: String, items: [Item], @ViewBuilder card: @escaping (Item) -> Card) {
    self.title = title
    self.items = items
    self.card = card
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: Layout.rowTitleSpacing) {
      Text(title)
        .font(Typography.rowTitle)
        .foregroundStyle(Palette.primaryText)
        .padding(.horizontal, Layout.screenHorizontalInset)
        .accessibilityAddTraits(.isHeader)

      ScrollView(.horizontal, showsIndicators: false) {
        LazyHStack(spacing: Layout.cardSpacing) {
          ForEach(items) { item in
            card(item)
              #if os(tvOS)
              .focused($focusedID, equals: item.id)
              #endif
          }
        }
        .padding(.horizontal, Layout.screenHorizontalInset)
        .padding(.vertical, Layout.focusOverflow)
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
      #endif
    }
  }
}

private struct PreviewItem: Identifiable {
  let id: Int
}

#Preview {
  VStack(alignment: .leading, spacing: Layout.rowSpacing) {
    ForEach(["Trending", "Popular"], id: \.self) { title in
      CarouselRow(title: title, items: (1...10).map(PreviewItem.init)) { item in
        FocusableCard(action: {}) {
          PosterPlaceholder(title: "\(title) \(item.id)")
            .frame(width: Layout.posterSize.width, height: Layout.posterSize.height)
        }
      }
    }
  }
  .background(Palette.background)
}
