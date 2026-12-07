import Domain
import Foundation
import Testing
@testable import Data

struct FixtureSearchTests {
  private let dataSource = FixtureCatalogDataSource()

  private func titles(_ query: String, page: Int = 1) async throws -> [String] {
    try await DefaultSearchRepository(dataSource: dataSource)
      .search(query: query, page: page)
      .items
      .map(\.title)
  }

  @Test func matchesCaseAndAccentInsensitively() async throws {
    #expect(try await titles("shogun") == ["Shōgun"])
    #expect(try await titles("DUNE").sorted() == ["Dune", "Dune: Part Two"])
  }

  @Test func titleInSeveralFixturesIsReturnedOnce() async throws {
    // "the" matches titles across several fixture lists; every result must be unique.
    let results = try await DefaultSearchRepository(dataSource: dataSource).search(query: "the", page: 1)
    #expect(Set(results.items.map(\.id)).count == results.items.count)
  }

  @Test func includesMoviesAndSeries() async throws {
    let results = try await DefaultSearchRepository(dataSource: dataSource).search(query: "the", page: 1)
    #expect(results.items.contains { $0.id.kind == .movie })
    #expect(results.items.contains { $0.id.kind == .series })
  }

  @Test func noMatchesReturnsEmptySinglePage() async throws {
    let page = try await DefaultSearchRepository(dataSource: dataSource).search(query: "zzzz", page: 1)
    #expect(page.items.isEmpty)
    #expect(page.totalPages == 1)
    #expect(!page.hasNextPage)
  }

  @Test func paginatesInPagesOfTwenty() async throws {
    // "e" appears in most of the ~39 fixture titles, so it spans two pages.
    let first = try await dataSource.search(query: "e", page: 1)
    #expect(first.results.count == FixtureCatalogDataSource.searchPageSize)
    #expect(first.totalPages >= 2)

    let second = try await dataSource.search(query: "e", page: 2)
    #expect(second.page == 2)
    let firstIDs = Set(first.results.compactMap { $0.toDomain()?.id })
    let secondIDs = Set(second.results.compactMap { $0.toDomain()?.id })
    #expect(firstIDs.isDisjoint(with: secondIDs))
  }

  @Test func pageBeyondResultsIsEmpty() async throws {
    let page = try await dataSource.search(query: "dune", page: 5)
    #expect(page.results.isEmpty)
  }
}

struct DefaultSearchRepositoryTests {
  @Test(arguments: ["", "   ", "\n"])
  func blankQueryReturnsEmptyPageWithoutSearching(query: String) async throws {
    // A failing data source proves the repository doesn't call it.
    let repository = DefaultSearchRepository(dataSource: StubCatalogDataSource(result: .failure(.offline)))

    let page = try await repository.search(query: query, page: 1)

    #expect(page.items.isEmpty)
    #expect(page.totalPages == 0)
  }

  @Test(arguments: [
    (StubError.decoding, RepositoryError.invalidData),
    (StubError.cancellation, RepositoryError.cancelled),
    (StubError.offline, RepositoryError.unavailable),
  ])
  func mapsDataSourceErrors(error: StubError, expected: RepositoryError) async {
    let repository = DefaultSearchRepository(dataSource: StubCatalogDataSource(result: .failure(error)))

    await #expect(throws: expected) {
      try await repository.search(query: "dune", page: 1)
    }
  }
}
