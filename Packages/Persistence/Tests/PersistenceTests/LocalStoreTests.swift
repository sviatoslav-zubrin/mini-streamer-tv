import Domain
import Foundation
import Testing
@testable import Persistence

struct LocalStoreTests {
  private let profileID = UUID()
  private let otherProfileID = UUID()
  private let start = Date(timeIntervalSince1970: 1_700_000_000)

  private func makeStore() throws -> LocalStore {
    try PersistenceFactory.makeStore(at: .inMemory)
  }

  private func item(_ id: Int, kind: MediaKind = .movie, title: String? = nil) -> MediaItem {
    MediaItem(
      id: MediaID(kind: kind, value: id),
      title: title ?? "Title \(id)",
      overview: "Overview",
      poster: ImageAsset(path: "/p\(id).jpg", kind: .poster),
      releaseYear: 2020,
      rating: 7.5,
      genreIDs: [18]
    )
  }

  private func progress(_ item: MediaItem, position: Double, duration: Double = 100, at date: Date) -> WatchProgress {
    WatchProgress(mediaID: item.id, profileID: profileID, position: position, duration: duration, updatedAt: date)
  }

  // MARK: Profiles

  @Test func savesAndUpdatesProfiles() async throws {
    let store = try makeStore()
    let profile = Profile(id: profileID, name: "Default", avatar: "a1")

    try await store.saveProfile(profile, now: start)
    try await store.saveProfile(Profile(id: profileID, name: "Renamed", avatar: "a2"), now: start)

    #expect(try await store.profiles() == [Profile(id: profileID, name: "Renamed", avatar: "a2")])
  }

  @Test func deletingProfileRemovesItsData() async throws {
    let store = try makeStore()
    try await store.saveProfile(Profile(id: profileID, name: "A", avatar: "a"), now: start)
    try await store.addToList(item(1), profileID: profileID, now: start)
    try await store.saveProgress(progress(item(1), position: 10, at: start), item: item(1), now: start)

    try await store.deleteProfile(id: profileID)

    #expect(try await store.profiles().isEmpty)
    #expect(try await store.listEntries(profileID: profileID).isEmpty)
    #expect(try await store.progress(for: item(1).id, profileID: profileID) == nil)
  }

  // MARK: My List

  @Test func listIsNewestFirstAndRoundTripsItems() async throws {
    let store = try makeStore()
    try await store.addToList(item(1), profileID: profileID, now: start)
    try await store.addToList(item(2, kind: .series), profileID: profileID, now: start.addingTimeInterval(10))

    let items = try await store.listItems(profileID: profileID, now: start.addingTimeInterval(20))

    #expect(items == [item(2, kind: .series), item(1)])
    #expect(try await store.isInList(item(1).id, profileID: profileID))
  }

  @Test func addingTwiceKeepsOneEntryAndRefreshesSummary() async throws {
    let store = try makeStore()
    try await store.addToList(item(1), profileID: profileID, now: start)
    try await store.addToList(item(1, title: "New Title"), profileID: profileID, now: start.addingTimeInterval(5))

    #expect(try await store.listEntries(profileID: profileID).count == 1)
    #expect(try await store.listItems(profileID: profileID, now: start).map(\.title) == ["New Title"])
  }

  @Test func movieAndSeriesWithSameIDAreDistinct() async throws {
    let store = try makeStore()
    try await store.addToList(item(1, kind: .movie), profileID: profileID, now: start)

    #expect(try await !store.isInList(MediaID(kind: .series, value: 1), profileID: profileID))
  }

  @Test func listsAreSeparatePerProfile() async throws {
    let store = try makeStore()
    try await store.addToList(item(1), profileID: profileID, now: start)

    #expect(try await store.listItems(profileID: otherProfileID, now: start).isEmpty)
  }

  @Test func removeDeletesOnlyThatTitle() async throws {
    let store = try makeStore()
    try await store.addToList(item(1), profileID: profileID, now: start)
    try await store.addToList(item(2), profileID: profileID, now: start)

    try await store.removeFromList(item(1).id, profileID: profileID)
    try await store.removeFromList(item(99).id, profileID: profileID)  // not in list: no-op

    #expect(try await store.listItems(profileID: profileID, now: start).map(\.id) == [item(2).id])
  }

  // MARK: Watch progress

  @Test func savingProgressTwiceUpdatesIt() async throws {
    let store = try makeStore()
    try await store.saveProgress(progress(item(1), position: 10, at: start), item: item(1), now: start)
    try await store.saveProgress(progress(item(1), position: 40, at: start.addingTimeInterval(30)), item: item(1), now: start)

    let saved = try await store.progress(for: item(1).id, profileID: profileID)
    #expect(saved?.position == 40)
    #expect(try await store.continueWatching(profileID: profileID, now: start).count == 1)
  }

  @Test func continueWatchingIsNewestFirstAndSkipsFinishedAndUnstarted() async throws {
    let store = try makeStore()
    try await store.saveProgress(progress(item(1), position: 30, at: start), item: item(1), now: start)
    try await store.saveProgress(progress(item(2), position: 50, at: start.addingTimeInterval(10)), item: item(2), now: start)
    try await store.saveProgress(progress(item(3), position: 99, at: start.addingTimeInterval(20)), item: item(3), now: start)
    try await store.saveProgress(progress(item(4), position: 0, at: start.addingTimeInterval(30)), item: item(4), now: start)

    let entries = try await store.continueWatching(profileID: profileID, now: start)

    #expect(entries.map(\.id) == [item(2).id, item(1).id])
    #expect(entries.first?.progress.position == 50)
    #expect(entries.first?.item == item(2))
  }

  // MARK: Cache expiry

  @Test func expiredSummariesAreHiddenAndPurged() async throws {
    let store = try makeStore()
    try await store.addToList(item(1), profileID: profileID, now: start)
    let later = start.addingTimeInterval(LocalStore.cacheMaxAge + 1)

    #expect(try await store.listItems(profileID: profileID, now: later).isEmpty)

    try await store.purgeExpiredCache(now: later)
    // The list entry itself is kept; adding again re-caches and shows it.
    #expect(try await store.isInList(item(1).id, profileID: profileID))
    try await store.addToList(item(1), profileID: profileID, now: later)
    #expect(try await store.listItems(profileID: profileID, now: later) == [item(1)])
  }
}
