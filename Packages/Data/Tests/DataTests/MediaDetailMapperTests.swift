import Domain
import Foundation
import Testing
@testable import Data

struct MediaDetailMapperTests {
  private func decode<T: Decodable>(_ type: T.Type, _ json: String) throws -> T {
    try JSONDecoder.tmdb().decode(T.self, from: Data(json.utf8))
  }

  @Test func mapsMovieDetail() throws {
    let dto = try decode(MovieDetailDTO.self, """
      {"id": 27205, "title": "Inception", "overview": "Dreams.", "tagline": "Mind.",
       "poster_path": "/p.jpg", "backdrop_path": "/b.jpg", "release_date": "2010-07-15",
       "vote_average": 8.4, "runtime": 148, "status": "Released",
       "genres": [{"id": 28, "name": "Action"}],
       "credits": {"cast": [{"id": 1, "name": "Leonardo DiCaprio", "character": "Cobb",
                             "profile_path": "/l.jpg", "order": 0}]}}
      """)

    let detail = dto.toDomain()

    #expect(detail.id == MediaID(kind: .movie, value: 27205))
    #expect(detail.item.title == "Inception")
    #expect(detail.item.releaseYear == 2010)
    #expect(detail.item.genreIDs == [28])
    #expect(detail.tagline == "Mind.")
    #expect(detail.runtime == TimeInterval(148 * 60))
    #expect(detail.status == "Released")
    #expect(detail.genres == [Genre(id: 28, name: "Action")])
    #expect(detail.seasonCount == nil)
    #expect(
      detail.cast == [
        CastMember(
          id: 1,
          name: "Leonardo DiCaprio",
          character: "Cobb",
          profile: ImageAsset(path: "/l.jpg", kind: .profile)
        )
      ]
    )
  }

  @Test func mapsTVShowDetail() throws {
    let dto = try decode(TVShowDetailDTO.self, """
      {"id": 1396, "name": "Breaking Bad", "first_air_date": "2008-01-20",
       "episode_run_time": [45, 47], "number_of_seasons": 5, "status": "Ended"}
      """)

    let detail = dto.toDomain()

    #expect(detail.id == MediaID(kind: .series, value: 1396))
    #expect(detail.item.releaseYear == 2008)
    #expect(detail.runtime == TimeInterval(45 * 60))
    #expect(detail.seasonCount == 5)
  }

  @Test func emptyAndZeroValuesBecomeNil() throws {
    let movie = try decode(MovieDetailDTO.self, """
      {"id": 1, "title": "A", "tagline": "", "status": "", "runtime": 0}
      """)
    let show = try decode(TVShowDetailDTO.self, """
      {"id": 2, "name": "B", "tagline": "", "episode_run_time": []}
      """)

    #expect(movie.toDomain().tagline == nil)
    #expect(movie.toDomain().status == nil)
    #expect(movie.toDomain().runtime == nil)
    #expect(movie.toDomain().cast.isEmpty)
    #expect(show.toDomain().tagline == nil)
    #expect(show.toDomain().runtime == nil)
  }

  @Test func castIsSortedByBillingOrderAndCapped() throws {
    let members = (0..<20).reversed().map { order in
      #"{"id": \#(order), "name": "Actor \#(order)", "order": \#(order)}"#
    }
    let credits = try decode(CreditsDTO.self, #"{"cast": [\#(members.joined(separator: ","))]}"#)

    let cast = credits.toDomain()

    #expect(cast.count == CreditsDTO.maxCastCount)
    #expect(cast.map(\.id) == Array(0..<CreditsDTO.maxCastCount))
    #expect(cast.first?.character == "")
    #expect(cast.first?.profile == nil)
  }
}
