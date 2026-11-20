#if os(tvOS)
import DesignSystem
import Domain
import SwiftUI

/// Home screen for tvOS: featured banner on top, carousels below.
///
/// Focus behavior:
/// - On launch, focus starts on the banner's "More Info" button (`defaultFocus`).
/// - The banner and every row are focus sections, so up/down always moves
///   between them, even when nothing is directly above/below the focused card.
/// - Each `CarouselRow` remembers its last focused card (see `CarouselRow`).
/// - The Menu button isn't overridden: on the root screen it must leave the app.
public struct HomeView: View {
  private let viewModel: HomeViewModel

  @FocusState private var isBannerFocused: Bool

  public init(viewModel: HomeViewModel) {
    self.viewModel = viewModel
  }

  public var body: some View {
    content
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(Palette.background)
      .task { await viewModel.load() }
  }

  @ViewBuilder
  private var content: some View {
    switch viewModel.state {
    case .idle, .loading:
      ProgressView()
    case .failed(let error):
      HomeErrorView(error: error) {
        Task { await viewModel.load() }
      }
    case .loaded(let feed):
      feedView(feed)
    }
  }

  private func feedView(_ feed: HomeFeed) -> some View {
    ScrollView(.vertical) {
      LazyVStack(alignment: .leading, spacing: Layout.rowSpacing) {
        FeaturedBanner(item: feed.featured) {
          Button("More Info") {
            viewModel.send(.select(feed.featured.id))
          }
          .focused($isBannerFocused)
          .accessibilityIdentifier("home.featured.moreInfo")
        }
        .focusSection()

        ForEach(feed.shelves) { shelf in
          CarouselRow(title: shelf.title, items: shelf.items) { item in
            MediaCard(item: item) {
              viewModel.send(.select(item.id))
            }
          }
          .accessibilityElement(children: .contain)
          .accessibilityIdentifier("home.shelf.\(shelf.id)")
        }
      }
      .padding(.bottom, Layout.screenVerticalInset)
    }
    // The banner bleeds to the screen edges; the banner text and the rows apply
    // the overscan-safe insets themselves (`Layout.screenHorizontalInset`), so
    // carousels can scroll all the way to the edge of the TV.
    .ignoresSafeArea(edges: [.horizontal, .top])
    .defaultFocus($isBannerFocused, true)
  }
}

private struct HomeErrorView: View {
  let error: RepositoryError
  let retry: () -> Void

  var body: some View {
    VStack(spacing: 32) {
      Text(message)
        .font(Typography.rowTitle)
        .foregroundStyle(Palette.primaryText)
        .multilineTextAlignment(.center)
      Button("Try Again", action: retry)
    }
    .frame(maxWidth: Layout.bannerTextMaxWidth)
  }

  private var message: String {
    switch error {
    case .unavailable: "Can't connect right now. Check your network and try again."
    default: "Something went wrong while loading. Please try again."
    }
  }
}

#Preview {
  HomeView(viewModel: HomeViewModel(repository: PreviewHomeRepository()))
}
#endif
