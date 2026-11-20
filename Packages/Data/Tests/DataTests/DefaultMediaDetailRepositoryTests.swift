import Domain
import Foundation
import Testing
@testable import Data

struct DefaultMediaDetailRepositoryTests {
  private let repository = DefaultMediaDetailRepository(dataSource: FixtureCatalogDataSource())

  @Test func loadsMovieFromFixture() async throws {
    let detail = try await repository.detail(for: MediaID(kind: .movie, value: 693134))

    #expect(detail.item.title == "Dune: Part Two")
    #expect(detail.runtime == TimeInterval(166 * 60))
    #expect(detail.tagline == "Long live the fighters.")
    #expect(detail.cast.first?.name == "Timothée Chalamet")
    #expect(detail.cast.count == 12)
  }

  @Test func loadsSeriesFromTVEndpoint() async throws {
    let detail = try await repository.detail(for: MediaID(kind: .series, value: 100088))

    #expect(detail.item.title == "The Last of Us")
    #expect(detail.seasonCount == 2)
    // The fixture mirrors TMDB's empty `episode_run_time` and tagline for this show.
    #expect(detail.runtime == nil)
    #expect(detail.tagline == nil)
  }

  @Test func sameNumericIDOfOtherKindIsNotFound() async {
    // 1396 is Breaking Bad (TV); there's no movie fixture with that ID.
    await #expect(throws: RepositoryError.notFound) {
      try await repository.detail(for: MediaID(kind: .movie, value: 1396))
    }
  }

  @Test(arguments: [
    (StubError.decoding, RepositoryError.invalidData),
    (StubError.cancellation, RepositoryError.cancelled),
    (StubError.offline, RepositoryError.unavailable),
  ])
  func mapsDataSourceErrors(error: StubError, expected: RepositoryError) async {
    let repository = DefaultMediaDetailRepository(
      dataSource: StubCatalogDataSource(result: .failure(error))
    )

    await #expect(throws: expected) {
      try await repository.detail(for: MediaID(kind: .movie, value: 1))
    }
  }
}
