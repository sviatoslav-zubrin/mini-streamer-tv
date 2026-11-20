import Domain
import Foundation
import os

/// Loads full title details, picking TMDB's movie or TV endpoint from the ID's kind.
struct DefaultMediaDetailRepository: MediaDetailRepository {
  private let dataSource: any CatalogDataSource
  private let logger = Logger(subsystem: "MiniStreamer", category: "MediaDetailRepository")

  init(dataSource: any CatalogDataSource) {
    self.dataSource = dataSource
  }

  func detail(for id: MediaID) async throws(RepositoryError) -> MediaDetail {
    do {
      switch id.kind {
      case .movie:
        return try await dataSource.movieDetail(id: id.value).toDomain()
      case .series:
        return try await dataSource.tvShowDetail(id: id.value).toDomain()
      }
    } catch {
      let mapped = RepositoryError(mapping: error)
      // `notFound` is expected for titles without detail fixtures; don't log it as an error.
      if mapped != .cancelled, mapped != .notFound {
        logger.error("Loading detail failed: \(String(describing: error), privacy: .public)")
      }
      throw mapped
    }
  }
}
