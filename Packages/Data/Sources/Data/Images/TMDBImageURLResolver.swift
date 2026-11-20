import Domain
import Foundation

/// Builds TMDB image URLs: `https://image.tmdb.org/t/p/<size><path>`.
///
/// The host and size lists match TMDB's `/configuration` response. They're
/// hard-coded until the live client exists; then they can come from
/// `ImageConfigurationDTO`. The image host needs no API key.
struct TMDBImageURLResolver: ImageURLResolver {
  private let host: String

  init(host: String = "image.tmdb.org") {
    self.host = host
  }

  func url(for asset: ImageAsset, pixelWidth: Int) -> URL? {
    var components = URLComponents()
    components.scheme = "https"
    components.host = host
    components.path = "/t/p/\(Self.size(for: asset.kind, pixelWidth: pixelWidth))\(asset.path)"
    return components.url
  }

  /// The smallest width-based size at least `pixelWidth` wide, or `original`
  /// when the request is larger than every fixed size.
  static func size(for kind: ImageAsset.Kind, pixelWidth: Int) -> String {
    let widths = availableWidths[kind] ?? []
    guard let width = widths.first(where: { $0 >= pixelWidth }) else { return "original" }
    return "w\(width)"
  }

  private static let availableWidths: [ImageAsset.Kind: [Int]] = [
    .poster: [92, 154, 185, 342, 500, 780],
    .backdrop: [300, 780, 1280],
    .logo: [45, 92, 154, 185, 300, 500],
    .profile: [45, 185],
  ]
}
