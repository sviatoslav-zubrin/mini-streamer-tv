import Foundation

/// TMDB's envelope for paginated list endpoints.
struct PagedResponseDTO<Result: Decodable & Sendable>: Decodable, Sendable {
  let page: Int
  let results: [Result]
  let totalPages: Int
  let totalResults: Int
}

extension PagedResponseDTO: Equatable where Result: Equatable {}
