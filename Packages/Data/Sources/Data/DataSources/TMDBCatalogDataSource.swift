import Foundation
import Networking

/// Live TMDB v3 API. Same DTOs as the fixtures, so repositories and mappers
/// don't know which source they're talking to.
struct TMDBCatalogDataSource: CatalogDataSource {
  static let baseURL = URL(string: "https://api.themoviedb.org/3/")

  private let client: HTTPClient
  private let language: String

  /// - Parameter language: TMDB `language` parameter. The UI is English-only
  ///   for now, so titles and overviews are requested in English too.
  init(client: HTTPClient, language: String = "en-US") {
    self.client = client
    self.language = language
  }

  /// Client for TMDB with the v4 read access token as a bearer header
  /// (`HTTPClient` never logs headers).
  static func client(accessToken: String, transport: any HTTPTransport = URLSessionTransport()) -> HTTPClient? {
    guard let baseURL else { return nil }
    return HTTPClient(
      baseURL: baseURL,
      transport: transport,
      defaultHeaders: ["Authorization": "Bearer \(accessToken)"]
    )
  }

  func trending() async throws -> PagedResponseDTO<TrendingItemDTO> {
    try await get("trending/all/week")
  }

  func popularMovies() async throws -> PagedResponseDTO<MovieDTO> {
    try await get("movie/popular")
  }

  func topRatedTVShows() async throws -> PagedResponseDTO<TVShowDTO> {
    try await get("tv/top_rated")
  }

  func discoverMovies(genreID: Int) async throws -> PagedResponseDTO<MovieDTO> {
    try await get(
      "discover/movie",
      query: ["with_genres": String(genreID), "sort_by": "popularity.desc", "include_adult": "false"]
    )
  }

  func movieGenres() async throws -> GenreListDTO {
    try await get("genre/movie/list")
  }

  func movieDetail(id: Int) async throws -> MovieDetailDTO {
    try await get("movie/\(id)", query: ["append_to_response": "credits"])
  }

  func tvShowDetail(id: Int) async throws -> TVShowDetailDTO {
    try await get("tv/\(id)", query: ["append_to_response": "credits"])
  }

  func search(query: String, page: Int) async throws -> PagedResponseDTO<TrendingItemDTO> {
    try await get(
      "search/multi",
      query: ["query": query, "page": String(page), "include_adult": "false"]
    )
  }

  func imageConfiguration() async throws -> ImageConfigurationDTO {
    try await get("configuration", includeLanguage: false)
  }

  private func get<T: Decodable>(
    _ path: String,
    query: [String: String] = [:],
    includeLanguage: Bool = true
  ) async throws -> T {
    var items = query
    if includeLanguage { items["language"] = language }
    let request = HTTPRequest(
      path: path,
      // Sorted for stable URLs (logs, caching, tests).
      query: items.sorted { $0.key < $1.key }.map { URLQueryItem(name: $0.key, value: $0.value) }
    )
    let data = try await client.send(request)
    return try JSONDecoder.tmdb().decode(T.self, from: data)
  }
}
