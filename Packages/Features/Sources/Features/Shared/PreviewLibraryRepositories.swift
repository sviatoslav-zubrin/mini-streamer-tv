import Domain
import Foundation

/// In-memory My List and progress for previews.
actor PreviewLibrary: MyListRepository, WatchProgressRepository {
  private var list: [MediaItem] = []
  private var progressByID: [MediaID: (WatchProgress, MediaItem)] = [:]

  init(list: [MediaItem] = [], progress: [ContinueWatchingEntry] = []) {
    self.list = list
    for entry in progress {
      progressByID[entry.id] = (entry.progress, entry.item)
    }
  }

  func items(for profileID: UUID) async throws(RepositoryError) -> [MediaItem] { list }

  func entries(for profileID: UUID) async throws(RepositoryError) -> [ListEntry] {
    list.map { ListEntry(mediaID: $0.id, profileID: profileID, addedAt: .now) }
  }

  func contains(_ mediaID: MediaID, for profileID: UUID) async throws(RepositoryError) -> Bool {
    list.contains { $0.id == mediaID }
  }

  func add(_ item: MediaItem, for profileID: UUID) async throws(RepositoryError) {
    list.removeAll { $0.id == item.id }
    list.insert(item, at: 0)
  }

  func remove(_ mediaID: MediaID, for profileID: UUID) async throws(RepositoryError) {
    list.removeAll { $0.id == mediaID }
  }

  func progress(for mediaID: MediaID, profileID: UUID) async throws(RepositoryError) -> WatchProgress? {
    progressByID[mediaID]?.0
  }

  func continueWatching(for profileID: UUID) async throws(RepositoryError) -> [ContinueWatchingEntry] {
    progressByID.values.map { ContinueWatchingEntry(item: $0.1, progress: $0.0) }
  }

  func save(_ progress: WatchProgress, item: MediaItem) async throws(RepositoryError) {
    progressByID[progress.mediaID] = (progress, item)
  }

  func removeProgress(for mediaID: MediaID, profileID: UUID) async throws(RepositoryError) {
    progressByID[mediaID] = nil
  }
}
