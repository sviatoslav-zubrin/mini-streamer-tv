import Domain
import Foundation
@testable import Features

/// Hand-written fake for My List and watch progress, with an optional error to
/// simulate storage failures.
actor FakeLibrary: MyListRepository, WatchProgressRepository {
  private(set) var list: [MediaItem]
  private var progressByID: [MediaID: WatchProgress]
  private var continueWatchingEntries: [ContinueWatchingEntry]
  private var error: RepositoryError?

  init(
    list: [MediaItem] = [],
    progress: [WatchProgress] = [],
    continueWatching: [ContinueWatchingEntry] = [],
    error: RepositoryError? = nil
  ) {
    self.list = list
    self.progressByID = Dictionary(uniqueKeysWithValues: progress.map { ($0.mediaID, $0) })
    self.continueWatchingEntries = continueWatching
    self.error = error
  }

  func setError(_ error: RepositoryError?) {
    self.error = error
  }

  func setList(_ list: [MediaItem]) {
    self.list = list
  }

  // MARK: MyListRepository

  func items(for profileID: UUID) async throws(RepositoryError) -> [MediaItem] {
    if let error { throw error }
    return list
  }

  func entries(for profileID: UUID) async throws(RepositoryError) -> [ListEntry] {
    if let error { throw error }
    return list.map { ListEntry(mediaID: $0.id, profileID: profileID, addedAt: Date(timeIntervalSince1970: 0)) }
  }

  func contains(_ mediaID: MediaID, for profileID: UUID) async throws(RepositoryError) -> Bool {
    if let error { throw error }
    return list.contains { $0.id == mediaID }
  }

  func add(_ item: MediaItem, for profileID: UUID) async throws(RepositoryError) {
    if let error { throw error }
    list.insert(item, at: 0)
  }

  func remove(_ mediaID: MediaID, for profileID: UUID) async throws(RepositoryError) {
    if let error { throw error }
    list.removeAll { $0.id == mediaID }
  }

  // MARK: WatchProgressRepository

  func progress(for mediaID: MediaID, profileID: UUID) async throws(RepositoryError) -> WatchProgress? {
    if let error { throw error }
    return progressByID[mediaID]
  }

  func continueWatching(for profileID: UUID) async throws(RepositoryError) -> [ContinueWatchingEntry] {
    if let error { throw error }
    return continueWatchingEntries
  }

  func save(_ progress: WatchProgress, item: MediaItem) async throws(RepositoryError) {
    if let error { throw error }
    progressByID[progress.mediaID] = progress
  }

  func removeProgress(for mediaID: MediaID, profileID: UUID) async throws(RepositoryError) {
    if let error { throw error }
    progressByID[mediaID] = nil
  }
}

// Test-only conveniences so tests that don't care about the library keep
// constructing view models with just their main repository.
extension HomeViewModel {
  convenience init(repository: any HomeRepository) {
    let library = FakeLibrary()
    self.init(repository: repository, myList: library, watchProgress: library, profileID: UUID())
  }
}

extension DetailViewModel {
  convenience init(
    item: MediaItem,
    repository: any MediaDetailRepository,
    locale: Locale = .autoupdatingCurrent
  ) {
    let library = FakeLibrary()
    self.init(
      item: item,
      repository: repository,
      myList: library,
      watchProgress: library,
      profileID: UUID(),
      locale: locale
    )
  }
}
