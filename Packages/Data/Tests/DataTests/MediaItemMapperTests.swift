import Domain
import Foundation
import Testing
@testable import Data

struct MediaItemMapperTests {
  private func decode<T: Decodable>(_ type: T.Type, _ json: String) throws -> T {
    try JSONDecoder.tmdb().decode(T.self, from: Data(json.utf8))
  }

  @Test func mapsMovie() throws {
    let dto = try decode(MovieDTO.self, """
      {"id": 27205, "title": "Inception", "overview": "Dreams.",
       "poster_path": "/p.jpg", "backdrop_path": "/b.jpg",
       "release_date": "2010-07-15", "vote_average": 8.4, "genre_ids": [28, 878]}
      """)

    let item = dto.toDomain()

    #expect(item.id == MediaID(kind: .movie, value: 27205))
    #expect(item.title == "Inception")
    #expect(item.overview == "Dreams.")
    #expect(item.poster == ImageAsset(path: "/p.jpg", kind: .poster))
    #expect(item.backdrop == ImageAsset(path: "/b.jpg", kind: .backdrop))
    #expect(item.releaseYear == 2010)
    #expect(item.rating == 8.4)
    #expect(item.genreIDs == [28, 878])
  }

  @Test func mapsTVShowAsSeries() throws {
    let dto = try decode(TVShowDTO.self, """
      {"id": 1396, "name": "Breaking Bad", "overview": "Chemistry.",
       "first_air_date": "2008-01-20", "vote_average": 8.9, "genre_ids": [18]}
      """)

    let item = dto.toDomain()

    #expect(item.id == MediaID(kind: .series, value: 1396))
    #expect(item.title == "Breaking Bad")
    #expect(item.releaseYear == 2008)
  }

  @Test func missingOptionalFieldsBecomeNilOrEmpty() throws {
    let dto = try decode(MovieDTO.self, """
      {"id": 1, "title": "Untitled", "poster_path": null, "backdrop_path": "",
       "release_date": ""}
      """)

    let item = dto.toDomain()

    #expect(item.overview == "")
    #expect(item.poster == nil)
    #expect(item.backdrop == nil)
    #expect(item.releaseYear == nil)
    #expect(item.rating == nil)
    #expect(item.genreIDs.isEmpty)
  }

  @Test func zeroVoteAverageMeansNoRating() throws {
    let movie = try decode(MovieDTO.self, #"{"id": 1, "title": "Unreleased", "vote_average": 0}"#)
    let show = try decode(TVShowDTO.self, #"{"id": 2, "name": "New Show", "vote_average": 0.0}"#)
    let detail = try decode(MovieDetailDTO.self, #"{"id": 3, "title": "Upcoming", "vote_average": 0}"#)

    #expect(movie.toDomain().rating == nil)
    #expect(show.toDomain().rating == nil)
    #expect(detail.toDomain().item.rating == nil)
  }

  @Test func trendingDecodesByMediaTypeAndSkipsPeople() throws {
    let page = try decode(PagedResponseDTO<TrendingItemDTO>.self, """
      {"page": 1, "total_pages": 1, "total_results": 3, "results": [
        {"media_type": "movie", "id": 1, "title": "A Movie"},
        {"media_type": "tv", "id": 1, "name": "A Show"},
        {"media_type": "person", "id": 2, "name": "A Person"}
      ]}
      """)

    let items = page.results.compactMap { $0.toDomain() }

    #expect(page.results.last == .unsupported)
    #expect(items.map(\.id) == [MediaID(kind: .movie, value: 1), MediaID(kind: .series, value: 1)])
  }
}
