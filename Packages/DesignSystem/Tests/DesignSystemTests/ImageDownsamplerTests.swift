import Foundation
import Testing
@testable import DesignSystem

struct ImageDownsamplerTests {
  @Test func longestSideIsLimitedAndAspectRatioKept() throws {
    let data = try makePNGData(width: 1000, height: 1500)

    let image = try #require(ImageDownsampler.downsample(data, maxPixelSize: 300))

    #expect(image.height == 300)
    #expect(image.width == 200)
  }

  @Test func returnsNilForNonImageData() {
    #expect(ImageDownsampler.downsample(Data("not an image".utf8), maxPixelSize: 300) == nil)
  }
}
