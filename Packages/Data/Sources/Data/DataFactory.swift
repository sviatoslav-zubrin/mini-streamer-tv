import Domain
import Foundation

/// The Data layer's public entry point. The app's composition root uses this to
/// get repositories; DTOs, data sources and concrete types stay internal.
public enum DataFactory {
  /// Home repository backed by the bundled TMDB fixtures.
  public static func fixtureHomeRepository() -> any HomeRepository {
    DefaultHomeRepository(dataSource: FixtureCatalogDataSource())
  }

  /// Detail repository backed by the bundled TMDB fixtures. Titles without a
  /// detail fixture throw `RepositoryError.notFound`.
  public static func fixtureMediaDetailRepository() -> any MediaDetailRepository {
    DefaultMediaDetailRepository(dataSource: FixtureCatalogDataSource())
  }

  /// Maps every title to Apple's public HLS sample stream.
  public static func playbackSourceProvider() -> any PlaybackSourceProvider {
    SampleStreamPlaybackSourceProvider()
  }

  public static func imageURLResolver() -> any ImageURLResolver {
    TMDBImageURLResolver()
  }
}
