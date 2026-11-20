import Domain
import Foundation
import Testing
@testable import Data

struct TMDBImageURLResolverTests {
  private let resolver = TMDBImageURLResolver()

  @Test func buildsFullURL() {
    let url = resolver.url(for: ImageAsset(path: "/abc.jpg", kind: .poster), pixelWidth: 300)

    #expect(url?.absoluteString == "https://image.tmdb.org/t/p/w342/abc.jpg")
  }

  @Test(arguments: [
    (ImageAsset.Kind.poster, 250, "w342"),
    (.poster, 342, "w342"),
    (.poster, 500, "w500"),
    (.poster, 1000, "original"),
    (.backdrop, 1920, "original"),
    (.backdrop, 1000, "w1280"),
    (.profile, 100, "w185"),
  ])
  func picksSmallestSizeAtLeastRequested(kind: ImageAsset.Kind, pixelWidth: Int, expected: String) {
    #expect(TMDBImageURLResolver.size(for: kind, pixelWidth: pixelWidth) == expected)
  }
}
