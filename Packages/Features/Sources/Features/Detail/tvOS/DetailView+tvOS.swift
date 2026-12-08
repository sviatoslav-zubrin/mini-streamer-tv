#if os(tvOS)
import DesignSystem
import Domain
import SwiftUI

/// Detail screen for tvOS: header with Play/Resume and My List, cast row below.
///
/// Focus behavior:
/// - Play gets default focus, so pressing Select right away starts (or resumes) playback.
/// - The header and the cast row are focus sections; down from the buttons reaches the cast.
/// - The Menu button isn't overridden: `NavigationStack` pops back to the previous screen.
public struct DetailView: View {
  /// `@State` so the view keeps the same ViewModel when the navigation
  /// destination closure runs again and passes in a fresh one.
  @State private var viewModel: DetailViewModel
  private let onPlay: (_ startPosition: TimeInterval) -> Void

  @Environment(\.libraryRevision) private var libraryRevision
  @Environment(\.layoutMetrics) private var metrics
  @FocusState private var isPlayFocused: Bool

  /// - Parameter onPlay: Called with the position to start from (the resume
  ///   position, or 0). The app decides how to play.
  public init(viewModel: DetailViewModel, onPlay: @escaping (_ startPosition: TimeInterval) -> Void) {
    _viewModel = State(initialValue: viewModel)
    self.onPlay = onPlay
  }

  public var body: some View {
    ScrollView(.vertical) {
      VStack(alignment: .leading, spacing: metrics.detailSectionSpacing) {
        DetailHeader(item: viewModel.item, metadata: viewModel.metadata, tagline: viewModel.tagline) {
          actions
        }
        .focusSection()

        if !viewModel.cast.isEmpty {
          CarouselRow(title: "Cast", items: viewModel.cast) { member in
            CastCard(member: member)
          }
          .accessibilityElement(children: .contain)
          .accessibilityIdentifier("detail.cast")
        }
      }
      .padding(.bottom, metrics.screenVerticalInset)
    }
    // Same edge-to-edge layout as Home: backdrop bleeds, content applies safe insets.
    .ignoresSafeArea(edges: [.horizontal, .top])
    .background(Palette.background)
    .defaultFocus($isPlayFocused, true)
    .task { await viewModel.load() }
    // Runs on appear and whenever the app reports a library change (player closed).
    .task(id: libraryRevision) { await viewModel.refreshLibraryState() }
  }

  private var actions: some View {
    VStack(alignment: .leading, spacing: 16) {
      HStack(spacing: metrics.detailButtonSpacing) {
        Button {
          onPlay(viewModel.resumePosition ?? 0)
        } label: {
          Label(viewModel.canResume ? "Resume" : "Play", systemImage: "play.fill")
        }
        .focused($isPlayFocused)
        .accessibilityIdentifier("detail.play")

        Button {
          Task { await viewModel.toggleMyList() }
        } label: {
          Label(
            viewModel.isInMyList ? "In My List" : "My List",
            systemImage: viewModel.isInMyList ? "checkmark" : "plus"
          )
        }
        .accessibilityIdentifier("detail.myList")

        if viewModel.isLoading {
          ProgressView()
        }
      }

      if viewModel.loadError != nil {
        Text("Couldn't load more details.")
          .font(Typography.detailMetadata)
          .foregroundStyle(Palette.secondaryText)
          .accessibilityIdentifier("detail.loadError")
      }
    }
  }
}

#Preview("Loaded") {
  let library = PreviewLibrary()
  DetailView(
    viewModel: DetailViewModel(
      item: MediaDetail.sample.item,
      repository: PreviewMediaDetailRepository(),
      myList: library,
      watchProgress: library,
      profileID: UUID()
    ),
    onPlay: { _ in }
  )
}

#Preview("Summary only") {
  let library = PreviewLibrary()
  DetailView(
    viewModel: DetailViewModel(
      item: HomeFeed.sample.shelves[0].items[1],
      repository: PreviewMediaDetailRepository(),
      myList: library,
      watchProgress: library,
      profileID: UUID()
    ),
    onPlay: { _ in }
  )
}
#endif
