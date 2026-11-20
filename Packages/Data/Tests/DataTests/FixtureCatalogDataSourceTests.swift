import Foundation
import Testing
@testable import Data

struct FixtureCatalogDataSourceTests {
  private let dataSource = FixtureCatalogDataSource()

  @Test func everyFixtureDecodes() async throws {
    #expect(try await dataSource.trending().results.count == 10)
    #expect(try await dataSource.popularMovies().results.count == 10)
    #expect(try await dataSource.topRatedTVShows().results.count == 10)
    #expect(try await dataSource.discoverMovies(genreID: 28).results.count == 10)
    #expect(try await dataSource.movieGenres().genres.contains { $0.id == 28 && $0.name == "Action" })
  }

  @Test func pagingFieldsAreDecoded() async throws {
    let page = try await dataSource.popularMovies()
    #expect(page.page == 1)
    #expect(page.totalPages == 500)
    #expect(page.totalResults == 10_000)
  }

  @Test func genreWithoutFixtureThrows() async {
    await #expect(throws: FixtureError.noFixture("discover genre 35")) {
      try await dataSource.discoverMovies(genreID: 35)
    }
  }
}
