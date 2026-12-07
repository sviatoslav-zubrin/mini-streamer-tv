import Foundation

enum FixtureError: Error, Equatable {
  case missing(String)
  case noFixture(String)
}

/// Serves saved TMDB responses bundled in `Fixtures/`.
struct FixtureCatalogDataSource: CatalogDataSource {
  /// Fixtures exist for these genres only.
  private static let discoverFixtures = [28: "discover_movie_action"]

  /// The Data target's resource bundle holding `Fixtures/`.
  static let fixturesBundle = Bundle.module

  private let bundle: Bundle

  init(bundle: Bundle = fixturesBundle) {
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

  /// TMDB `search/multi` page size.
  static let searchPageSize = 20

  /// Simulated search: there's no saved search response, so this matches the
  /// query against the titles of every list fixture, ignoring case and accents
  /// ("shogun" finds "Shōgun"). Results are de-duplicated by kind and ID and
  /// paginated like TMDB. Real relevance ranking comes with the live client.
  func search(query: String, page: Int) async throws -> PagedResponseDTO<TrendingItemDTO> {
    let candidates: [TrendingItemDTO] =
      try await trending().results
      + popularMovies().results.map(TrendingItemDTO.movie)
      + topRatedTVShows().results.map(TrendingItemDTO.tvShow)
      + discoverMovies(genreID: 28).results.map(TrendingItemDTO.movie)

    var seen = Set<String>()
    let matches = candidates.filter { candidate in
      guard let (key, title) = candidate.searchKeyAndTitle,
        title.range(of: query, options: [.caseInsensitive, .diacriticInsensitive]) != nil
      else { return false }
      return seen.insert(key).inserted
    }

    let pageSize = Self.searchPageSize
    let totalPages = max(1, (matches.count + pageSize - 1) / pageSize)
    let start = (max(page, 1) - 1) * pageSize
    let results = start < matches.count ? Array(matches[start..<min(start + pageSize, matches.count)]) : []
    return PagedResponseDTO(page: page, results: results, totalPages: totalPages, totalResults: matches.count)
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

extension TrendingItemDTO {
  /// Identity (kind + ID) and display title; `nil` for entries search skips (people).
  fileprivate var searchKeyAndTitle: (String, String)? {
    switch self {
    case .movie(let movie): ("movie-\(movie.id)", movie.title)
    case .tvShow(let show): ("tv-\(show.id)", show.name)
    case .unsupported: nil
    }
  }
}
