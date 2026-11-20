import Domain
import Foundation
import Testing
@testable import Features

@MainActor
struct DetailViewModelTests {
  private let summary = MediaItem(
    id: MediaID(kind: .movie, value: 693134),
    title: "Dune: Part Two",
    overview: "Summary overview.",
    releaseYear: 2024,
    rating: 8.1
  )

  private func makeViewModel(_ result: Result<MediaDetail, RepositoryError>) -> DetailViewModel {
    DetailViewModel(
      item: summary,
      repository: FakeMediaDetailRepository(result: result),
      locale: Locale(identifier: "en_US")
    )
  }

  @Test func summaryIsAvailableBeforeLoading() {
    let viewModel = makeViewModel(.success(.sample))

    #expect(viewModel.state == .idle)
    #expect(viewModel.item == summary)
    #expect(viewModel.cast.isEmpty)
    #expect(viewModel.tagline == nil)
    #expect(viewModel.metadata == "2024 · ★ 8.1")
  }

  @Test func loadSuccessShowsDetail() async {
    let viewModel = makeViewModel(.success(.sample))

    await viewModel.load()

    #expect(viewModel.state == .loaded(.sample))
    #expect(viewModel.item == MediaDetail.sample.item)
    #expect(viewModel.cast == MediaDetail.sample.cast)
    #expect(viewModel.tagline == "Long live the fighters.")
    #expect(viewModel.loadError == nil)
    #expect(viewModel.metadata == "2024 · 2h 46m · Science Fiction, Adventure · ★ 8.1")
  }

  @Test func seriesMetadataShowsSeasonsInsteadOfRuntime() async {
    let series = MediaDetail(
      item: MediaItem(id: MediaID(kind: .series, value: 1), title: "Show", overview: "", releaseYear: 2023),
      genres: [Genre(id: 18, name: "Drama")],
      runtime: 50 * 60,
      seasonCount: 2
    )
    let viewModel = makeViewModel(.success(series))

    await viewModel.load()

    #expect(viewModel.metadata == "2023 · 2 Seasons · Drama")
  }

  @Test func notFoundKeepsSummaryWithoutError() async {
    let viewModel = makeViewModel(.failure(.notFound))

    await viewModel.load()

    #expect(viewModel.state == .failed(.notFound))
    #expect(viewModel.loadError == nil)
    #expect(viewModel.item == summary)
  }

  @Test func otherFailuresAreReported() async {
    let viewModel = makeViewModel(.failure(.unavailable))

    await viewModel.load()

    #expect(viewModel.loadError == .unavailable)
    #expect(viewModel.item == summary)
  }

  @Test func cancelledLoadReturnsToIdle() async {
    let viewModel = makeViewModel(.failure(.cancelled))

    await viewModel.load()

    #expect(viewModel.state == .idle)
    #expect(viewModel.loadError == nil)
  }

  @Test func loadWhenAlreadyLoadedDoesNothing() async {
    let repository = FakeMediaDetailRepository(result: .success(.sample))
    let viewModel = DetailViewModel(item: summary, repository: repository)
    await viewModel.load()

    await viewModel.load()

    #expect(await repository.requestedIDs == [summary.id])
  }
}

/// Hand-written fake: returns a fixed result and records requested IDs.
actor FakeMediaDetailRepository: MediaDetailRepository {
  private let result: Result<MediaDetail, RepositoryError>
  private(set) var requestedIDs: [MediaID] = []

  init(result: Result<MediaDetail, RepositoryError>) {
    self.result = result
  }

  func detail(for id: MediaID) async throws(RepositoryError) -> MediaDetail {
    requestedIDs.append(id)
    return try result.get()
  }
}
