import Domain
import Foundation
import Networking

extension RepositoryError {
  /// Maps Data-layer errors to Domain errors at the repository boundary.
  init(mapping error: any Error) {
    switch error {
    case let error as RepositoryError:
      self = error
    case let error as NetworkError:
      self = Self(network: error)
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

  private init(network error: NetworkError) {
    switch error {
    case .cancelled:
      self = .cancelled
    case .http(statusCode: 404):
      self = .notFound
    case .invalidRequestOrResponse:
      self = .invalidData
    // 401/403 (bad or missing token) can't be fixed by the user on the TV, so
    // they surface as "unavailable"; the repository logs the status for developers.
    case .offline, .timeout, .transport, .http:
      self = .unavailable
    }
  }
}
