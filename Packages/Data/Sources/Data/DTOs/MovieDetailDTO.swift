import Foundation

/// TMDB `movie/{id}?append_to_response=credits`.
struct MovieDetailDTO: Decodable, Sendable, Equatable {
  let id: Int
  let title: String
  let overview: String?
  let tagline: String?
  let posterPath: String?
  let backdropPath: String?
  let releaseDate: String?
  let voteAverage: Double?
  /// Minutes.
  let runtime: Int?
  let status: String?
  let genres: [GenreListDTO.GenreDTO]?
  let credits: CreditsDTO?
}
