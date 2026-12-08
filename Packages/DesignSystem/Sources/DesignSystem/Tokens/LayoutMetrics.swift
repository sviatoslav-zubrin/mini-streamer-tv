import SwiftUI

/// How much horizontal room a touch layout has. Our own type because SwiftUI's
/// `UserInterfaceSizeClass` doesn't exist on macOS.
public enum LayoutSizeClass: Sendable {
  /// iPhone, and iPad in a narrow split-view or slide-over window.
  case compact
  /// A full-width iPad window.
  case regular
}

/// Sizes and spacing for one kind of screen. Views read it from
/// `\.layoutMetrics` instead of hard-coding numbers.
public struct LayoutMetrics: Equatable, Sendable {
  public let screenHorizontalInset: CGFloat
  public let screenVerticalInset: CGFloat

  public let posterSize: CGSize
  public let cardSpacing: CGFloat
  public let rowSpacing: CGFloat
  public let rowTitleSpacing: CGFloat
  public private(set) var bannerHeight: CGFloat
  public let bannerTextMaxWidth: CGFloat

  /// How much a focused card grows; 1 on touch screens, which show no focus.
  public let focusScale: CGFloat

  public let castProfileSize: CGFloat
  /// Room for two lines of name/character under a cast photo.
  public let castCaptionWidth: CGFloat

  public private(set) var detailHeaderMinHeight: CGFloat
  public let detailTextMaxWidth: CGFloat
  public let detailButtonSpacing: CGFloat
  public let detailSectionSpacing: CGFloat

  /// Vertical room inside a carousel so a scaled-up card and its shadow aren't
  /// cut off. None is needed where cards don't grow.
  public var focusOverflow: CGFloat {
    focusScale > 1 ? posterSize.height * (focusScale - 1) / 2 + 24 : 0
  }

  /// tvOS, 10-foot UI: a 1920×1080 pt canvas viewed from across the room, so
  /// cards, gaps and insets are much larger than on touch screens.
  public static let tv = LayoutMetrics(
    // Apple's recommended tvOS safe area: TVs may crop (overscan) the screen
    // edges, so text and the first card start this far in from left and right.
    screenHorizontalInset: 80,
    screenVerticalInset: 60,
    posterSize: CGSize(width: 250, height: 375),
    cardSpacing: 40,
    rowSpacing: 60,
    rowTitleSpacing: 16,
    bannerHeight: 760,
    bannerTextMaxWidth: 900,
    // Large enough to read from the couch, small enough not to overlap the
    // neighbouring cards at `cardSpacing`.
    focusScale: 1.1,
    castProfileSize: 180,
    castCaptionWidth: 220,
    // Tall enough that backdrop, text and buttons fill the first screen, leaving
    // the cast row title peeking in as a hint to scroll down.
    detailHeaderMinHeight: 820,
    detailTextMaxWidth: 1100,
    detailButtonSpacing: 24,
    detailSectionSpacing: 40
  )

  public static let compact = LayoutMetrics(
    screenHorizontalInset: 20,
    screenVerticalInset: 16,
    // Narrow enough for three posters across current iPhones in the search grid.
    posterSize: CGSize(width: 110, height: 165),
    cardSpacing: 12,
    rowSpacing: 28,
    rowTitleSpacing: 8,
    bannerHeight: 420,
    bannerTextMaxWidth: 600,
    focusScale: 1,
    castProfileSize: 80,
    castCaptionWidth: 100,
    detailHeaderMinHeight: 420,
    detailTextMaxWidth: 600,
    detailButtonSpacing: 12,
    detailSectionSpacing: 20
  )

  public static let regular = LayoutMetrics(
    screenHorizontalInset: 32,
    screenVerticalInset: 24,
    posterSize: CGSize(width: 160, height: 240),
    cardSpacing: 20,
    rowSpacing: 36,
    rowTitleSpacing: 12,
    bannerHeight: 520,
    bannerTextMaxWidth: 600,
    focusScale: 1,
    castProfileSize: 120,
    castCaptionWidth: 140,
    detailHeaderMinHeight: 420,
    detailTextMaxWidth: 600,
    detailButtonSpacing: 16,
    detailSectionSpacing: 32
  )

  /// The touch preset for a size class.
  ///
  /// - Parameter isShort: The height is compact (an iPhone in landscape), where
  ///   the normal banner and header would be taller than the screen.
  public static func touch(_ sizeClass: LayoutSizeClass, isShort: Bool = false) -> LayoutMetrics {
    var metrics: LayoutMetrics =
      switch sizeClass {
      case .compact: .compact
      case .regular: .regular
      }
    if isShort {
      metrics.bannerHeight = 280
      metrics.detailHeaderMinHeight = 280
    }
    return metrics
  }

  /// Used until a screen says otherwise.
  public static var platformDefault: LayoutMetrics {
    #if os(tvOS)
      .tv
    #else
      .compact
    #endif
  }
}

#if os(iOS)
  extension LayoutSizeClass {
    /// An unknown size class counts as compact, the layout that fits anywhere.
    public init(_ sizeClass: UserInterfaceSizeClass?) {
      self = sizeClass == .regular ? .regular : .compact
    }
  }
#endif

extension EnvironmentValues {
  /// Sizes for the current screen. Touch screens set it from their size class.
  @Entry public var layoutMetrics: LayoutMetrics = .platformDefault
}
