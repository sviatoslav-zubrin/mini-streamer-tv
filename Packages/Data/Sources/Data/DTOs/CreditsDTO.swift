import Foundation

/// TMDB credits, as embedded in detail responses via `append_to_response=credits`.
struct CreditsDTO: Decodable, Sendable, Equatable {
  struct CastDTO: Decodable, Sendable, Equatable {
    let id: Int
    let name: String
    let character: String?
    let profilePath: String?
    /// Billing order; lower is more prominent.
    let order: Int?
  }

  let cast: [CastDTO]
}
