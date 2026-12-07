import Domain
import Foundation
import os

/// Searches movies and shows through the catalog data source.
struct DefaultSearchRepository: SearchRepository {
  private let dataSource: any CatalogDataSource
  private let logger = Logger(subsystem: "MiniStreamer", category: "SearchRepository")

  init(dataSource: any CatalogDataSource) {
    self.dataSource = dataSource
  }

  func search(query: String, page: Int) async throws(RepositoryError) -> Page<MediaItem> {
    let query = query.trimmingCharacters(in: .whitespacesAndNewlines)
    // Nothing to search for: don't hit the network for an empty query.
    guard !query.isEmpty else {
      return Page(items: [], page: 1, totalPages: 0)
    }

    do {
      let response = try await dataSource.search(query: query, page: max(page, 1))
      return Page(
        items: response.results.compactMap { $0.toDomain() },
        page: response.page,
        totalPages: response.totalPages
      )
    } catch {
      let mapped = RepositoryError(mapping: error)
      if mapped != .cancelled {
        logger.error("Search failed: \(String(describing: error), privacy: .public)")
      }
      throw mapped
    }
  }
}
