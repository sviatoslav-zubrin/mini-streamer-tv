import Foundation

/// A TV show as it appears in TMDB list responses. TMDB uses `name` and
/// `first_air_date` here where movies use `title` and `release_date`.
struct TVShowDTO: Decodable, Sendable, Equatable {
  let id: Int
  let name: String
  let overview: String?
  let posterPath: String?
  let backdropPath: String?
  /// `"YYYY-MM-DD"`, or `""` for shows without a known date.
  let firstAirDate: String?
  let voteAverage: Double?
  let genreIds: [Int]?
}
