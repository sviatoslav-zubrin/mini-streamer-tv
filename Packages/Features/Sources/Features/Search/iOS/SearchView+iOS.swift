#if os(iOS)
import DesignSystem
import Domain
import SwiftUI

/// Search screen for iPhone and iPad: the search field in the navigation bar and
/// a grid of results that fits as many columns as the width allows.
public struct SearchView: View {
  @Bindable private var viewModel: SearchViewModel
  private let onSelect: (MediaItem) -> Void

  @Environment(\.horizontalSizeClass) private var horizontalSizeClass

  public init(viewModel: SearchViewModel, onSelect: @escaping (MediaItem) -> Void) {
    self.viewModel = viewModel
    self.onSelect = onSelect
  }

  private var metrics: LayoutMetrics {
    .touch(LayoutSizeClass(horizontalSizeClass))
  }

  public var body: some View {
    ScrollView(.vertical) {
      content
        .frame(maxWidth: .infinity)
        .padding(.horizontal, metrics.screenHorizontalInset)
        .padding(.vertical, metrics.screenVerticalInset)
    }
    .scrollDismissesKeyboard(.immediately)
    .background(Palette.background)
    .navigationTitle("Search")
    // `.always` keeps the field visible instead of hidden until the user pulls down.
    .searchable(
      text: $viewModel.query,
      placement: .navigationBarDrawer(displayMode: .always),
      prompt: "Movies and shows"
    )
    .autocorrectionDisabled()
    .environment(\.layoutMetrics, metrics)
    // Restarts on every query change, cancelling the previous (debounced) search.
    .task(id: viewModel.query) { await viewModel.search() }
  }

  @ViewBuilder
  private var content: some View {
    switch viewModel.state {
    case .idle:
      message("Find movies and shows by title.")
    case .loading:
      ProgressView()
    case .noResults:
      message("No results for “\(viewModel.query)”.")
        .accessibilityIdentifier("search.noResults")
    case .failed:
      VStack(spacing: 16) {
        message("Search isn't available right now.")
        Button("Try Again") {
          Task { await viewModel.search() }
        }
        .buttonStyle(.bordered)
      }
    case .results(let items):
      resultsGrid(items)
    }
  }

  private func resultsGrid(_ items: [MediaItem]) -> some View {
    LazyVGrid(
      columns: [GridItem(.adaptive(minimum: metrics.posterSize.width), spacing: metrics.cardSpacing)],
      spacing: metrics.cardSpacing
    ) {
      ForEach(items) { item in
        MediaCard(item: item, identifierPrefix: "search.result") {
          viewModel.send(.select(item.id))
          onSelect(item)
        }
        .task { await viewModel.loadMoreIfNeeded(after: item) }
      }
    }
  }

  private func message(_ text: String) -> some View {
    Text(text)
      .font(Typography.rowTitle)
      .foregroundStyle(Palette.secondaryText)
      .multilineTextAlignment(.center)
      .padding(.top, metrics.rowSpacing)
  }
}

@MainActor
private func previewSearch() -> some View {
  let viewModel = SearchViewModel(repository: PreviewSearchRepository())
  viewModel.query = "a"
  return NavigationStack {
    SearchView(viewModel: viewModel, onSelect: { _ in })
  }
  .preferredColorScheme(.dark)
}

#Preview("Compact") {
  previewSearch()
    .environment(\.horizontalSizeClass, .compact)
}

#Preview("Regular", traits: .landscapeLeft) {
  previewSearch()
    .environment(\.horizontalSizeClass, .regular)
}
#endif
