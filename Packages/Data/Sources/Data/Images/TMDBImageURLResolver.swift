import Domain
import Foundation

/// Builds TMDB image URLs: `<base URL><size><path>`, e.g.
/// `https://image.tmdb.org/t/p/w342/abc.jpg`.
///
/// Base URL and sizes come from TMDB's `/configuration` endpoint when available
/// (`ImageConfiguration(dto:)`); `ImageConfiguration.default` mirrors its
/// documented values for fixtures and as a fallback. The image host needs no API key.
struct TMDBImageURLResolver: ImageURLResolver {
  struct ImageConfiguration: Sendable, Equatable {
    /// Ends with "/", e.g. "https://image.tmdb.org/t/p/".
    var baseURL: String
    /// Available pixel widths per image kind, ascending ("w342" → 342).
    var widths: [ImageAsset.Kind: [Int]]

    static let `default` = ImageConfiguration(
      baseURL: "https://image.tmdb.org/t/p/",
      widths: [
        .poster: [92, 154, 185, 342, 500, 780],
        .backdrop: [300, 780, 1280],
        .logo: [45, 92, 154, 185, 300, 500],
        .profile: [45, 185],
      ]
    )
  }

  private let configuration: ImageConfiguration

  init(configuration: ImageConfiguration = .default) {
    self.configuration = configuration
  }

  func url(for asset: ImageAsset, pixelWidth: Int) -> URL? {
    URL(string: configuration.baseURL + size(for: asset.kind, pixelWidth: pixelWidth) + asset.path)
  }

  /// The smallest width-based size at least `pixelWidth` wide, or `original`
  /// when the request is larger than every fixed size.
  func size(for kind: ImageAsset.Kind, pixelWidth: Int) -> String {
    let widths = configuration.widths[kind] ?? []
    guard let width = widths.first(where: { $0 >= pixelWidth }) else { return "original" }
    return "w\(width)"
  }

  /// Size for the default configuration; kept for tests and call sites that
  /// don't have a resolver instance.
  static func size(for kind: ImageAsset.Kind, pixelWidth: Int) -> String {
    TMDBImageURLResolver().size(for: kind, pixelWidth: pixelWidth)
  }
}

extension TMDBImageURLResolver.ImageConfiguration {
  /// From TMDB's `/configuration` response. Height-based ("h632") and "original"
  /// sizes are skipped; "original" is the fallback anyway.
  init?(dto: ImageConfigurationDTO) {
    let images = dto.images
    guard !images.secureBaseUrl.isEmpty else { return nil }
    let baseURL = images.secureBaseUrl.hasSuffix("/") ? images.secureBaseUrl : images.secureBaseUrl + "/"

    func widths(_ sizes: [String]) -> [Int] {
      sizes.compactMap { $0.hasPrefix("w") ? Int($0.dropFirst()) : nil }.sorted()
    }
    self.init(
      baseURL: baseURL,
      widths: [
        .poster: widths(images.posterSizes),
        .backdrop: widths(images.backdropSizes),
        .logo: widths(images.logoSizes),
        .profile: widths(images.profileSizes),
      ]
    )
  }
}
