#if os(iOS)
import DesignSystem
import Domain
import SwiftUI

/// Detail screen for iPhone and iPad: summary with Play/Resume and My List, cast below.
///
/// - Compact: the summary sits over a full-width backdrop, buttons stacked.
/// - Regular: summary and backdrop side by side, buttons in a row.
public struct DetailView: View {
  /// `@State` so the view keeps the same ViewModel when the navigation
  /// destination closure runs again and passes in a fresh one.
  @State private var viewModel: DetailViewModel
  private let onPlay: (_ startPosition: TimeInterval) -> Void

  @Environment(\.libraryRevision) private var libraryRevision
  @Environment(\.horizontalSizeClass) private var horizontalSizeClass
  @Environment(\.verticalSizeClass) private var verticalSizeClass

  /// - Parameter onPlay: Called with the position to start from (the resume
  ///   position, or 0). The app decides how to play.
  public init(viewModel: DetailViewModel, onPlay: @escaping (_ startPosition: TimeInterval) -> Void) {
    _viewModel = State(initialValue: viewModel)
    self.onPlay = onPlay
  }

  private var sizeClass: LayoutSizeClass {
    LayoutSizeClass(horizontalSizeClass)
  }

  private var metrics: LayoutMetrics {
    .touch(sizeClass, isShort: verticalSizeClass == .compact)
  }

  public var body: some View {
    ScrollView(.vertical) {
      VStack(alignment: .leading, spacing: metrics.detailSectionSpacing) {
        switch sizeClass {
        case .compact: compactHeader
        case .regular: regularHeader
        }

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
    // Compact: the backdrop bleeds under the navigation bar.
    .ignoresSafeArea(edges: sizeClass == .compact ? .top : [])
    .background(Palette.background)
    .navigationBarTitleDisplayMode(.inline)
    .environment(\.layoutMetrics, metrics)
    .task { await viewModel.load() }
    // Runs on appear and whenever the app reports a library change (player closed).
    .task(id: libraryRevision) { await viewModel.refreshLibraryState() }
  }

  private var compactHeader: some View {
    DetailHeader(
      item: viewModel.item,
      metadata: viewModel.metadata,
      tagline: viewModel.tagline,
      overviewLineLimit: nil,
      // Status bar plus navigation bar: a long summary must not slide under Back.
      minTopSpace: 110
    ) {
      VStack(alignment: .leading, spacing: metrics.detailButtonSpacing) {
        playButton
        myListButton
        status
      }
    }
  }

  private var regularHeader: some View {
    HStack(alignment: .top, spacing: metrics.screenHorizontalInset) {
      DetailSummary(
        item: viewModel.item,
        metadata: viewModel.metadata,
        tagline: viewModel.tagline,
        overviewLineLimit: nil
      ) {
        VStack(alignment: .leading, spacing: metrics.detailButtonSpacing) {
          HStack(spacing: metrics.detailButtonSpacing) {
            playButton
            myListButton
          }
          // Both buttons stretch to fill; keep them from spanning the column.
          .frame(maxWidth: 420)
          status
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)

      BackdropView(asset: viewModel.item.backdrop, showsScrim: false)
        .aspectRatio(16 / 9, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: Layout.cardCornerRadius, style: .continuous))
        .frame(maxWidth: .infinity)
    }
    .padding(.horizontal, metrics.screenHorizontalInset)
    .padding(.top, metrics.screenVerticalInset)
  }

  private var playButton: some View {
    Button {
      onPlay(viewModel.resumePosition ?? 0)
    } label: {
      Label(viewModel.canResume ? "Resume" : "Play", systemImage: "play.fill")
        .frame(maxWidth: .infinity)
    }
    .buttonStyle(.borderedProminent)
    .controlSize(.large)
    .accessibilityIdentifier("detail.play")
  }

  private var myListButton: some View {
    Button {
      Task { await viewModel.toggleMyList() }
    } label: {
      Label(
        viewModel.isInMyList ? "In My List" : "My List",
        systemImage: viewModel.isInMyList ? "checkmark" : "plus"
      )
      .frame(maxWidth: .infinity)
    }
    .buttonStyle(.bordered)
    .controlSize(.large)
    .accessibilityIdentifier("detail.myList")
  }

  /// Loading spinner or error for the extra details.
  @ViewBuilder
  private var status: some View {
    if viewModel.isLoading {
      ProgressView()
    }
    if viewModel.loadError != nil {
      Text("Couldn't load more details.")
        .font(Typography.detailMetadata)
        .foregroundStyle(Palette.secondaryText)
        .accessibilityIdentifier("detail.loadError")
    }
  }
}

@MainActor
private func previewDetail() -> some View {
  let library = PreviewLibrary()
  return DetailView(
    viewModel: DetailViewModel(
      item: MediaDetail.sample.item,
      repository: PreviewMediaDetailRepository(),
      myList: library,
      watchProgress: library,
      profileID: UUID()
    ),
    onPlay: { _ in }
  )
  .preferredColorScheme(.dark)
}

#Preview("Compact") {
  NavigationStack { previewDetail() }
    .environment(\.horizontalSizeClass, .compact)
}

#Preview("Regular", traits: .landscapeLeft) {
  NavigationStack { previewDetail() }
    .environment(\.horizontalSizeClass, .regular)
}
#endif
