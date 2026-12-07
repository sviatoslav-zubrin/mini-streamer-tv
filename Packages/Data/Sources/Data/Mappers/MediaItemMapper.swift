import Domain
import Foundation

extension MovieDTO {
  func toDomain() -> MediaItem {
    MediaItem(
      id: MediaID(kind: .movie, value: id),
      title: title,
      overview: overview ?? "",
      poster: ImageAsset(tmdbPath: posterPath, kind: .poster),
      backdrop: ImageAsset(tmdbPath: backdropPath, kind: .backdrop),
      releaseYear: Self.year(from: releaseDate),
      rating: MovieDTO.rating(from: voteAverage),
      genreIDs: genreIds ?? []
    )
  }

  /// TMDB reports `0` for titles nobody has rated yet (e.g. unreleased ones);
  /// that's "no rating", not a rating of zero.
  static func rating(from voteAverage: Double?) -> Double? {
    guard let voteAverage, voteAverage > 0 else { return nil }
    return voteAverage
  }

  /// Year from TMDB's `"YYYY-MM-DD"` date string; `nil` for missing or empty dates.
  static func year(from date: String?) -> Int? {
    guard let date, date.count >= 4 else { return nil }
    return Int(date.prefix(4))
  }
}

extension TVShowDTO {
  func toDomain() -> MediaItem {
    MediaItem(
      id: MediaID(kind: .series, value: id),
      title: name,
      overview: overview ?? "",
      poster: ImageAsset(tmdbPath: posterPath, kind: .poster),
      backdrop: ImageAsset(tmdbPath: backdropPath, kind: .backdrop),
      releaseYear: MovieDTO.year(from: firstAirDate),
      rating: MovieDTO.rating(from: voteAverage),
      genreIDs: genreIds ?? []
    )
  }
}

extension TrendingItemDTO {
  /// `nil` for entries that aren't movies or shows (e.g. people).
  func toDomain() -> MediaItem? {
    switch self {
    case .movie(let movie): movie.toDomain()
    case .tvShow(let show): show.toDomain()
    case .unsupported: nil
    }
  }
}

extension GenreListDTO.GenreDTO {
  func toDomain() -> Genre {
    Genre(id: id, name: name)
  }
}

extension ImageAsset {
  /// TMDB sends `null` or, occasionally, an empty string for missing images.
  init?(tmdbPath: String?, kind: Kind) {
    guard let tmdbPath, !tmdbPath.isEmpty else { return nil }
    self.init(path: tmdbPath, kind: kind)
  }
}
