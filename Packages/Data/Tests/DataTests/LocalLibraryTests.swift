import Domain
import Foundation
import Testing
@testable import Data

struct LocalLibraryTests {
  private let date = Date(timeIntervalSince1970: 1_700_000_000)

  private func makeLibrary() throws -> LocalLibrary {
    let date = date
    return try LocalLibrary(location: .inMemory, now: { date })
  }

  private let item = MediaItem(id: MediaID(kind: .movie, value: 27205), title: "Inception", overview: "")

  @Test func createsDefaultProfileOnceAndReusesIt() async throws {
    let library = try makeLibrary()

    let first = try await library.defaultProfile()
    let second = try await library.defaultProfile()

    #expect(first == second)
    #expect(first.name == LocalLibrary.defaultProfileName)
    #expect(try await library.profiles.profiles() == [first])
  }

  @Test func myListRoundTrip() async throws {
    let library = try makeLibrary()
    let profile = try await library.defaultProfile()

    try await library.myList.add(item, for: profile.id)

    #expect(try await library.myList.contains(item.id, for: profile.id))
    #expect(try await library.myList.items(for: profile.id) == [item])
    #expect(try await library.myList.entries(for: profile.id).first?.addedAt == date)

    try await library.myList.remove(item.id, for: profile.id)
    #expect(try await library.myList.items(for: profile.id).isEmpty)
  }

  @Test func watchProgressRoundTrip() async throws {
    let library = try makeLibrary()
    let profile = try await library.defaultProfile()
    let progress = WatchProgress(mediaID: item.id, profileID: profile.id, position: 60, duration: 600, updatedAt: date)

    try await library.watchProgress.save(progress, item: item)

    #expect(try await library.watchProgress.progress(for: item.id, profileID: profile.id) == progress)
    #expect(
      try await library.watchProgress.continueWatching(for: profile.id)
        == [ContinueWatchingEntry(item: item, progress: progress)]
    )
  }

  @Test func librariesDoNotShareInMemoryStores() async throws {
    let first = try makeLibrary()
    let second = try makeLibrary()
    let profile = try await first.defaultProfile()
    try await first.myList.add(item, for: profile.id)

    #expect(try await second.myList.items(for: profile.id).isEmpty)
  }
}
