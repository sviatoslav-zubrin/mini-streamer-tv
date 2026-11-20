import Domain
import Foundation

/// In-memory detail for previews.
extension MediaDetail {
  static let sample = MediaDetail(
    item: MediaItem(
      id: MediaID(kind: .movie, value: 693134),
      title: "Dune: Part Two",
      overview: "Paul Atreides unites with the Fremen while seeking revenge against those who destroyed his family.",
      releaseYear: 2024,
      rating: 8.1,
      genreIDs: [878, 12]
    ),
    tagline: "Long live the fighters.",
    genres: [Genre(id: 878, name: "Science Fiction"), Genre(id: 12, name: "Adventure")],
    runtime: 166 * 60,
    status: "Released",
    cast: [
      CastMember(id: 1, name: "Timothée Chalamet", character: "Paul Atreides"),
      CastMember(id: 2, name: "Zendaya", character: "Chani"),
      CastMember(id: 3, name: "Rebecca Ferguson", character: "Lady Jessica"),
      CastMember(id: 4, name: "Javier Bardem", character: "Stilgar"),
      CastMember(id: 5, name: "Josh Brolin", character: "Gurney Halleck"),
      CastMember(id: 6, name: "Austin Butler", character: "Feyd-Rautha Harkonnen"),
    ]
  )
}

/// Repository for previews: returns `MediaDetail.sample` for its ID, `notFound` otherwise.
struct PreviewMediaDetailRepository: MediaDetailRepository {
  func detail(for id: MediaID) async throws(RepositoryError) -> MediaDetail {
    guard id == MediaDetail.sample.id else { throw .notFound }
    return .sample
  }
}
