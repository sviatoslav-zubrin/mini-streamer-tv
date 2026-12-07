import Foundation

/// Errors from the networking layer. Callers (the Data layer) map these to
/// their own error types at the boundary.
public enum NetworkError: Error, Sendable, Equatable {
  /// No connection (offline, connection lost, data not allowed).
  case offline
  case timeout
  /// The server answered with a non-2xx status.
  case http(statusCode: Int)
  /// The response wasn't HTTP, or the URL couldn't be built.
  case invalidRequestOrResponse
  case cancelled
  /// Any other transport failure (DNS, TLS, …), with the underlying `URLError` code.
  case transport(code: Int)

  init(_ error: any Error) {
    switch error {
    case let error as NetworkError:
      self = error
    case is CancellationError:
      self = .cancelled
    case let error as URLError:
      switch error.code {
      case .cancelled:
        self = .cancelled
      case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed, .internationalRoamingOff:
        self = .offline
      case .timedOut:
        self = .timeout
      default:
        self = .transport(code: error.code.rawValue)
      }
    default:
      self = .transport(code: URLError.Code.unknown.rawValue)
    }
  }

  /// Worth retrying: the same request may succeed a moment later.
  var isTransient: Bool {
    switch self {
    case .timeout:
      true
    case .http(let status):
      status == 429 || (500...599).contains(status)
    case .offline, .invalidRequestOrResponse, .cancelled, .transport:
      false
    }
  }
}
