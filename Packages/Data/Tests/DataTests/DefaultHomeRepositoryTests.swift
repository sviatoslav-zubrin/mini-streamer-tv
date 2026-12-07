import Domain
import Foundation
import Testing
@testable import Data

struct DefaultHomeRepositoryTests {
  @Test func buildsFeedFromFixtures() async throws {
    let repository = DefaultHomeRepository(dataSource: FixtureCatalogDataSource())

    let feed = try await repository.homeFeed()

    #expect(feed.shelves.map(\.id) == ["trending", "popular-movies", "top-rated-series", "genre-28"])
    #expect(feed.shelves.last?.kind == .genre(Genre(id: 28, name: "Action")))
    #expect(feed.shelves.last?.title == "Action")
    // The fixture's trending list has 10 entries, one of them a person.
    #expect(feed.shelves.first?.items.count == 9)
    #expect(feed.featured.title == "Dune: Part Two")
  }

  @Test func featuredPrefersFirstItemWithBackdrop() {
    let noBackdrop = MediaItem(id: MediaID(kind: .movie, value: 1), title: "A", overview: "")
    let withBackdrop = MediaItem(
      id: MediaID(kind: .movie, value: 2),
      title: "B",
      overview: "",
      backdrop: ImageAsset(path: "/b.jpg", kind: .backdrop)
    )

    let featured = DefaultHomeRepository.featuredItem(trending: [noBackdrop, withBackdrop], shelves: [])

    #expect(featured == withBackdrop)
  }

  @Test func emptyCatalogThrowsNotFound() async {
    let repository = DefaultHomeRepository(dataSource: StubCatalogDataSource(result: .empty))

    await #expect(throws: RepositoryError.notFound) {
      try await repository.homeFeed()
    }
  }

  @Test(arguments: [
    (StubError.decoding, RepositoryError.invalidData),
    (StubError.cancellation, RepositoryError.cancelled),
    (StubError.offline, RepositoryError.unavailable),
  ])
  func mapsDataSourceErrors(error: StubError, expected: RepositoryError) async {
    let repository = DefaultHomeRepository(dataSource: StubCatalogDataSource(result: .failure(error)))

    await #expect(throws: expected) {
      try await repository.homeFeed()
    }
  }
}

enum StubError: Sendable {
  case decoding
  case cancellation
  case offline

  var underlying: any Error {
    switch self {
    case .decoding:
      DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "stub"))
    case .cancellation:
      CancellationError()
    case .offline:
      URLError(.notConnectedToInternet)
    }
  }
}

/// Returns empty pages or fails every call.
struct StubCatalogDataSource: CatalogDataSource {
  enum Result: Sendable {
    case empty
    case failure(StubError)
  }

  let result: Result

  private func page<T>() throws -> PagedResponseDTO<T> {
    if case .failure(let error) = result { throw error.underlying }
    return PagedResponseDTO(page: 1, results: [], totalPages: 1, totalResults: 0)
  }

  func trending() async throws -> PagedResponseDTO<TrendingItemDTO> { try page() }
  func popularMovies() async throws -> PagedResponseDTO<MovieDTO> { try page() }
  func topRatedTVShows() async throws -> PagedResponseDTO<TVShowDTO> { try page() }
  func discoverMovies(genreID: Int) async throws -> PagedResponseDTO<MovieDTO> { try page() }

  func movieGenres() async throws -> GenreListDTO {
    if case .failure(let error) = result { throw error.underlying }
    return GenreListDTO(genres: [])
  }

  /// `.empty` behaves like a title that doesn't exist.
  func movieDetail(id: Int) async throws -> MovieDetailDTO {
    if case .failure(let error) = result { throw error.underlying }
    throw FixtureError.noFixture("movie \(id)")
  }

  func tvShowDetail(id: Int) async throws -> TVShowDetailDTO {
    if case .failure(let error) = result { throw error.underlying }
    throw FixtureError.noFixture("tv \(id)")
  }

  func search(query: String, page: Int) async throws -> PagedResponseDTO<TrendingItemDTO> {
    try self.page()
  }
}
