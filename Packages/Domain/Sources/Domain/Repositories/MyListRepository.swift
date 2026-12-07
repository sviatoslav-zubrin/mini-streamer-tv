import Foundation

/// Stores the titles each profile has saved to My List.
public protocol MyListRepository: Sendable {
  /// Saved titles for the profile, most recently added first. Titles whose stored
  /// summary is no longer available (e.g. expired cache) are left out.
  func items(for profileID: UUID) async throws(RepositoryError) -> [MediaItem]
  /// Entries for the profile, most recently added first.
  func entries(for profileID: UUID) async throws(RepositoryError) -> [ListEntry]
  func contains(_ mediaID: MediaID, for profileID: UUID) async throws(RepositoryError) -> Bool
  /// Adds the title and keeps its summary for display; adding a title that's
  /// already in the list only refreshes the summary.
  func add(_ item: MediaItem, for profileID: UUID) async throws(RepositoryError)
  /// Removes the title; removing a title that is not in the list is a no-op.
  func remove(_ mediaID: MediaID, for profileID: UUID) async throws(RepositoryError)
}
