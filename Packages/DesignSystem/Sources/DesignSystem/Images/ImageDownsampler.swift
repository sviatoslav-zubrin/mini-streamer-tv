import CoreGraphics
import Foundation
import ImageIO

/// Decodes image data straight to the size it will be displayed at.
///
/// Decoding a full-size TMDB poster and letting SwiftUI scale it down keeps the
/// full bitmap in memory; with dozens of cards on screen that adds up fast,
/// especially on Apple TV. ImageIO's thumbnail API decodes at the target size instead.
enum ImageDownsampler {
  /// Returns an image whose longest side is at most `maxPixelSize`, or `nil` if
  /// `data` isn't a decodable image.
  static func downsample(_ data: Data, maxPixelSize: Int) -> CGImage? {
    let sourceOptions = [kCGImageSourceShouldCache: false] as CFDictionary
    guard let source = CGImageSourceCreateWithData(data as CFData, sourceOptions) else {
      return nil
    }
    let thumbnailOptions = [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceShouldCacheImmediately: true,
      kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
    ] as CFDictionary
    return CGImageSourceCreateThumbnailAtIndex(source, 0, thumbnailOptions)
  }
}
