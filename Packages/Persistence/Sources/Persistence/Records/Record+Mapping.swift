import Domain
import Foundation

// Record ↔ Domain mapping. Kept next to the records so nothing outside this
// package ever sees a `@Model` type.

enum RecordKey {
  static func media(_ id: MediaID) -> String {
    "\(id.kind.rawValue)|\(id.value)"
  }

  static func profileMedia(_ profileID: UUID, _ id: MediaID) -> String {
    "\(profileID.uuidString)|\(media(id))"
  }
}

extension MediaID {
  /// `nil` if the stored kind is unknown (e.g. written by a newer app version).
  init?(kindRaw: String, tmdbID: Int) {
    guard let kind = MediaKind(rawValue: kindRaw) else { return nil }
    self.init(kind: kind, value: tmdbID)
  }
}

extension ProfileRecord {
  func toDomain() -> Profile {
    Profile(id: id, name: name, avatar: avatar, isKids: isKids)
  }
}

extension ListRecord {
  func toDomain() -> ListEntry? {
    guard let mediaID = MediaID(kindRaw: mediaKindRaw, tmdbID: tmdbID) else { return nil }
    return ListEntry(mediaID: mediaID, profileID: profileID, addedAt: addedAt)
  }
}

extension ProgressRecord {
  func toDomain() -> WatchProgress? {
    guard let mediaID = MediaID(kindRaw: mediaKindRaw, tmdbID: tmdbID) else { return nil }
    return WatchProgress(
      mediaID: mediaID,
      profileID: profileID,
      position: position,
      duration: duration,
      updatedAt: updatedAt
    )
  }

  func update(from progress: WatchProgress) {
    position = progress.position
    duration = progress.duration
    updatedAt = progress.updatedAt
  }
}

extension CachedMediaRecord {
  convenience init(item: MediaItem, cachedAt: Date) {
    self.init(
      key: RecordKey.media(item.id),
      mediaKindRaw: item.id.kind.rawValue,
      tmdbID: item.id.value,
      title: item.title,
      overview: item.overview,
      posterPath: item.poster?.path,
      backdropPath: item.backdrop?.path,
      releaseYear: item.releaseYear,
      rating: item.rating,
      genreIDs: item.genreIDs,
      cachedAt: cachedAt
    )
  }

  func update(from item: MediaItem, cachedAt: Date) {
    title = item.title
    overview = item.overview
    posterPath = item.poster?.path
    backdropPath = item.backdrop?.path
    releaseYear = item.releaseYear
    rating = item.rating
    genreIDs = item.genreIDs
    self.cachedAt = cachedAt
  }

  func toDomain() -> MediaItem? {
    guard let id = MediaID(kindRaw: mediaKindRaw, tmdbID: tmdbID) else { return nil }
    return MediaItem(
      id: id,
      title: title,
      overview: overview,
      poster: posterPath.map { ImageAsset(path: $0, kind: .poster) },
      backdrop: backdropPath.map { ImageAsset(path: $0, kind: .backdrop) },
      releaseYear: releaseYear,
      rating: rating,
      genreIDs: genreIDs
    )
  }
}
