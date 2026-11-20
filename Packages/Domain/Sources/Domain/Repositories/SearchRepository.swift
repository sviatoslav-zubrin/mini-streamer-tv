import Foundation

/// Searches titles across movies and series.
public protocol SearchRepository: Sendable {
  /// Returns one page of results for `query`. Pages are 1-based.
  func search(query: String, page: Int) async throws(RepositoryError) -> Page<MediaItem>
}
