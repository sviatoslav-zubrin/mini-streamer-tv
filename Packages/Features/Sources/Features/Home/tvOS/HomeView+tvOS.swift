#if os(tvOS)
import DesignSystem
import Domain
import SwiftUI

/// Home screen for tvOS: featured banner on top, carousels below.
///
/// Focus behavior:
/// - On launch, focus starts on the banner's "More Info" button, not the tab bar
///   (see `setInitialFocus()`).
/// - The banner and every row are focus sections, so up/down always moves
///   between them, even when nothing is directly above/below the focused card.
/// - Each `CarouselRow` remembers its last focused card (see `CarouselRow`).
/// - Returning from Detail puts focus back on the selected card or banner button
///   (see `restoreFocus()`).
/// - The Menu button isn't overridden: on the root screen it must leave the app.
public struct HomeView: View {
  /// Where the last selection came from. The ViewModel keeps *which* title was
  /// selected (domain state); *where on screen* it was is view state and lives here.
  private enum SelectionSource: Equatable {
    case banner
    case shelf(Shelf.ID)
  }

  private let viewModel: HomeViewModel
  private let onSelect: (MediaItem) -> Void

  @FocusState private var isBannerFocused: Bool
  @State private var selectionSource: SelectionSource?
  /// One-shot focus requests per shelf; each `CarouselRow` clears its entry once applied.
  @State private var focusRequests: [Shelf.ID: MediaID] = [:]
  @State private var didSetInitialFocus = false

  /// - Parameter onSelect: Called when the user picks a title. The app's navigation
  ///   shell decides what happens (push Detail); Home only reports the intent.
  public init(viewModel: HomeViewModel, onSelect: @escaping (MediaItem) -> Void) {
    self.viewModel = viewModel
    self.onSelect = onSelect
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
            select(feed.featured, from: .banner)
          }
          .focused($isBannerFocused)
          .accessibilityIdentifier("home.featured.moreInfo")
        }
        .focusSection()

        ForEach(feed.shelves) { shelf in
          CarouselRow(title: shelf.title, items: shelf.items, focusRequest: focusRequest(for: shelf.id)) { item in
            MediaCard(item: item) {
              select(item, from: .shelf(shelf.id))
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
    // Fires on first appearance and again when Detail is popped or the tab is re-selected.
    .onAppear {
      if didSetInitialFocus {
        restoreFocus()
      } else {
        setInitialFocus()
      }
    }
  }

  /// Inside a `TabView`, tvOS gives initial focus to the tab bar and
  /// `defaultFocus` alone doesn't move it. Like the Apple TV app, start in the
  /// content instead: focus the banner once, when the feed first appears.
  private func setInitialFocus() {
    didSetInitialFocus = true
    isBannerFocused = true
  }

  private func select(_ item: MediaItem, from source: SelectionSource) {
    selectionSource = source
    viewModel.send(.select(item.id))
    onSelect(item)
  }

  /// Puts focus back where the user was before opening Detail.
  ///
  /// tvOS often restores focus after a navigation pop by itself, but not reliably:
  /// it fails if Home's views were rebuilt or the card was a lazy cell that got
  /// unloaded. Driving it from the last selection makes it deterministic.
  ///
  /// Verified on the tvOS simulator: for a plain Detail push/pop the system's own
  /// restoration already lands on the right card, so the UI tests pass with or
  /// without this. It's kept as a safety net for the rebuilt-view cases above.
  private func restoreFocus() {
    guard let itemID = viewModel.lastSelectedItemID, let selectionSource else { return }
    switch selectionSource {
    case .banner:
      isBannerFocused = true
    case .shelf(let shelfID):
      focusRequests[shelfID] = itemID
    }
  }

  private func focusRequest(for shelfID: Shelf.ID) -> Binding<MediaID?> {
    Binding(
      get: { focusRequests[shelfID] },
      set: { focusRequests[shelfID] = $0 }
    )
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
  HomeView(viewModel: HomeViewModel(repository: PreviewHomeRepository()), onSelect: { _ in })
}
#endif
