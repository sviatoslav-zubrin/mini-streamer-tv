import Foundation

/// One entry of TMDB's mixed `trending/all` results, discriminated by `media_type`.
enum TrendingItemDTO: Decodable, Sendable, Equatable {
  case movie(MovieDTO)
  case tvShow(TVShowDTO)
  /// People and any media types added in the future; skipped when mapping.
  case unsupported

  private enum CodingKeys: String, CodingKey {
    case mediaType
  }

  init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    switch try container.decode(String.self, forKey: .mediaType) {
    case "movie": self = .movie(try MovieDTO(from: decoder))
    case "tv": self = .tvShow(try TVShowDTO(from: decoder))
    default: self = .unsupported
    }
  }
}
