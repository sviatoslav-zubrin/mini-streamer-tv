import Foundation
import os

/// Generic JSON-over-HTTP client: builds requests against a base URL, adds
/// default headers, retries transient failures and maps errors to `NetworkError`.
public struct HTTPClient: Sendable {
  public struct RetryPolicy: Sendable {
    /// Retries after the first attempt.
    public var maxRetries: Int
    /// Delay before the first retry; doubles each time.
    public var baseDelay: Duration
    /// Upper bound for any single delay, including a server's `Retry-After`.
    public var maxDelay: Duration

    public init(maxRetries: Int, baseDelay: Duration, maxDelay: Duration) {
      self.maxRetries = maxRetries
      self.baseDelay = baseDelay
      self.maxDelay = maxDelay
    }

    public static let `default` = RetryPolicy(maxRetries: 2, baseDelay: .milliseconds(500), maxDelay: .seconds(5))
    public static let none = RetryPolicy(maxRetries: 0, baseDelay: .zero, maxDelay: .zero)
  }

  private let baseURL: URL
  private let transport: any HTTPTransport
  private let defaultHeaders: [String: String]
  private let retryPolicy: RetryPolicy
  private let sleep: @Sendable (Duration) async throws -> Void
  private let logger = Logger(subsystem: "MiniStreamer", category: "Networking")

  /// - Parameters:
  ///   - defaultHeaders: Sent with every request (e.g. authorization). Never logged.
  ///   - sleep: Waits between retries; injectable so tests don't actually wait.
  public init(
    baseURL: URL,
    transport: any HTTPTransport = URLSessionTransport(),
    defaultHeaders: [String: String] = [:],
    retryPolicy: RetryPolicy = .default,
    sleep: @escaping @Sendable (Duration) async throws -> Void = { try await Task.sleep(for: $0) }
  ) {
    self.baseURL = baseURL
    self.transport = transport
    self.defaultHeaders = defaultHeaders
    self.retryPolicy = retryPolicy
    self.sleep = sleep
  }

  /// Sends `request` and returns the body of a 2xx response.
  public func send(_ request: HTTPRequest) async throws(NetworkError) -> Data {
    let urlRequest = try makeURLRequest(request)
    var attempt = 0
    while true {
      do {
        return try await perform(urlRequest)
      } catch let failure {
        let error = failure.error
        guard error.isTransient, attempt < retryPolicy.maxRetries else {
          if error != .cancelled {
            // Path and status only: headers carry credentials.
            logger.error("\(request.method.rawValue) \(request.path, privacy: .public) failed: \(String(describing: error), privacy: .public)")
          }
          throw error
        }
        let delay = retryDelay(attempt: attempt, retryAfter: failure.retryAfter)
        attempt += 1
        logger.info("Retrying \(request.path, privacy: .public) (\(attempt)/\(retryPolicy.maxRetries))")
        do {
          try await sleep(delay)
        } catch {
          throw .cancelled
        }
      }
    }
  }

  /// Builds the `URLRequest`: base URL + path, query items, merged headers.
  func makeURLRequest(_ request: HTTPRequest) throws(NetworkError) -> URLRequest {
    let path = request.path.hasPrefix("/") ? String(request.path.dropFirst()) : request.path
    guard var components = URLComponents(url: baseURL.appending(path: path), resolvingAgainstBaseURL: false) else {
      throw .invalidRequestOrResponse
    }
    if !request.query.isEmpty {
      components.queryItems = request.query
    }
    guard let url = components.url else { throw .invalidRequestOrResponse }

    var urlRequest = URLRequest(url: url)
    urlRequest.httpMethod = request.method.rawValue
    urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")
    for (field, value) in defaultHeaders.merging(request.headers, uniquingKeysWith: { _, new in new }) {
      urlRequest.setValue(value, forHTTPHeaderField: field)
    }
    return urlRequest
  }

  private struct Failure: Error {
    let error: NetworkError
    /// Seconds from a `Retry-After` header, if the server sent one.
    var retryAfter: Int?
  }

  private func perform(_ request: URLRequest) async throws(Failure) -> Data {
    let data: Data
    let response: URLResponse
    do {
      (data, response) = try await transport.data(for: request)
    } catch {
      throw Failure(error: NetworkError(error))
    }
    guard let http = response as? HTTPURLResponse else {
      throw Failure(error: .invalidRequestOrResponse)
    }
    guard (200..<300).contains(http.statusCode) else {
      let retryAfter = (http.value(forHTTPHeaderField: "Retry-After")).flatMap(Int.init)
      throw Failure(error: .http(statusCode: http.statusCode), retryAfter: retryAfter)
    }
    return data
  }

  /// Exponential backoff, or the server's `Retry-After`, capped at `maxDelay`.
  private func retryDelay(attempt: Int, retryAfter: Int?) -> Duration {
    let delay = retryAfter.map { Duration.seconds($0) } ?? retryPolicy.baseDelay * (1 << attempt)
    return min(delay, retryPolicy.maxDelay)
  }
}
