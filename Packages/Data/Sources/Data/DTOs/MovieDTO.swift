import Foundation

/// A movie as it appears in TMDB list responses (popular, discover, trending).
struct MovieDTO: Decodable, Sendable, Equatable {
  let id: Int
  let title: String
  let overview: String?
  let posterPath: String?
  let backdropPath: String?
  /// `"YYYY-MM-DD"`, or `""` for titles without a known date.
  let releaseDate: String?
  let voteAverage: Double?
  let genreIds: [Int]?
}
