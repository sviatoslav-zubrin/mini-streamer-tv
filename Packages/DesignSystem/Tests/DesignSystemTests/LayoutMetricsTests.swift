import CoreGraphics
import Testing

@testable import DesignSystem

struct LayoutMetricsTests {
  @Test func picksTheTouchPresetForTheSizeClass() {
    #expect(LayoutMetrics.touch(.compact) == .compact)
    #expect(LayoutMetrics.touch(.regular) == .regular)
  }

  @Test(arguments: [LayoutSizeClass.compact, .regular])
  func shortScreensGetShorterHeaders(sizeClass: LayoutSizeClass) {
    let normal = LayoutMetrics.touch(sizeClass)
    let short = LayoutMetrics.touch(sizeClass, isShort: true)
    #expect(short.bannerHeight < normal.bannerHeight)
    #expect(short.detailHeaderMinHeight < normal.detailHeaderMinHeight)
    #expect(short.posterSize == normal.posterSize)
  }

  @Test func regularPostersAreBiggerThanCompactOnes() {
    #expect(LayoutMetrics.regular.posterSize.width > LayoutMetrics.compact.posterSize.width)
  }

  /// `swift test` runs on macOS, which takes the non-tvOS default.
  @Test func defaultsToCompactOutsideTVOS() {
    #expect(LayoutMetrics.platformDefault == .compact)
  }

  @Test func reservesFocusRoomOnlyWhereCardsGrow() {
    #expect(LayoutMetrics.tv.focusOverflow > 24)
    #expect(LayoutMetrics.compact.focusOverflow == 0)
    #expect(LayoutMetrics.regular.focusOverflow == 0)
  }
}
