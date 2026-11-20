import Foundation

/// Errors surfaced by repositories to the layers above.
///
/// Implementations map their own errors (HTTP, decoding, SwiftData) into these
/// cases at the boundary, so ViewModels never see transport or storage details.
public enum RepositoryError: Error, Sendable, Hashable {
  /// The requested item does not exist.
  case notFound
  /// The remote source could not be reached (offline, timeout, server down).
  case unavailable
  /// The source responded with data that could not be understood.
  case invalidData
  /// Reading from or writing to local storage failed.
  case storageFailure
  /// The operation was cancelled before it completed.
  case cancelled
}
