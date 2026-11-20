import Foundation

/// Lightweight summary of a title, used for cards, rows and search results.
///
/// Keep this small; detail-only fields belong in `MediaDetail`.
public struct MediaItem: Sendable, Hashable, Identifiable {
  public let id: MediaID
  public let title: String
  public let overview: String
  public let poster: ImageAsset?
  public let backdrop: ImageAsset?
  public let releaseYear: Int?
  /// Average user rating on a 0–10 scale, if known.
  public let rating: Double?
  public let genreIDs: [Int]

  public init(
    id: MediaID,
    title: String,
    overview: String,
    poster: ImageAsset? = nil,
    backdrop: ImageAsset? = nil,
    releaseYear: Int? = nil,
    rating: Double? = nil,
    genreIDs: [Int] = []
  ) {
    self.id = id
    self.title = title
    self.overview = overview
    self.poster = poster
    self.backdrop = backdrop
    self.releaseYear = releaseYear
    self.rating = rating
    self.genreIDs = genreIDs
  }
}
