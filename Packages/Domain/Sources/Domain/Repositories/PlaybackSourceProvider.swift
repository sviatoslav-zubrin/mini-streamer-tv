import Foundation

/// Resolves what to play for a title.
///
/// The metadata source has no video, so this is the only place that knows
/// where streams come from (currently a public HLS sample stream).
public protocol PlaybackSourceProvider: Sendable {
  func playbackSource(
    for mediaID: MediaID,
    title: String,
    startPosition: TimeInterval
  ) async throws(RepositoryError) -> PlaybackSource
}
