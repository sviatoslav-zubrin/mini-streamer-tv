import Foundation

/// Stores playback progress per profile and title.
public protocol WatchProgressRepository: Sendable {
  /// Progress for a single title, or `nil` if the profile hasn't started it.
  func progress(for mediaID: MediaID, profileID: UUID) async throws(RepositoryError) -> WatchProgress?
  /// All progress for the profile, most recently updated first. Drives Continue Watching.
  func allProgress(for profileID: UUID) async throws(RepositoryError) -> [WatchProgress]
  /// Inserts or replaces the progress for `progress.mediaID` and `progress.profileID`.
  func save(_ progress: WatchProgress) async throws(RepositoryError)
  func removeProgress(for mediaID: MediaID, profileID: UUID) async throws(RepositoryError)
}
