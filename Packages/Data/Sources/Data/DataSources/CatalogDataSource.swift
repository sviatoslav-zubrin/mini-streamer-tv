import Foundation

/// Raw TMDB catalog responses. Repositories depend on this seam so the fixture
/// source can be swapped for a live TMDB client without touching them.
protocol CatalogDataSource: Sendable {
  func trending() async throws -> PagedResponseDTO<TrendingItemDTO>
  func popularMovies() async throws -> PagedResponseDTO<MovieDTO>
  func topRatedTVShows() async throws -> PagedResponseDTO<TVShowDTO>
  func discoverMovies(genreID: Int) async throws -> PagedResponseDTO<MovieDTO>
  func movieGenres() async throws -> GenreListDTO
  func movieDetail(id: Int) async throws -> MovieDetailDTO
  func tvShowDetail(id: Int) async throws -> TVShowDetailDTO
  /// Movies and shows matching `query`, like TMDB's `search/multi`. Pages are 1-based.
  func search(query: String, page: Int) async throws -> PagedResponseDTO<TrendingItemDTO>
}
