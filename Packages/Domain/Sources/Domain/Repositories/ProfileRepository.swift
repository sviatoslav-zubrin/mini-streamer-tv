import Foundation

/// Stores viewer profiles.
public protocol ProfileRepository: Sendable {
  func profiles() async throws(RepositoryError) -> [Profile]
  /// Inserts a new profile or updates an existing one with the same `id`.
  func save(_ profile: Profile) async throws(RepositoryError)
  /// Deletes the profile. Implementations also remove its My List and watch progress.
  func delete(profileID: UUID) async throws(RepositoryError)
}
