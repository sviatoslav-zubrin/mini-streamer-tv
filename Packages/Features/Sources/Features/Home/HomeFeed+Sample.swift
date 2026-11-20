import Domain
import Foundation

/// Small in-memory feed for previews. Features can't see the Data package's
/// fixtures, and previews shouldn't depend on them anyway.
extension HomeFeed {
  static let sample: HomeFeed = {
    func movie(_ id: Int, _ title: String, year: Int) -> MediaItem {
      MediaItem(
        id: MediaID(kind: .movie, value: id),
        title: title,
        overview: "A short overview of \(title) used in previews.",
        releaseYear: year,
        rating: 7.9
      )
    }
    func series(_ id: Int, _ title: String, year: Int) -> MediaItem {
      MediaItem(
        id: MediaID(kind: .series, value: id),
        title: title,
        overview: "A short overview of \(title) used in previews.",
        releaseYear: year,
        rating: 8.5
      )
    }

    let movies = [
      movie(1, "Inception", year: 2010), movie(2, "Interstellar", year: 2014),
      movie(3, "The Matrix", year: 1999), movie(4, "Dune", year: 2021),
      movie(5, "Heat", year: 1995), movie(6, "Aliens", year: 1986),
    ]
    let shows = [
      series(1, "Breaking Bad", year: 2008), series(2, "Chernobyl", year: 2019),
      series(3, "Arcane", year: 2021), series(4, "Severance", year: 2022),
      series(5, "The Wire", year: 2002), series(6, "Shōgun", year: 2024),
    ]
    return HomeFeed(
      featured: movies[3],
      shelves: [
        Shelf(id: "trending", title: "Trending Now", kind: .trending, items: Array(zip(movies, shows).flatMap { [$0, $1] })),
        Shelf(id: "popular-movies", title: "Popular Movies", kind: .popular, items: movies),
        Shelf(id: "top-rated-series", title: "Top Rated Series", kind: .topRated, items: shows),
      ]
    )
  }()
}

/// Repository for previews: returns `HomeFeed.sample` immediately.
struct PreviewHomeRepository: HomeRepository {
  func homeFeed() async throws(RepositoryError) -> HomeFeed {
    .sample
  }
}
