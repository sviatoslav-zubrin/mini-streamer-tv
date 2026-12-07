import Domain
import Foundation
import Testing
@testable import Features

@MainActor
struct SearchViewModelTests {
  private func item(_ id: Int) -> MediaItem {
    MediaItem(id: MediaID(kind: .movie, value: id), title: "Movie \(id)", overview: "")
  }

  private func makeViewModel(
    _ repository: FakeSearchRepository,
    debounce: Duration = .zero
  ) -> SearchViewModel {
    SearchViewModel(repository: repository, debounce: debounce)
  }

  @Test func blankQueryIsIdleAndDoesNotSearch() async {
    let repository = FakeSearchRepository(pages: [[item(1)]])
    let viewModel = makeViewModel(repository)

    viewModel.query = "   "
    await viewModel.search()

    #expect(viewModel.state == .idle)
    #expect(await repository.requests.isEmpty)
  }

  @Test func searchShowsResults() async {
    let repository = FakeSearchRepository(pages: [[item(1), item(2)]])
    let viewModel = makeViewModel(repository)

    viewModel.query = " dune "
    await viewModel.search()

    #expect(viewModel.state == .results([item(1), item(2)]))
    #expect(await repository.requests == [FakeSearchRepository.Request(query: "dune", page: 1)])
  }

  @Test func emptyResultIsNoResults() async {
    let viewModel = makeViewModel(FakeSearchRepository(pages: [[]]))

    viewModel.query = "zzz"
    await viewModel.search()

    #expect(viewModel.state == .noResults)
  }

  @Test func failureIsReportedAndRetryable() async {
    let repository = FakeSearchRepository(pages: [[item(1)]], error: .unavailable)
    let viewModel = makeViewModel(repository)
    viewModel.query = "dune"
    await viewModel.search()
    #expect(viewModel.state == .failed(.unavailable))

    await repository.setError(nil)
    await viewModel.search()

    #expect(viewModel.state == .results([item(1)]))
  }

  @Test func searchingSameQueryAgainKeepsResults() async {
    let repository = FakeSearchRepository(pages: [[item(1)]])
    let viewModel = makeViewModel(repository)
    viewModel.query = "dune"
    await viewModel.search()

    await viewModel.search()

    #expect(await repository.requests.count == 1)
  }

  @Test func cancelledDuringDebounceDoesNotSearch() async {
    let repository = FakeSearchRepository(pages: [[item(1)]])
    let viewModel = makeViewModel(repository, debounce: .seconds(5))
    viewModel.query = "dune"

    let task = Task { await viewModel.search() }
    task.cancel()
    await task.value

    #expect(await repository.requests.isEmpty)
    #expect(viewModel.state == .idle)
  }

  @Test func clearingQueryReturnsToIdle() async {
    let viewModel = makeViewModel(FakeSearchRepository(pages: [[item(1)]]))
    viewModel.query = "dune"
    await viewModel.search()

    viewModel.query = ""
    await viewModel.search()

    #expect(viewModel.state == .idle)
  }

  @Test func loadsNextPageAfterLastItem() async {
    let repository = FakeSearchRepository(pages: [[item(1), item(2)], [item(2), item(3)]])
    let viewModel = makeViewModel(repository)
    viewModel.query = "movie"
    await viewModel.search()
    #expect(viewModel.hasMore)

    // Not the last item: nothing happens.
    await viewModel.loadMoreIfNeeded(after: item(1))
    #expect(await repository.requests.count == 1)

    await viewModel.loadMoreIfNeeded(after: item(2))

    // Duplicates across pages are dropped.
    #expect(viewModel.state == .results([item(1), item(2), item(3)]))
    #expect(!viewModel.hasMore)
    #expect(await repository.requests.last == FakeSearchRepository.Request(query: "movie", page: 2))
  }

  @Test func selectRemembersItem() {
    let viewModel = makeViewModel(FakeSearchRepository(pages: []))

    viewModel.send(.select(item(7).id))

    #expect(viewModel.lastSelectedItemID == item(7).id)
  }
}

/// Hand-written fake: serves fixed pages (1-based) and records requests.
actor FakeSearchRepository: SearchRepository {
  struct Request: Equatable, Sendable {
    let query: String
    let page: Int
  }

  private let pages: [[MediaItem]]
  private var error: RepositoryError?
  private(set) var requests: [Request] = []

  init(pages: [[MediaItem]], error: RepositoryError? = nil) {
    self.pages = pages
    self.error = error
  }

  func setError(_ error: RepositoryError?) {
    self.error = error
  }

  func search(query: String, page: Int) async throws(RepositoryError) -> Page<MediaItem> {
    requests.append(Request(query: query, page: page))
    if let error { throw error }
    let items = pages.indices.contains(page - 1) ? pages[page - 1] : []
    return Page(items: items, page: page, totalPages: pages.count)
  }
}
