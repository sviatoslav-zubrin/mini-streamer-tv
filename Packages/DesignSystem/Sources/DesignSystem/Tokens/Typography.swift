import SwiftUI

/// Text styles used across the app. Built on system text styles, which are
/// already sized for the platform (tvOS styles are much larger than iOS ones).
public enum Typography {
  public static let bannerTitle = Font.largeTitle.weight(.bold)
  public static let bannerMetadata = Font.callout.weight(.medium)
  public static let bannerOverview = Font.body
  public static let rowTitle = Font.title3.weight(.semibold)
  public static let placeholderTitle = Font.headline
}
