import Foundation

/// TMDB `configuration`: where images live and which sizes exist.
struct ImageConfigurationDTO: Decodable, Sendable, Equatable {
  struct Images: Decodable, Sendable, Equatable {
    let secureBaseUrl: String
    let posterSizes: [String]
    let backdropSizes: [String]
    let logoSizes: [String]
    let profileSizes: [String]
  }

  let images: Images
}
