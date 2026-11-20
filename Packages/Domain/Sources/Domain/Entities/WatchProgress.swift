import Foundation

/// How far a profile has watched a title. Drives resume and Continue Watching.
public struct WatchProgress: Sendable, Hashable {
  /// Fraction at or above which a title counts as finished (covers end credits).
  public static let finishedThreshold = 0.95

  public let mediaID: MediaID
  public let profileID: UUID
  /// Playback position in seconds.
  public let position: TimeInterval
  /// Total duration in seconds.
  public let duration: TimeInterval
  public let updatedAt: Date

  public init(
    mediaID: MediaID,
    profileID: UUID,
    position: TimeInterval,
    duration: TimeInterval,
    updatedAt: Date
  ) {
    self.mediaID = mediaID
    self.profileID = profileID
    self.position = position
    self.duration = duration
    self.updatedAt = updatedAt
  }

  /// Watched fraction clamped to `0...1`; `0` when the duration is unknown.
  public var fraction: Double {
    guard duration > 0 else { return 0 }
    return min(max(position / duration, 0), 1)
  }

  public var isFinished: Bool {
    fraction >= Self.finishedThreshold
  }
}
