import Domain
import Foundation

extension MovieDetailDTO {
  func toDomain() -> MediaDetail {
    let item = MediaItem(
      id: MediaID(kind: .movie, value: id),
      title: title,
      overview: overview ?? "",
      poster: ImageAsset(tmdbPath: posterPath, kind: .poster),
      backdrop: ImageAsset(tmdbPath: backdropPath, kind: .backdrop),
      releaseYear: MovieDTO.year(from: releaseDate),
      rating: MovieDTO.rating(from: voteAverage),
      genreIDs: genres?.map(\.id) ?? []
    )
    return MediaDetail(
      item: item,
      tagline: MediaDetail.nonEmpty(tagline),
      genres: genres?.map { $0.toDomain() } ?? [],
      runtime: runtime.flatMap(MediaDetail.seconds(fromMinutes:)),
      status: MediaDetail.nonEmpty(status),
      cast: credits?.toDomain() ?? []
    )
  }
}

extension TVShowDetailDTO {
  func toDomain() -> MediaDetail {
    let item = MediaItem(
      id: MediaID(kind: .series, value: id),
      title: name,
      overview: overview ?? "",
      poster: ImageAsset(tmdbPath: posterPath, kind: .poster),
      backdrop: ImageAsset(tmdbPath: backdropPath, kind: .backdrop),
      releaseYear: MovieDTO.year(from: firstAirDate),
      rating: MovieDTO.rating(from: voteAverage),
      genreIDs: genres?.map(\.id) ?? []
    )
    return MediaDetail(
      item: item,
      tagline: MediaDetail.nonEmpty(tagline),
      genres: genres?.map { $0.toDomain() } ?? [],
      runtime: episodeRunTime?.first.flatMap(MediaDetail.seconds(fromMinutes:)),
      status: MediaDetail.nonEmpty(status),
      cast: credits?.toDomain() ?? [],
      seasonCount: numberOfSeasons
    )
  }
}

extension CreditsDTO {
  /// Detail screens show the top-billed cast only.
  static let maxCastCount = 15

  func toDomain() -> [CastMember] {
    cast
      .enumerated()
      // Missing `order` keeps the response order, after explicitly ordered entries.
      .sorted { ($0.element.order ?? Int.max, $0.offset) < ($1.element.order ?? Int.max, $1.offset) }
      .prefix(Self.maxCastCount)
      .map { _, member in
        CastMember(
          id: member.id,
          name: member.name,
          character: member.character ?? "",
          profile: ImageAsset(tmdbPath: member.profilePath, kind: .profile)
        )
      }
  }
}

extension MediaDetail {
  /// TMDB uses `""` for missing taglines and statuses.
  fileprivate static func nonEmpty(_ string: String?) -> String? {
    guard let string, !string.isEmpty else { return nil }
    return string
  }

  /// TMDB reports `0` for unknown runtimes.
  fileprivate static func seconds(fromMinutes minutes: Int) -> TimeInterval? {
    minutes > 0 ? TimeInterval(minutes * 60) : nil
  }
}
