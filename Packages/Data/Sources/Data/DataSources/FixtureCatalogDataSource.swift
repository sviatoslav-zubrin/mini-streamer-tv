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

  /// Fixtures exist for a handful of titles; others throw `noFixture`.
  func movieDetail(id: Int) async throws -> MovieDetailDTO {
    try loadIfPresent("movie_detail_\(id)")
  }

  func tvShowDetail(id: Int) async throws -> TVShowDetailDTO {
    try loadIfPresent("tv_detail_\(id)")
  }

  /// Like `load`, but a missing file means "no such title" rather than a broken bundle.
  private func loadIfPresent<T: Decodable>(_ name: String) throws -> T {
    guard bundle.url(forResource: name, withExtension: "json") != nil else {
      throw FixtureError.noFixture(name)
    }
    return try load(name)
  }

  private func load<T: Decodable>(_ name: String) throws -> T {
    guard let url = bundle.url(forResource: name, withExtension: "json") else {
      throw FixtureError.missing(name)
    }
    return try JSONDecoder.tmdb().decode(T.self, from: Data(contentsOf: url))
  }
}
