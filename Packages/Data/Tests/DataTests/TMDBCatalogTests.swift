import Domain
import Foundation
import Networking
import Testing
@testable import Data

/// Live TMDB source tested against a fake transport that serves the bundled
/// fixture JSON by path, so no network or real token is involved.
struct TMDBCatalogTests {
  private let token = "test-token"

  private func makeCatalog(_ transport: RoutingTransport) throws -> DataFactory.Catalog {
    try #require(DataFactory.tmdbCatalog(accessToken: token, transport: transport))
  }

  // MARK: Requests

  @Test func homeFeedRequestsExpectedEndpointsWithAuth() async throws {
    let transport = RoutingTransport.fixtures()

    let feed = try await makeCatalog(transport).home.homeFeed()

    // Same result as the fixture-backed repository: the DTOs and mapping are shared.
    #expect(feed.shelves.map(\.id) == ["trending", "popular-movies", "top-rated-series", "genre-28"])
    let urls = await transport.requests.compactMap(\.url?.absoluteString).sorted()
    #expect(
      urls == [
        "https://api.themoviedb.org/3/discover/movie?include_adult=false&language=en-US&sort_by=popularity.desc&with_genres=28",
        "https://api.themoviedb.org/3/genre/movie/list?language=en-US",
        "https://api.themoviedb.org/3/movie/popular?language=en-US",
        "https://api.themoviedb.org/3/trending/all/week?language=en-US",
        "https://api.themoviedb.org/3/tv/top_rated?language=en-US",
      ]
    )
    for request in await transport.requests {
      #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer test-token")
    }
  }

  @Test func detailUsesKindSpecificEndpointWithCredits() async throws {
    let transport = RoutingTransport.fixtures()
    let catalog = try makeCatalog(transport)

    let movie = try await catalog.detail.detail(for: MediaID(kind: .movie, value: 693134))
    let series = try await catalog.detail.detail(for: MediaID(kind: .series, value: 1396))

    #expect(movie.item.title == "Dune: Part Two")
    #expect(series.seasonCount == 5)
    let urls = await transport.requests.compactMap(\.url?.absoluteString)
    #expect(urls == [
      "https://api.themoviedb.org/3/movie/693134?append_to_response=credits&language=en-US",
      "https://api.themoviedb.org/3/tv/1396?append_to_response=credits&language=en-US",
    ])
  }

  @Test func searchSendsQueryAndPage() async throws {
    let transport = RoutingTransport.fixtures()

    let page = try await makeCatalog(transport).search.search(query: "dune part", page: 2)

    #expect(!page.items.isEmpty)
    #expect(
      await transport.requests.first?.url?.absoluteString
        == "https://api.themoviedb.org/3/search/multi?include_adult=false&language=en-US&page=2&query=dune%20part"
    )
  }

  // MARK: Errors

  @Test func unknownTitleIsNotFound() async throws {
    let transport = RoutingTransport.fixtures()

    await #expect(throws: RepositoryError.notFound) {
      try await makeCatalog(transport).detail.detail(for: MediaID(kind: .movie, value: 1))
    }
  }

  @Test func rejectedTokenIsUnavailable() async throws {
    let transport = RoutingTransport { _ in (401, Data(#"{"status_code":7}"#.utf8)) }

    await #expect(throws: RepositoryError.unavailable) {
      try await makeCatalog(transport).home.homeFeed()
    }
  }

  @Test func offlineIsUnavailable() async throws {
    let transport = RoutingTransport { _ in throw URLError(.notConnectedToInternet) }

    await #expect(throws: RepositoryError.unavailable) {
      try await makeCatalog(transport).search.search(query: "dune", page: 1)
    }
  }

  @Test func malformedJSONIsInvalidData() async throws {
    let transport = RoutingTransport { _ in (200, Data("not json".utf8)) }

    await #expect(throws: RepositoryError.invalidData) {
      try await makeCatalog(transport).detail.detail(for: MediaID(kind: .movie, value: 1))
    }
  }

  // MARK: Image configuration

  @Test func imageResolverUsesLiveConfiguration() async throws {
    let transport = RoutingTransport { request in
      #expect(request.url?.absoluteString == "https://api.themoviedb.org/3/configuration")
      return (200, Data(Self.configurationJSON.utf8))
    }

    let resolver = await DataFactory.tmdbImageURLResolver(accessToken: token, transport: transport)

    let url = resolver.url(for: ImageAsset(path: "/p.jpg", kind: .poster), pixelWidth: 300)
    #expect(url?.absoluteString == "https://images.example.org/t/p/w400/p.jpg")
  }

  @Test func imageResolverFallsBackToDefaultsOnFailure() async {
    let transport = RoutingTransport { _ in (401, Data()) }

    let resolver = await DataFactory.tmdbImageURLResolver(accessToken: token, transport: transport)

    let url = resolver.url(for: ImageAsset(path: "/p.jpg", kind: .poster), pixelWidth: 300)
    #expect(url?.absoluteString == "https://image.tmdb.org/t/p/w342/p.jpg")
  }

  @Test func configurationSkipsHeightAndOriginalSizes() throws {
    let dto = try JSONDecoder.tmdb().decode(ImageConfigurationDTO.self, from: Data(Self.configurationJSON.utf8))

    let configuration = try #require(TMDBImageURLResolver.ImageConfiguration(dto: dto))

    #expect(configuration.baseURL == "https://images.example.org/t/p/")
    #expect(configuration.widths[.poster] == [100, 400])
    #expect(configuration.widths[.profile] == [45])
  }

  private static let configurationJSON = """
    {"images": {
      "secure_base_url": "https://images.example.org/t/p",
      "poster_sizes": ["w400", "w100", "original"],
      "backdrop_sizes": ["w300", "original"],
      "logo_sizes": ["w45", "original"],
      "profile_sizes": ["w45", "h632", "original"]
    }}
    """
}

/// Answers requests via a handler and records them.
actor RoutingTransport: HTTPTransport {
  typealias Handler = @Sendable (URLRequest) throws -> (Int, Data)

  private let handler: Handler
  private(set) var requests: [URLRequest] = []

  init(handler: @escaping Handler) {
    self.handler = handler
  }

  func data(for request: URLRequest) async throws -> (Data, URLResponse) {
    requests.append(request)
    let (status, body) = try handler(request)
    let url = request.url ?? URL(fileURLWithPath: "/")
    guard let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil) else {
      throw URLError(.badServerResponse)
    }
    return (body, response)
  }

  /// Serves the Data package's fixture files for the matching TMDB paths; 404 otherwise.
  static func fixtures() -> RoutingTransport {
    RoutingTransport { request in
      let path = request.url?.path() ?? ""
      let name: String? =
        switch path {
        case "/3/trending/all/week": "trending_all_week"
        case "/3/movie/popular": "movie_popular"
        case "/3/tv/top_rated": "tv_top_rated"
        case "/3/discover/movie": "discover_movie_action"
        case "/3/genre/movie/list": "genre_movie_list"
        // The fixture trending list stands in for search results.
        case "/3/search/multi": "trending_all_week"
        default:
          if path.hasPrefix("/3/movie/") { "movie_detail_" + path.dropFirst("/3/movie/".count) }
          else if path.hasPrefix("/3/tv/") { "tv_detail_" + path.dropFirst("/3/tv/".count) }
          else { nil }
        }
      // Fixtures live in the Data target's resource bundle, not the test bundle.
      guard let name, let url = FixtureCatalogDataSource.fixturesBundle.url(forResource: name, withExtension: "json")
      else { return (404, Data(#"{"status_code":34}"#.utf8)) }
      return (200, try Data(contentsOf: url))
    }
  }
}
