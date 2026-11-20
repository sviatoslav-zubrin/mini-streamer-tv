import Foundation

/// Full information about a title, used on the Detail screen.
public struct MediaDetail: Sendable, Hashable, Identifiable {
  public let item: MediaItem
  public let tagline: String?
  public let genres: [Genre]
  /// Runtime in seconds. For series this is a typical episode length, if known.
  public let runtime: TimeInterval?
  /// Release/production status as reported by the source, e.g. "Released", "Ended".
  public let status: String?
  public let cast: [CastMember]
  /// Number of seasons; `nil` for movies.
  public let seasonCount: Int?
  public let logo: ImageAsset?

  public var id: MediaID { item.id }

  public init(
    item: MediaItem,
    tagline: String? = nil,
    genres: [Genre] = [],
    runtime: TimeInterval? = nil,
    status: String? = nil,
    cast: [CastMember] = [],
    seasonCount: Int? = nil,
    logo: ImageAsset? = nil
  ) {
    self.item = item
    self.tagline = tagline
    self.genres = genres
    self.runtime = runtime
    self.status = status
    self.cast = cast
    self.seasonCount = seasonCount
    self.logo = logo
  }
}
