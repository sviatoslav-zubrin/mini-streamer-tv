import Foundation

/// Turns an `ImageAsset` into a loadable URL for the size a view displays it at.
///
/// Domain only declares this port; the implementation that knows the image
/// host and its available sizes lives in the Data layer.
public protocol ImageURLResolver: Sendable {
  /// Returns a URL for `asset` that is at least `pixelWidth` pixels wide where possible,
  /// or `nil` if the asset can't be resolved.
  ///
  /// Callers pass pixels (points × display scale), since only the view knows its display scale.
  func url(for asset: ImageAsset, pixelWidth: Int) -> URL?
}
