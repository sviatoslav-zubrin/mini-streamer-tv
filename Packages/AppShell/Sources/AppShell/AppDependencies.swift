import Data
import Domain
import Foundation
import os

/// Everything the screens need, built once at launch: the composition root's
/// concrete choices in one place, shared by the apps.
public struct AppDependencies: Sendable {
  /// Launch argument UI tests pass to start every run with an empty, in-memory
  /// library instead of whatever a previous run left on disk.
  static let inMemoryStoreArgument = "-uiTestsInMemoryStore"
  /// Launch argument forcing the bundled fixtures even when a token is
  /// configured, so UI tests don't depend on the network, the token or live data.
  static let useFixturesArgument = "-useFixtures"

  /// Where catalog data (Home, Detail, Search) comes from.
  enum CatalogSource: Equatable, Sendable {
    case fixtures
    /// Live TMDB with the v4 read access token. Never log the token.
    case tmdb(accessToken: String)
  }

  let catalogSource: CatalogSource
  let homeRepository: any HomeRepository
  let detailRepository: any MediaDetailRepository
  let searchRepository: any SearchRepository
  let playbackSourceProvider: any PlaybackSourceProvider
  let library: LocalLibrary

  /// The dependencies for the running app, chosen from its launch arguments and Info.plist.
  public static func live() -> AppDependencies {
    live(arguments: ProcessInfo.processInfo.arguments, infoDictionary: Bundle.main.infoDictionary ?? [:])
  }

  static func live(arguments: [String], infoDictionary: [String: Any]) -> AppDependencies {
    let source = catalogSource(arguments: arguments, infoDictionary: infoDictionary)
    let catalog: DataFactory.Catalog
    switch source {
    case .fixtures:
      catalog = DataFactory.fixtureCatalog()
    case .tmdb(let token):
      catalog = DataFactory.tmdbCatalog(accessToken: token) ?? DataFactory.fixtureCatalog()
    }
    return AppDependencies(
      catalogSource: source,
      homeRepository: catalog.home,
      detailRepository: catalog.detail,
      searchRepository: catalog.search,
      playbackSourceProvider: DataFactory.playbackSourceProvider(),
      library: makeLibrary(inMemory: arguments.contains(inMemoryStoreArgument))
    )
  }

  /// Image URLs for the chosen source: live TMDB configuration (one request at
  /// launch, falling back to defaults on failure) or the defaults for fixtures.
  func makeImageURLResolver() async -> any ImageURLResolver {
    switch catalogSource {
    case .fixtures:
      DataFactory.imageURLResolver()
    case .tmdb(let token):
      await DataFactory.tmdbImageURLResolver(accessToken: token)
    }
  }

  /// Live TMDB when a token is configured (Info.plist `TMDBAccessToken`, filled
  /// from Secrets.xcconfig at build time) and fixtures weren't requested.
  static func catalogSource(arguments: [String], infoDictionary: [String: Any]) -> CatalogSource {
    let logger = Logger(subsystem: "MiniStreamer", category: "Catalog")
    if arguments.contains(useFixturesArgument) {
      logger.info("Catalog: bundled fixtures (requested by launch argument)")
      return .fixtures
    }
    let token = (infoDictionary["TMDBAccessToken"] as? String)?
      .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    // An unresolved "$(…)" means the xcconfig isn't wired up as the base configuration.
    guard !token.isEmpty, !token.hasPrefix("$(") else {
      logger.info("Catalog: bundled fixtures (no TMDB token configured)")
      return .fixtures
    }
    logger.info("Catalog: live TMDB")
    return .tmdb(accessToken: token)
  }

  /// Where the on-disk store lives.
  ///
  /// tvOS has no guaranteed persistent local storage: apps can reliably write
  /// only to Caches, which the system may purge when space runs low. So there the
  /// store lives in Caches and is treated as best effort (see `LocalStore`).
  /// iOS has persistent storage, so My List and progress go to Application
  /// Support, which the system doesn't purge.
  static var storeDirectory: FileManager.SearchPathDirectory {
    #if os(tvOS)
      .cachesDirectory
    #else
      .applicationSupportDirectory
    #endif
  }

  /// If the store can't be opened, fall back to memory so the app still works.
  private static func makeLibrary(inMemory: Bool) -> LocalLibrary {
    let logger = Logger(subsystem: "MiniStreamer", category: "Persistence")
    if !inMemory {
      do {
        // `create: true` matters on iOS: Application Support doesn't exist in a fresh install.
        let directory = try FileManager.default.url(
          for: storeDirectory, in: .userDomainMask, appropriateFor: nil, create: true
        )
        return try LocalLibrary(location: .file(directory.appending(path: "MiniStreamer.store")))
      } catch {
        logger.error("Couldn't open the on-disk store, using memory: \(String(describing: error), privacy: .public)")
      }
    }
    do {
      return try LocalLibrary(location: .inMemory)
    } catch {
      // An in-memory SwiftData container failing to open means the schema itself is broken.
      fatalError("Couldn't create in-memory store: \(error)")
    }
  }
}
