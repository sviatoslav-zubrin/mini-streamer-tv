import Domain
import Foundation
import Testing
@testable import Features

@MainActor
struct DetailLibraryTests {
  private let profileID = UUID()
  private let item = MediaItem(id: MediaID(kind: .movie, value: 27205), title: "Inception", overview: "")

  private func makeViewModel(_ library: FakeLibrary) -> DetailViewModel {
    DetailViewModel(
      item: item,
      repository: FakeMediaDetailRepository(result: .failure(.notFound)),
      myList: library,
      watchProgress: library,
      profileID: profileID
    )
  }

  private func progress(position: TimeInterval, duration: TimeInterval = 100) -> WatchProgress {
    WatchProgress(mediaID: item.id, profileID: profileID, position: position, duration: duration, updatedAt: .now)
  }

  @Test func refreshReadsMyListMembership() async {
    let viewModel = makeViewModel(FakeLibrary(list: [item]))

    await viewModel.refreshLibraryState()

    #expect(viewModel.isInMyList)
  }

  @Test func toggleAddsThenRemoves() async {
    let library = FakeLibrary()
    let viewModel = makeViewModel(library)

    await viewModel.toggleMyList()
    #expect(viewModel.isInMyList)
    #expect(await library.list == [item])

    await viewModel.toggleMyList()
    #expect(!viewModel.isInMyList)
    #expect(await library.list.isEmpty)
  }

  @Test func toggleRollsBackWhenSavingFails() async {
    let viewModel = makeViewModel(FakeLibrary(error: .storageFailure))

    await viewModel.toggleMyList()

    #expect(!viewModel.isInMyList)
  }

  @Test func unfinishedProgressOffersResume() async {
    let viewModel = makeViewModel(FakeLibrary(progress: [progress(position: 40)]))

    await viewModel.refreshLibraryState()

    #expect(viewModel.canResume)
    #expect(viewModel.resumePosition == 40)
  }

  @Test(arguments: [0.0, 99.0])
  func unstartedOrFinishedProgressPlaysFromStart(position: TimeInterval) async {
    let viewModel = makeViewModel(FakeLibrary(progress: [progress(position: position)]))

    await viewModel.refreshLibraryState()

    #expect(!viewModel.canResume)
  }

  @Test func storageErrorsFallBackToDefaults() async {
    let viewModel = makeViewModel(FakeLibrary(list: [item], error: .storageFailure))

    await viewModel.refreshLibraryState()

    #expect(!viewModel.isInMyList)
    #expect(!viewModel.canResume)
  }
}

@MainActor
struct HomePersonalRowsTests {
  private let profileID = UUID()
  private let item = MediaItem(id: MediaID(kind: .series, value: 1396), title: "Breaking Bad", overview: "")

  private func makeViewModel(_ library: FakeLibrary) -> HomeViewModel {
    HomeViewModel(
      repository: FakeHomeRepository(result: .success(.sample)),
      myList: library,
      watchProgress: library,
      profileID: profileID
    )
  }

  @Test func startsEmpty() {
    let viewModel = makeViewModel(FakeLibrary(list: [item]))

    #expect(viewModel.myList.isEmpty)
    #expect(viewModel.continueWatching.isEmpty)
  }

  @Test func refreshLoadsBothRows() async {
    let entry = ContinueWatchingEntry(
      item: item,
      progress: WatchProgress(mediaID: item.id, profileID: profileID, position: 10, duration: 100, updatedAt: .now)
    )
    let viewModel = makeViewModel(FakeLibrary(list: [item], continueWatching: [entry]))

    await viewModel.refreshPersonalRows()

    #expect(viewModel.myList == [item])
    #expect(viewModel.continueWatching == [entry])
  }

  @Test func refreshPicksUpChanges() async {
    let library = FakeLibrary(list: [item])
    let viewModel = makeViewModel(library)
    await viewModel.refreshPersonalRows()

    await library.setList([])
    await viewModel.refreshPersonalRows()

    #expect(viewModel.myList.isEmpty)
  }

  @Test func storageErrorKeepsPreviousRows() async {
    let library = FakeLibrary(list: [item])
    let viewModel = makeViewModel(library)
    await viewModel.refreshPersonalRows()

    await library.setError(.storageFailure)
    await viewModel.refreshPersonalRows()

    #expect(viewModel.myList == [item])
  }
}
