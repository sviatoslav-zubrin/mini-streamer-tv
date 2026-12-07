import Foundation

/// A request relative to an `HTTPClient`'s base URL. Knows nothing about any
/// particular API.
public struct HTTPRequest: Sendable, Equatable {
  public enum Method: String, Sendable {
    case get = "GET"
  }

  /// Path appended to the base URL, e.g. "trending/all/week" (no leading slash needed).
  public var path: String
  public var query: [URLQueryItem]
  public var method: Method
  /// Headers for this request; they override the client's defaults.
  public var headers: [String: String]

  public init(
    path: String,
    query: [URLQueryItem] = [],
    method: Method = .get,
    headers: [String: String] = [:]
  ) {
    self.path = path
    self.query = query
    self.method = method
    self.headers = headers
  }
}
