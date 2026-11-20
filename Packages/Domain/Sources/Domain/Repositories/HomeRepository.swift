import Foundation

/// Provides the content of the Home screen.
public protocol HomeRepository: Sendable {
  func homeFeed() async throws(RepositoryError) -> HomeFeed
}
