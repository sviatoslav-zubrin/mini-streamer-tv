import Domain
import Foundation
import Observation

/// Drives the Search screen: debounced querying, paging and selection.
/// Platform-agnostic: the search field, keyboard and focus live in the views.
@Observable @MainActor
public final class SearchViewModel {
  public enum State: Equatable {
    /// No query yet (or a blank one).
    case idle
    case loading
    case results([MediaItem])
    case noResults
    case failed(RepositoryError)
  }

  public enum Intent: Equatable {
    case select(MediaID)
  }

  /// Bound to the search field.
  public var query = ""
  public private(set) var state: State = .idle
  public private(set) var lastSelectedItemID: MediaID?

  private let repository: any SearchRepository
  private let debounce: Duration

  /// The query the current `state` belongs to, and paging for it.
  private var searchedQuery: String?
  private var currentPage = 0
  private var totalPages = 0
  private var isLoadingMore = false

  /// - Parameter debounce: How long typing must pause before searching, so each
  ///   keystroke on the on-screen keyboard doesn't trigger a request.
  public init(repository: any SearchRepository, debounce: Duration = .milliseconds(300)) {
    self.repository = repository
    self.debounce = debounce
  }

  public var hasMore: Bool { currentPage < totalPages }

  /// Searches for the current `query`. Call from `.task(id: query)`: typing
  /// cancels the previous call, so only the latest query's results are shown.
  public func search() async {
    let query = query.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !query.isEmpty else {
      reset()
      return
    }
    // Coming back from Detail re-runs the view's task; keep existing results
    // (and the user's place in them) instead of searching again.
    if query == searchedQuery, state != .loading, !isFailed {
      return
    }

    do {
      try await Task.sleep(for: debounce)
    } catch {
      return  // Cancelled: a newer query replaced this one.
    }

    state = .loading
    do {
      let page = try await repository.search(query: query, page: 1)
      guard !Task.isCancelled else { return }
      searchedQuery = query
      currentPage = page.page
      totalPages = page.totalPages
      state = page.items.isEmpty ? .noResults : .results(page.items)
    } catch .cancelled {
      return
    } catch {
      searchedQuery = query
      state = .failed(error)
    }
  }

  /// Loads the next page when `item` is the last result shown.
  public func loadMoreIfNeeded(after item: MediaItem) async {
    guard case .results(let items) = state, item.id == items.last?.id,
      hasMore, !isLoadingMore, let query = searchedQuery
    else { return }

    isLoadingMore = true
    defer { isLoadingMore = false }
    do {
      let page = try await repository.search(query: query, page: currentPage + 1)
      // Ignore the page if the query changed while it was loading.
      guard query == searchedQuery, case .results(let current) = state else { return }
      let known = Set(current.map(\.id))
      currentPage = page.page
      totalPages = page.totalPages
      state = .results(current + page.items.filter { !known.contains($0.id) })
    } catch {
      // Keep the results already shown; scrolling to the end again retries.
    }
  }

  public func send(_ intent: Intent) {
    switch intent {
    case .select(let id):
      lastSelectedItemID = id
    }
  }

  private var isFailed: Bool {
    if case .failed = state { true } else { false }
  }

  private func reset() {
    state = .idle
    searchedQuery = nil
    currentPage = 0
    totalPages = 0
  }
}
