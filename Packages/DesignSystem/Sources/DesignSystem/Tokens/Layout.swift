import CoreGraphics

/// Layout constants that are the same everywhere. Sizes that depend on the
/// platform or the width of the window live in `LayoutMetrics`.
public enum Layout {
  public static let cardCornerRadius: CGFloat = 12
  /// Height of third-party logos in attributions (e.g. TMDB on About).
  public static let attributionLogoHeight: CGFloat = 60
  public static let progressBarHeight: CGFloat = 6
}
