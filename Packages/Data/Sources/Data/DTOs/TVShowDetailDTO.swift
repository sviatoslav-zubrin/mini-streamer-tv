import Foundation

/// TMDB `tv/{id}?append_to_response=credits`.
struct TVShowDetailDTO: Decodable, Sendable, Equatable {
  let id: Int
  let name: String
  let overview: String?
  let tagline: String?
  let posterPath: String?
  let backdropPath: String?
  let firstAirDate: String?
  let voteAverage: Double?
  /// Typical episode lengths in minutes; often empty for newer shows.
  let episodeRunTime: [Int]?
  let numberOfSeasons: Int?
  let status: String?
  let genres: [GenreListDTO.GenreDTO]?
  let credits: CreditsDTO?
}
