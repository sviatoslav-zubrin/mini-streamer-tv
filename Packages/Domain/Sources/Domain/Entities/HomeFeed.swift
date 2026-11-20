import Foundation

/// Everything the Home screen shows: a featured banner and a list of shelves.
public struct HomeFeed: Sendable, Hashable {
  public let featured: MediaItem
  public let shelves: [Shelf]

  public init(featured: MediaItem, shelves: [Shelf]) {
    self.featured = featured
    self.shelves = shelves
  }
}
