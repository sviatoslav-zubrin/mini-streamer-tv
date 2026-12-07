import Foundation

/// A started title with its progress, for the Continue Watching row.
public struct ContinueWatchingEntry: Sendable, Hashable, Identifiable {
  public let item: MediaItem
  public let progress: WatchProgress

  public var id: MediaID { item.id }

  public init(item: MediaItem, progress: WatchProgress) {
    self.item = item
    self.progress = progress
  }
}
