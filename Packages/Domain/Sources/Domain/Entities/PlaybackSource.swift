import Foundation

/// Everything the player needs to start playback.
public struct PlaybackSource: Sendable, Hashable {
  public let url: URL
  public let title: String
  /// Position in seconds to resume from; `0` starts from the beginning.
  public let startPosition: TimeInterval

  public init(url: URL, title: String, startPosition: TimeInterval = 0) {
    self.url = url
    self.title = title
    self.startPosition = startPosition
  }
}
