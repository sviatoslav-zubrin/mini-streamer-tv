#if os(tvOS)
import DesignSystem
import Domain
import SwiftUI

/// Search screen for tvOS: the system search field and keyboard on top, a grid
/// of results below.
///
/// On tvOS, `.searchable` places the field inline above the content together
/// with the on-screen keyboard; swiping down from the keyboard moves focus into
/// the results grid, and up from the first row returns to the keyboard.
public struct SearchView: View {
  @Bindable private var viewModel: SearchViewModel
  private let onSelect: (MediaItem) -> Void
  @Environment(\.layoutMetrics) private var metrics

  public init(viewModel: SearchViewModel, onSelect: @escaping (MediaItem) -> Void) {
    self.viewModel = viewModel
    self.onSelect = onSelect
  }

  public var body: some View {
    ScrollView(.vertical) {
      content
        .frame(maxWidth: .infinity)
        .padding(.horizontal, metrics.screenHorizontalInset)
        .padding(.vertical, metrics.focusOverflow)
    }
    .scrollClipDisabled()
    .searchable(text: $viewModel.query, prompt: "Movies and shows")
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
      VStack(spacing: 32) {
        message("Search isn't available right now.")
        Button("Try Again") {
          Task { await viewModel.search() }
        }
      }
    case .results(let items):
      resultsGrid(items)
    }
  }

  private func resultsGrid(_ items: [MediaItem]) -> some View {
    LazyVGrid(
      columns: [GridItem(.adaptive(minimum: metrics.posterSize.width), spacing: metrics.cardSpacing)],
      spacing: metrics.rowSpacing
    ) {
      ForEach(items) { item in
        MediaCard(item: item, identifierPrefix: "search.result") {
          viewModel.send(.select(item.id))
          onSelect(item)
        }
        .task { await viewModel.loadMoreIfNeeded(after: item) }
      }
    }
    .focusSection()
  }

  private func message(_ text: String) -> some View {
    Text(text)
      .font(Typography.rowTitle)
      .foregroundStyle(Palette.secondaryText)
      .multilineTextAlignment(.center)
      .padding(.top, metrics.rowSpacing)
  }
}

#Preview {
  NavigationStack {
    SearchView(viewModel: SearchViewModel(repository: PreviewSearchRepository()), onSelect: { _ in })
  }
}
#endif
