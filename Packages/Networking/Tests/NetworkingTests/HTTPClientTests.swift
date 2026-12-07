import Foundation
import Testing
@testable import Networking

struct HTTPClientTests {
  private let baseURL = URL(string: "https://api.example.com/3/")!

  private func makeClient(
    _ transport: FakeTransport,
    headers: [String: String] = [:],
    retry: HTTPClient.RetryPolicy = .default,
    sleeps: SleepRecorder = SleepRecorder()
  ) -> HTTPClient {
    HTTPClient(
      baseURL: baseURL,
      transport: transport,
      defaultHeaders: headers,
      retryPolicy: retry,
      sleep: { await sleeps.record($0) }
    )
  }

  // MARK: Request building

  @Test func buildsURLWithPathAndQuery() throws {
    let client = makeClient(FakeTransport([]))
    let request = try client.makeURLRequest(
      HTTPRequest(path: "/search/multi", query: [URLQueryItem(name: "query", value: "dune part two")])
    )

    #expect(request.url?.absoluteString == "https://api.example.com/3/search/multi?query=dune%20part%20two")
    #expect(request.httpMethod == "GET")
    #expect(request.value(forHTTPHeaderField: "Accept") == "application/json")
  }

  @Test func requestHeadersOverrideDefaults() throws {
    let client = makeClient(FakeTransport([]), headers: ["Authorization": "Bearer default", "X-A": "1"])
    let request = try client.makeURLRequest(HTTPRequest(path: "x", headers: ["X-A": "2"]))

    #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer default")
    #expect(request.value(forHTTPHeaderField: "X-A") == "2")
  }

  // MARK: Responses

  @Test func returnsBodyOfSuccessfulResponse() async throws {
    let transport = FakeTransport([.status(200, body: "ok")])

    let data = try await makeClient(transport).send(HTTPRequest(path: "x"))

    #expect(String(decoding: data, as: UTF8.self) == "ok")
  }

  @Test func nonSuccessStatusThrowsHTTPError() async {
    let transport = FakeTransport([.status(404)])

    await #expect(throws: NetworkError.http(statusCode: 404)) {
      try await makeClient(transport).send(HTTPRequest(path: "x"))
    }
    #expect(await transport.requestCount == 1)
  }

  @Test(arguments: [
    (URLError.Code.notConnectedToInternet, NetworkError.offline),
    (.networkConnectionLost, .offline),
    (.cancelled, .cancelled),
    (.cannotFindHost, .transport(code: URLError.Code.cannotFindHost.rawValue)),
  ])
  func mapsURLErrors(code: URLError.Code, expected: NetworkError) async {
    let transport = FakeTransport([.failure(URLError(code))])

    await #expect(throws: expected) {
      try await makeClient(transport, retry: .none).send(HTTPRequest(path: "x"))
    }
  }

  // MARK: Retries

  @Test func retriesServerErrorsThenSucceeds() async throws {
    let transport = FakeTransport([.status(503), .status(500), .status(200, body: "ok")])
    let sleeps = SleepRecorder()

    let data = try await makeClient(transport, sleeps: sleeps).send(HTTPRequest(path: "x"))

    #expect(String(decoding: data, as: UTF8.self) == "ok")
    #expect(await transport.requestCount == 3)
    // Exponential backoff from the default 500 ms base.
    #expect(await sleeps.durations == [.milliseconds(500), .seconds(1)])
  }

  @Test func givesUpAfterMaxRetries() async {
    let transport = FakeTransport([.status(500), .status(500), .status(500), .status(200)])

    await #expect(throws: NetworkError.http(statusCode: 500)) {
      try await makeClient(transport).send(HTTPRequest(path: "x"))
    }
    #expect(await transport.requestCount == 3)
  }

  @Test func honorsRetryAfterCappedAtMaxDelay() async throws {
    let transport = FakeTransport([
      .status(429, headers: ["Retry-After": "2"]),
      .status(429, headers: ["Retry-After": "60"]),
      .status(200),
    ])
    let sleeps = SleepRecorder()

    _ = try await makeClient(transport, sleeps: sleeps).send(HTTPRequest(path: "x"))

    #expect(await sleeps.durations == [.seconds(2), .seconds(5)])
  }

  @Test func retriesTimeouts() async throws {
    let transport = FakeTransport([.failure(URLError(.timedOut)), .status(200)])

    _ = try await makeClient(transport).send(HTTPRequest(path: "x"))

    #expect(await transport.requestCount == 2)
  }

  @Test(arguments: [400, 401, 404])
  func doesNotRetryClientErrors(status: Int) async {
    let transport = FakeTransport([.status(status), .status(200)])

    await #expect(throws: NetworkError.http(statusCode: status)) {
      try await makeClient(transport).send(HTTPRequest(path: "x"))
    }
    #expect(await transport.requestCount == 1)
  }

  @Test func doesNotRetryWhenOffline() async {
    let transport = FakeTransport([.failure(URLError(.notConnectedToInternet)), .status(200)])

    await #expect(throws: NetworkError.offline) {
      try await makeClient(transport).send(HTTPRequest(path: "x"))
    }
    #expect(await transport.requestCount == 1)
  }

  @Test func cancellationDuringBackoffStops() async {
    let transport = FakeTransport([.status(503), .status(200)])
    let client = HTTPClient(
      baseURL: baseURL,
      transport: transport,
      sleep: { _ in throw CancellationError() }
    )

    await #expect(throws: NetworkError.cancelled) {
      try await client.send(HTTPRequest(path: "x"))
    }
    #expect(await transport.requestCount == 1)
  }
}

// MARK: - Test doubles

/// Serves scripted responses in order and counts requests.
actor FakeTransport: HTTPTransport {
  enum Response: Sendable {
    case status(Int, body: String = "", headers: [String: String] = [:])
    case failure(URLError)
  }

  private var responses: [Response]
  private(set) var requestCount = 0

  init(_ responses: [Response]) {
    self.responses = responses
  }

  func data(for request: URLRequest) async throws -> (Data, URLResponse) {
    requestCount += 1
    guard !responses.isEmpty, let url = request.url else { throw URLError(.badServerResponse) }
    switch responses.removeFirst() {
    case .status(let code, let body, let headers):
      let response = HTTPURLResponse(url: url, statusCode: code, httpVersion: nil, headerFields: headers)!
      return (Data(body.utf8), response)
    case .failure(let error):
      throw error
    }
  }
}

/// Records requested sleep durations instead of sleeping.
actor SleepRecorder {
  private(set) var durations: [Duration] = []

  func record(_ duration: Duration) {
    durations.append(duration)
  }
}
