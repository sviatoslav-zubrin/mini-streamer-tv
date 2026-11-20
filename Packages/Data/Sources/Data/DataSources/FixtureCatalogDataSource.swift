import Foundation

enum FixtureError: Error, Equatable {
  case missing(String)
  case noFixture(String)
}

/// Serves saved TMDB responses bundled in `Fixtures/`.
struct FixtureCatalogDataSource: CatalogDataSource {
  /// Fixtures exist for these genres only.
  private static let discoverFixtures = [28: "discover_movie_action"]

  private let bundle: Bundle

  init(bundle: Bundle = .module) {
    self.bundle = bundle
  }

  func trending() async throws -> PagedResponseDTO<TrendingItemDTO> {
    try load("trending_all_week")
  }

  func popularMovies() async throws -> PagedResponseDTO<MovieDTO> {
    try load("movie_popular")
  }

  func topRatedTVShows() async throws -> PagedResponseDTO<TVShowDTO> {
    try load("tv_top_rated")
  }

  func discoverMovies(genreID: Int) async throws -> PagedResponseDTO<MovieDTO> {
    guard let name = Self.discoverFixtures[genreID] else {
      throw FixtureError.noFixture("discover genre \(genreID)")
    }
    return try load(name)
  }

  func movieGenres() async throws -> GenreListDTO {
    try load("genre_movie_list")
  }

  private func load<T: Decodable>(_ name: String) throws -> T {
    guard let url = bundle.url(forResource: name, withExtension: "json") else {
      throw FixtureError.missing(name)
    }
    return try JSONDecoder.tmdb().decode(T.self, from: Data(contentsOf: url))
  }
}
