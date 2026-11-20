import Foundation

/// Stores the titles each profile has saved to My List.
public protocol MyListRepository: Sendable {
  /// Entries for the profile, most recently added first.
  func entries(for profileID: UUID) async throws(RepositoryError) -> [ListEntry]
  func contains(_ mediaID: MediaID, for profileID: UUID) async throws(RepositoryError) -> Bool
  /// Adds the entry; adding a title that is already in the list is a no-op.
  func add(_ entry: ListEntry) async throws(RepositoryError)
  /// Removes the title; removing a title that is not in the list is a no-op.
  func remove(_ mediaID: MediaID, for profileID: UUID) async throws(RepositoryError)
}
