import Foundation
import Testing
@testable import DesignSystem

/// Uses `file://` URLs, which URLSession loads like any other URL, so no network
/// or URLProtocol stub is needed.
struct ImageLoaderTests {
  private func writeTemporaryPNG(width: Int, height: Int) throws -> URL {
    let url = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString)
      .appendingPathExtension("png")
    try makePNGData(width: width, height: height).write(to: url)
    return url
  }

  @Test func loadsAndDownsamples() async throws {
    let url = try writeTemporaryPNG(width: 600, height: 900)
    defer { try? FileManager.default.removeItem(at: url) }

    let image = try await ImageLoader().image(for: url, maxPixelSize: 450)

    #expect(image.height == 450)
    #expect(image.width == 300)
  }

  @Test func secondLoadIsServedFromCache() async throws {
    let url = try writeTemporaryPNG(width: 600, height: 900)
    let loader = ImageLoader()
    _ = try await loader.image(for: url, maxPixelSize: 450)

    // The file is gone, so only the cache can satisfy this request.
    try FileManager.default.removeItem(at: url)
    let image = try await loader.image(for: url, maxPixelSize: 450)

    #expect(image.height == 450)
  }

  @Test func cacheIsKeyedBySize() async throws {
    let url = try writeTemporaryPNG(width: 600, height: 900)
    let loader = ImageLoader()
    _ = try await loader.image(for: url, maxPixelSize: 450)
    try FileManager.default.removeItem(at: url)

    await #expect(throws: (any Error).self) {
      try await loader.image(for: url, maxPixelSize: 300)
    }
  }

  @Test func throwsForUndecodableData() async throws {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try Data("not an image".utf8).write(to: url)
    defer { try? FileManager.default.removeItem(at: url) }

    await #expect(throws: ImageLoaderError.self) {
      try await ImageLoader().image(for: url, maxPixelSize: 100)
    }
  }
}
