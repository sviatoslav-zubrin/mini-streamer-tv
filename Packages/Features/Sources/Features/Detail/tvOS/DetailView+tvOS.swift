#if os(tvOS)
import DesignSystem
import Domain
import SwiftUI

/// Detail screen for tvOS: header with Play, cast row below.
///
/// Focus behavior:
/// - Play gets default focus, so pressing Select right away starts playback.
/// - The header and the cast row are focus sections; down from Play reaches the cast.
/// - The Menu button isn't overridden: `NavigationStack` pops back to the previous screen.
public struct DetailView: View {
  /// `@State` so the view keeps the same ViewModel when the navigation
  /// destination closure runs again and passes in a fresh one.
  @State private var viewModel: DetailViewModel
  private let onPlay: () -> Void

  @FocusState private var isPlayFocused: Bool

  public init(viewModel: DetailViewModel, onPlay: @escaping () -> Void) {
    _viewModel = State(initialValue: viewModel)
    self.onPlay = onPlay
  }

  public var body: some View {
    ScrollView(.vertical) {
      VStack(alignment: .leading, spacing: Layout.detailSectionSpacing) {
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
      .padding(.bottom, Layout.screenVerticalInset)
    }
    // Same edge-to-edge layout as Home: backdrop bleeds, content applies safe insets.
    .ignoresSafeArea(edges: [.horizontal, .top])
    .background(Palette.background)
    .defaultFocus($isPlayFocused, true)
    .task { await viewModel.load() }
  }

  private var actions: some View {
    VStack(alignment: .leading, spacing: 16) {
      HStack(spacing: Layout.detailButtonSpacing) {
        Button(action: onPlay) {
          Label("Play", systemImage: "play.fill")
        }
        .focused($isPlayFocused)
        .accessibilityIdentifier("detail.play")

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
  DetailView(
    viewModel: DetailViewModel(item: MediaDetail.sample.item, repository: PreviewMediaDetailRepository()),
    onPlay: {}
  )
}

#Preview("Summary only") {
  DetailView(
    viewModel: DetailViewModel(item: HomeFeed.sample.shelves[0].items[1], repository: PreviewMediaDetailRepository()),
    onPlay: {}
  )
}
#endif
