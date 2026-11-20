import Domain
import Foundation
import os

/// Builds the Home feed from several TMDB list endpoints.
struct DefaultHomeRepository: HomeRepository {
  /// TMDB movie genre shown as its own shelf.
  static let actionGenreID = 28

  private let dataSource: any CatalogDataSource
  private let logger = Logger(subsystem: "MiniStreamer", category: "HomeRepository")

  init(dataSource: any CatalogDataSource) {
    self.dataSource = dataSource
  }

  func homeFeed() async throws(RepositoryError) -> HomeFeed {
    do {
      // Independent requests: start them all at once.
      async let trending = dataSource.trending()
      async let popular = dataSource.popularMovies()
      async let topRated = dataSource.topRatedTVShows()
      async let action = dataSource.discoverMovies(genreID: Self.actionGenreID)
      async let genres = dataSource.movieGenres()

      let trendingItems = try await trending.results.compactMap { $0.toDomain() }
      let actionGenre = try await genres.genres
        .first { $0.id == Self.actionGenreID }?
        .toDomain()

      var shelves = [
        Shelf(id: "trending", title: "Trending Now", kind: .trending, items: trendingItems),
        Shelf(
          id: "popular-movies",
          title: "Popular Movies",
          kind: .popular,
          items: try await popular.results.map { $0.toDomain() }
        ),
        Shelf(
          id: "top-rated-series",
          title: "Top Rated Series",
          kind: .topRated,
          items: try await topRated.results.map { $0.toDomain() }
        ),
      ]
      let actionItems = try await action.results.map { $0.toDomain() }
      if let actionGenre {
        shelves.append(
          Shelf(
            id: "genre-\(actionGenre.id)",
            title: actionGenre.name,
            kind: .genre(actionGenre),
            items: actionItems
          )
        )
      }
      shelves.removeAll { $0.items.isEmpty }

      guard let featured = Self.featuredItem(trending: trendingItems, shelves: shelves) else {
        throw RepositoryError.notFound
      }
      return HomeFeed(featured: featured, shelves: shelves)
    } catch {
      let mapped = RepositoryError(mapping: error)
      if mapped != .cancelled {
        logger.error("Loading home feed failed: \(String(describing: error), privacy: .public)")
      }
      throw mapped
    }
  }

  /// The banner needs wide artwork, so prefer the top trending title that has a
  /// backdrop; fall back to anything with a backdrop, then to anything at all.
  static func featuredItem(trending: [MediaItem], shelves: [Shelf]) -> MediaItem? {
    let allItems = trending + shelves.flatMap(\.items)
    return allItems.first { $0.backdrop != nil } ?? allItems.first
  }
}
