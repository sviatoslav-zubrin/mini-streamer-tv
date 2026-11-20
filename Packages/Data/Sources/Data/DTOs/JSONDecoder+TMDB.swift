import Foundation

extension JSONDecoder {
  /// Decoder configured for TMDB's snake_case JSON.
  static func tmdb() -> JSONDecoder {
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    return decoder
  }
}
