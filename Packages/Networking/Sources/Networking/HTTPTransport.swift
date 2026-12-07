import Foundation

/// The single call `HTTPClient` needs from URLSession. A protocol so tests can
/// script responses without a network or a `URLProtocol` stub.
public protocol HTTPTransport: Sendable {
  func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

/// Production transport. URLSession's async API honors task cancellation, so
/// cancelling the calling task cancels the request.
public struct URLSessionTransport: HTTPTransport {
  private let session: URLSession

  public init(session: URLSession = .shared) {
    self.session = session
  }

  public func data(for request: URLRequest) async throws -> (Data, URLResponse) {
    try await session.data(for: request)
  }
}
