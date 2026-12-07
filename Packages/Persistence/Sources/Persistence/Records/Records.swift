import Foundation
import SwiftData

// SwiftData records. Internal to this package: they never leave it, `LocalStore`
// maps them to Domain entities at the boundary.
//
// Kinds are stored as raw strings and TMDB IDs as `Int`; Domain enums aren't
// stored directly. Each record has a string `key` marked unique so saving the
// same thing twice updates the existing row (`#Unique` would need iOS/tvOS 18).

@Model
final class ProfileRecord {
  @Attribute(.unique) var id: UUID
  var name: String
  var avatar: String
  var isKids: Bool
  var createdAt: Date

  init(id: UUID, name: String, avatar: String, isKids: Bool, createdAt: Date) {
    self.id = id
    self.name = name
    self.avatar = avatar
    self.isKids = isKids
    self.createdAt = createdAt
  }
}

@Model
final class ListRecord {
  /// "<profileID>|<kind>|<tmdbID>"
  @Attribute(.unique) var key: String
  var mediaKindRaw: String
  var tmdbID: Int
  var profileID: UUID
  var addedAt: Date

  init(key: String, mediaKindRaw: String, tmdbID: Int, profileID: UUID, addedAt: Date) {
    self.key = key
    self.mediaKindRaw = mediaKindRaw
    self.tmdbID = tmdbID
    self.profileID = profileID
    self.addedAt = addedAt
  }
}

@Model
final class ProgressRecord {
  /// "<profileID>|<kind>|<tmdbID>"
  @Attribute(.unique) var key: String
  var mediaKindRaw: String
  var tmdbID: Int
  var profileID: UUID
  var position: Double
  var duration: Double
  var updatedAt: Date

  init(
    key: String,
    mediaKindRaw: String,
    tmdbID: Int,
    profileID: UUID,
    position: Double,
    duration: Double,
    updatedAt: Date
  ) {
    self.key = key
    self.mediaKindRaw = mediaKindRaw
    self.tmdbID = tmdbID
    self.profileID = profileID
    self.position = position
    self.duration = duration
    self.updatedAt = updatedAt
  }
}

/// Summary of a title, kept so My List and Continue Watching can render without
/// a network call. It's TMDB data, so it's a purgeable cache with a maximum age
/// (see `LocalStore.cacheMaxAge`), shared by all profiles.
@Model
final class CachedMediaRecord {
  /// "<kind>|<tmdbID>"
  @Attribute(.unique) var key: String
  var mediaKindRaw: String
  var tmdbID: Int
  var title: String
  var overview: String
  var posterPath: String?
  var backdropPath: String?
  var releaseYear: Int?
  var rating: Double?
  var genreIDs: [Int]
  var cachedAt: Date

  init(
    key: String,
    mediaKindRaw: String,
    tmdbID: Int,
    title: String,
    overview: String,
    posterPath: String?,
    backdropPath: String?,
    releaseYear: Int?,
    rating: Double?,
    genreIDs: [Int],
    cachedAt: Date
  ) {
    self.key = key
    self.mediaKindRaw = mediaKindRaw
    self.tmdbID = tmdbID
    self.title = title
    self.overview = overview
    self.posterPath = posterPath
    self.backdropPath = backdropPath
    self.releaseYear = releaseYear
    self.rating = rating
    self.genreIDs = genreIDs
    self.cachedAt = cachedAt
  }
}

/// Every model in the store, for building the schema/container.
let allRecordTypes: [any PersistentModel.Type] = [
  ProfileRecord.self, ListRecord.self, ProgressRecord.self, CachedMediaRecord.self,
]
