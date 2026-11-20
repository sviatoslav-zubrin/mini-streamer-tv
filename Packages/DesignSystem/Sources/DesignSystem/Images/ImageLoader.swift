import CoreGraphics
import Foundation
import os

public enum ImageLoaderError: Error, Sendable {
  case badResponse
  case undecodable
}

/// Loads remote images, downsamples them to display size and keeps them in memory.
///
/// Only an in-memory cache: everything here can be re-downloaded, and on tvOS the
/// system may purge on-disk caches at any time anyway (URLSession's own HTTP cache
/// still applies). Create one instance in the app's composition root and inject it
/// with `.environment(\.imageLoader, …)`.
public final class ImageLoader: Sendable {
  private let session: URLSession
  private let cache: ImageCache
  private let logger = Logger(subsystem: "MiniStreamer", category: "ImageLoader")

  public init(session: URLSession = .shared, cacheCountLimit: Int = 300) {
    self.session = session
    self.cache = ImageCache(countLimit: cacheCountLimit)
  }

  /// Returns the image at `url`, with its longest side at most `maxPixelSize`.
  ///
  /// Honors task cancellation: when a lazy cell scrolls off screen its `.task`
  /// is cancelled, which cancels the download here.
  @concurrent
  public func image(for url: URL, maxPixelSize: Int) async throws -> CGImage {
    let key = "\(maxPixelSize)|\(url.absoluteString)"
    if let cached = cache.image(forKey: key) {
      return cached
    }

    let (data, response) = try await session.data(from: url)
    if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
      logger.debug("Image request failed with status \(http.statusCode)")
      throw ImageLoaderError.badResponse
    }
    try Task.checkCancellation()

    guard let image = ImageDownsampler.downsample(data, maxPixelSize: maxPixelSize) else {
      logger.debug("Image data could not be decoded")
      throw ImageLoaderError.undecodable
    }
    cache.insert(image, forKey: key)
    return image
  }
}

/// `NSCache` is documented as thread-safe, so sharing it across tasks is fine;
/// it isn't annotated `Sendable`, hence the `@unchecked`.
private final class ImageCache: @unchecked Sendable {
  private let storage = NSCache<NSString, CGImage>()

  init(countLimit: Int) {
    storage.countLimit = countLimit
  }

  func image(forKey key: String) -> CGImage? {
    storage.object(forKey: key as NSString)
  }

  func insert(_ image: CGImage, forKey key: String) {
    storage.setObject(image, forKey: key as NSString)
  }
}
