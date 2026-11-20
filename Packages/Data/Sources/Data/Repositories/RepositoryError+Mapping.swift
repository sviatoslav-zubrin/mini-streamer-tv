import Domain
import Foundation

extension RepositoryError {
  /// Maps Data-layer errors to Domain errors at the repository boundary.
  init(mapping error: any Error) {
    switch error {
    case let error as RepositoryError:
      self = error
    case is CancellationError:
      self = .cancelled
    case let error as URLError where error.code == .cancelled:
      self = .cancelled
    case is URLError:
      self = .unavailable
    case FixtureError.noFixture:
      // The fixture equivalent of an HTTP 404.
      self = .notFound
    case is DecodingError, is FixtureError:
      self = .invalidData
    default:
      self = .unavailable
    }
  }
}
