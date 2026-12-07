import CoreGraphics

/// Shared layout constants. Views should use these instead of hard-coded numbers.
public enum Layout {
  #if os(tvOS)
  // 10-foot UI: tvOS renders a 1920×1080 pt canvas viewed from across the room,
  // so cards, gaps and insets are much larger than on iOS.

  /// Apple's recommended tvOS safe area: TVs may crop (overscan) the screen edges,
  /// so text and the first card start this far in from the left/right edge.
  public static let screenHorizontalInset: CGFloat = 80
  public static let screenVerticalInset: CGFloat = 60

  public static let posterSize = CGSize(width: 250, height: 375)
  public static let cardSpacing: CGFloat = 40
  public static let rowSpacing: CGFloat = 60
  public static let rowTitleSpacing: CGFloat = 16
  public static let bannerHeight: CGFloat = 760
  public static let bannerTextMaxWidth: CGFloat = 900

  /// How much a focused card grows. Large enough to read from the couch, small
  /// enough not to overlap the neighbouring cards at `cardSpacing`.
  public static let focusScale: CGFloat = 1.1

  public static let castProfileSize: CGFloat = 180
  /// Room for two lines of name/character under a cast photo.
  public static let castCaptionWidth: CGFloat = 220

  /// Detail header: tall enough that backdrop, text and buttons fill the first screen,
  /// leaving the cast row title peeking in as a hint to scroll down.
  public static let detailHeaderMinHeight: CGFloat = 820
  public static let detailTextMaxWidth: CGFloat = 1100
  public static let detailButtonSpacing: CGFloat = 24
  public static let detailSectionSpacing: CGFloat = 40
  #else
  public static let screenHorizontalInset: CGFloat = 20
  public static let screenVerticalInset: CGFloat = 16

  public static let posterSize = CGSize(width: 120, height: 180)
  public static let cardSpacing: CGFloat = 12
  public static let rowSpacing: CGFloat = 28
  public static let rowTitleSpacing: CGFloat = 8
  public static let bannerHeight: CGFloat = 420
  public static let bannerTextMaxWidth: CGFloat = 600

  public static let focusScale: CGFloat = 1.0

  public static let castProfileSize: CGFloat = 80
  public static let castCaptionWidth: CGFloat = 100

  public static let detailHeaderMinHeight: CGFloat = 420
  public static let detailTextMaxWidth: CGFloat = 600
  public static let detailButtonSpacing: CGFloat = 12
  public static let detailSectionSpacing: CGFloat = 20
  #endif

  public static let cardCornerRadius: CGFloat = 12
  /// Height of third-party logos in attributions (e.g. TMDB on About).
  public static let attributionLogoHeight: CGFloat = 60
  public static let progressBarHeight: CGFloat = 6

  /// Vertical room inside a carousel so a scaled-up card and its shadow aren't cut off.
  public static var focusOverflow: CGFloat {
    posterSize.height * (focusScale - 1) / 2 + 24
  }
}
