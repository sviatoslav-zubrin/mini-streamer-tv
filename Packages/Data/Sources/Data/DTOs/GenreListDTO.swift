import Foundation

/// Response of TMDB's `genre/movie/list` and `genre/tv/list`.
struct GenreListDTO: Decodable, Sendable, Equatable {
  struct GenreDTO: Decodable, Sendable, Equatable {
    let id: Int
    let name: String
  }

  let genres: [GenreDTO]
}
