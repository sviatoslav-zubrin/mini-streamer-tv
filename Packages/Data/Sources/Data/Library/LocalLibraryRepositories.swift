import Domain
import Foundation
import Persistence
import os

// Repositories for the user's own data (profiles, My List, watch progress),
// backed by the on-device `LocalStore`.
//
// These are the single place to add a sync/backup layer later (e.g. iCloud):
// on tvOS the local store can be purged by the system, so anything that must
// survive needs a copy elsewhere. Callers only see the Domain protocols.

/// Runs a store operation and maps its errors to `RepositoryError`.
private func storeOperation<T: Sendable>(
  _ name: StaticString,
  _ operation: () async throws -> T
) async throws(RepositoryError) -> T {
  do {
    return try await operation()
  } catch is CancellationError {
    throw .cancelled
  } catch {
    Logger(subsystem: "MiniStreamer", category: "LocalLibrary")
      .error("\(name): \(String(describing: error), privacy: .public)")
    throw .storageFailure
  }
}

struct LocalMyListRepository: MyListRepository {
  let store: LocalStore
  let now: @Sendable () -> Date

  func items(for profileID: UUID) async throws(RepositoryError) -> [MediaItem] {
    try await storeOperation("My List items") { try await store.listItems(profileID: profileID, now: now()) }
  }

  func entries(for profileID: UUID) async throws(RepositoryError) -> [ListEntry] {
    try await storeOperation("My List entries") { try await store.listEntries(profileID: profileID) }
  }

  func contains(_ mediaID: MediaID, for profileID: UUID) async throws(RepositoryError) -> Bool {
    try await storeOperation("My List contains") { try await store.isInList(mediaID, profileID: profileID) }
  }

  func add(_ item: MediaItem, for profileID: UUID) async throws(RepositoryError) {
    try await storeOperation("My List add") { try await store.addToList(item, profileID: profileID, now: now()) }
  }

  func remove(_ mediaID: MediaID, for profileID: UUID) async throws(RepositoryError) {
    try await storeOperation("My List remove") { try await store.removeFromList(mediaID, profileID: profileID) }
  }
}

struct LocalWatchProgressRepository: WatchProgressRepository {
  let store: LocalStore
  let now: @Sendable () -> Date

  func progress(for mediaID: MediaID, profileID: UUID) async throws(RepositoryError) -> WatchProgress? {
    try await storeOperation("Progress") { try await store.progress(for: mediaID, profileID: profileID) }
  }

  func continueWatching(for profileID: UUID) async throws(RepositoryError) -> [ContinueWatchingEntry] {
    try await storeOperation("Continue Watching") {
      try await store.continueWatching(profileID: profileID, now: now())
    }
  }

  func save(_ progress: WatchProgress, item: MediaItem) async throws(RepositoryError) {
    try await storeOperation("Save progress") { try await store.saveProgress(progress, item: item, now: now()) }
  }

  func removeProgress(for mediaID: MediaID, profileID: UUID) async throws(RepositoryError) {
    try await storeOperation("Remove progress") { try await store.removeProgress(for: mediaID, profileID: profileID) }
  }
}

struct LocalProfileRepository: ProfileRepository {
  let store: LocalStore
  let now: @Sendable () -> Date

  func profiles() async throws(RepositoryError) -> [Profile] {
    try await storeOperation("Profiles") { try await store.profiles() }
  }

  func save(_ profile: Profile) async throws(RepositoryError) {
    try await storeOperation("Save profile") { try await store.saveProfile(profile, now: now()) }
  }

  func delete(profileID: UUID) async throws(RepositoryError) {
    try await storeOperation("Delete profile") { try await store.deleteProfile(id: profileID) }
  }
}
