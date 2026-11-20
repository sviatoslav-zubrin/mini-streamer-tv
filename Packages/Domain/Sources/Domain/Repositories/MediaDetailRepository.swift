import Foundation

/// Provides full information about a single title.
public protocol MediaDetailRepository: Sendable {
  func detail(for id: MediaID) async throws(RepositoryError) -> MediaDetail
}
