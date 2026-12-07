import Foundation

/// Stores playback progress per profile and title.
public protocol WatchProgressRepository: Sendable {
  /// Progress for a single title, or `nil` if the profile hasn't started it.
  func progress(for mediaID: MediaID, profileID: UUID) async throws(RepositoryError) -> WatchProgress?
  /// Started but unfinished titles, most recently watched first. Drives Continue Watching.
  func continueWatching(for profileID: UUID) async throws(RepositoryError) -> [ContinueWatchingEntry]
  /// Inserts or replaces the progress for `progress.mediaID` and `progress.profileID`,
  /// and keeps `item`'s summary so Continue Watching can show it.
  func save(_ progress: WatchProgress, item: MediaItem) async throws(RepositoryError)
  func removeProgress(for mediaID: MediaID, profileID: UUID) async throws(RepositoryError)
}
