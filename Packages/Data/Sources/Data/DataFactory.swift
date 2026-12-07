import Domain
import Foundation
import Networking
import os

/// The Data layer's public entry point. The app's composition root uses this to
/// get repositories; DTOs, data sources and concrete types stay internal.
public enum DataFactory {
  /// The catalog repositories (Home, Detail, Search), all backed by the same source.
  public struct Catalog: Sendable {
    public let home: any HomeRepository
    public let detail: any MediaDetailRepository
    public let search: any SearchRepository

    init(dataSource: any CatalogDataSource) {
      home = DefaultHomeRepository(dataSource: dataSource)
      detail = DefaultMediaDetailRepository(dataSource: dataSource)
      search = DefaultSearchRepository(dataSource: dataSource)
    }
  }

  /// Catalog backed by the bundled TMDB fixtures: no network, no token.
  public static func fixtureCatalog() -> Catalog {
    Catalog(dataSource: FixtureCatalogDataSource())
  }

  /// Catalog backed by the live TMDB API, authenticated with a v4 read access
  /// token. `nil` only if the API base URL can't be built.
  public static func tmdbCatalog(accessToken: String) -> Catalog? {
    tmdbCatalog(accessToken: accessToken, transport: URLSessionTransport())
  }

  static func tmdbCatalog(accessToken: String, transport: any HTTPTransport) -> Catalog? {
    TMDBCatalogDataSource.client(accessToken: accessToken, transport: transport)
      .map { Catalog(dataSource: TMDBCatalogDataSource(client: $0)) }
  }

  /// Home repository backed by the bundled TMDB fixtures.
  public static func fixtureHomeRepository() -> any HomeRepository {
    fixtureCatalog().home
  }

  /// Detail repository backed by the bundled TMDB fixtures. Titles without a
  /// detail fixture throw `RepositoryError.notFound`.
  public static func fixtureMediaDetailRepository() -> any MediaDetailRepository {
    fixtureCatalog().detail
  }

  /// Search over the bundled TMDB fixtures (title matching, see `FixtureCatalogDataSource`).
  public static func fixtureSearchRepository() -> any SearchRepository {
    fixtureCatalog().search
  }

  /// Maps every title to Apple's public HLS sample stream.
  public static func playbackSourceProvider() -> any PlaybackSourceProvider {
    SampleStreamPlaybackSourceProvider()
  }

  /// Image URLs with TMDB's documented default configuration (fixtures, fallback).
  public static func imageURLResolver() -> any ImageURLResolver {
    TMDBImageURLResolver()
  }

  /// Image URLs using the live `/configuration` (base URL and sizes). Falls back
  /// to the default configuration if the request fails, so images still load.
  public static func tmdbImageURLResolver(accessToken: String) async -> any ImageURLResolver {
    await tmdbImageURLResolver(accessToken: accessToken, transport: URLSessionTransport())
  }

  static func tmdbImageURLResolver(accessToken: String, transport: any HTTPTransport) async -> any ImageURLResolver {
    guard let client = TMDBCatalogDataSource.client(accessToken: accessToken, transport: transport) else {
      return TMDBImageURLResolver()
    }
    do {
      let dto = try await TMDBCatalogDataSource(client: client).imageConfiguration()
      return TMDBImageURLResolver(configuration: .init(dto: dto) ?? .default)
    } catch {
      Logger(subsystem: "MiniStreamer", category: "Images")
        .error("Using default image configuration: \(String(describing: error), privacy: .public)")
      return TMDBImageURLResolver()
    }
  }
}
