#if os(iOS)
import DesignSystem
import Domain
import SwiftUI

/// Home screen for iPhone and iPad: featured banner on top, horizontally
/// scrolling rows below. Pull down to reload Continue Watching and My List.
public struct HomeView: View {
  private let viewModel: HomeViewModel
  private let onSelect: (MediaItem) -> Void

  @Environment(\.libraryRevision) private var libraryRevision
  @Environment(\.horizontalSizeClass) private var horizontalSizeClass
  @Environment(\.verticalSizeClass) private var verticalSizeClass

  /// - Parameter onSelect: Called when the user picks a title. The app's navigation
  ///   shell decides what happens (push Detail); Home only reports the intent.
  public init(viewModel: HomeViewModel, onSelect: @escaping (MediaItem) -> Void) {
    self.viewModel = viewModel
    self.onSelect = onSelect
  }

  private var metrics: LayoutMetrics {
    .touch(LayoutSizeClass(horizontalSizeClass), isShort: verticalSizeClass == .compact)
  }

  public var body: some View {
    content
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(Palette.background)
      // The banner is the screen's header; Detail brings its own bar with Back.
      .toolbar(.hidden, for: .navigationBar)
      .environment(\.layoutMetrics, metrics)
      .task { await viewModel.load() }
      // Runs on every appearance (e.g. back from Detail) and when the app reports
      // a library change, so Continue Watching / My List stay current.
      .task(id: libraryRevision) { await viewModel.refreshPersonalRows() }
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
      .padding(.horizontal, metrics.screenHorizontalInset)
    case .loaded(let feed):
      feedView(feed)
    }
  }

  private func feedView(_ feed: HomeFeed) -> some View {
    ScrollView(.vertical) {
      LazyVStack(alignment: .leading, spacing: metrics.rowSpacing) {
        FeaturedBanner(item: feed.featured) {
          Button("More Info") {
            select(feed.featured)
          }
          .buttonStyle(.borderedProminent)
          .controlSize(.large)
          .accessibilityIdentifier("home.featured.moreInfo")
        }

        // Hidden when empty, so a fresh profile sees the plain catalog.
        if !viewModel.continueWatching.isEmpty {
          row(id: "continue-watching", title: "Continue Watching", items: viewModel.continueWatching) { entry in
            MediaCard(item: entry.item, progress: entry.progress.fraction) {
              select(entry.item)
            }
          }
        }

        if !viewModel.myList.isEmpty {
          row(id: "my-list", title: "My List", items: viewModel.myList, card: card)
        }

        ForEach(feed.shelves) { shelf in
          row(id: shelf.id, title: shelf.title, items: shelf.items, card: card)
        }
      }
      .padding(.bottom, metrics.screenVerticalInset)
    }
    .refreshable { await viewModel.refreshPersonalRows() }
    // The banner bleeds under the status bar. Sides keep their safe area, so in
    // landscape nothing hides behind the camera housing.
    .ignoresSafeArea(edges: .top)
  }

  private func row<Item: Identifiable, Card: View>(
    id: String,
    title: String,
    items: [Item],
    card: @escaping (Item) -> Card
  ) -> some View {
    CarouselRow(title: title, items: items, card: card)
      .accessibilityElement(children: .contain)
      .accessibilityIdentifier("home.shelf.\(id)")
  }

  private func card(for item: MediaItem) -> some View {
    MediaCard(item: item) {
      select(item)
    }
  }

  private func select(_ item: MediaItem) {
    viewModel.send(.select(item.id))
    onSelect(item)
  }
}

@MainActor
private func previewHome() -> some View {
  let shows = HomeFeed.sample.shelves[2].items
  let profileID = UUID()
  let library = PreviewLibrary(
    list: Array(shows.prefix(3)),
    progress: [
      ContinueWatchingEntry(
        item: shows[3],
        progress: WatchProgress(mediaID: shows[3].id, profileID: profileID, position: 1200, duration: 3000, updatedAt: .now)
      )
    ]
  )
  return HomeView(
    viewModel: HomeViewModel(
      repository: PreviewHomeRepository(),
      myList: library,
      watchProgress: library,
      profileID: profileID
    ),
    onSelect: { _ in }
  )
  .preferredColorScheme(.dark)
}

#Preview("Compact") {
  NavigationStack { previewHome() }
    .environment(\.horizontalSizeClass, .compact)
}

#Preview("Regular", traits: .landscapeLeft) {
  NavigationStack { previewHome() }
    .environment(\.horizontalSizeClass, .regular)
}
#endif
