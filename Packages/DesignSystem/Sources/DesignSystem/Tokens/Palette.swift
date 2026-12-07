import SwiftUI

/// App colors. The app uses a dark theme regardless of system appearance,
/// like most streaming apps, so artwork stands out.
public enum Palette {
  public static let background = Color(white: 0.06)
  public static let primaryText = Color.white
  public static let secondaryText = Color.white.opacity(0.7)

  public static let focusBorder = Color.white.opacity(0.9)
  public static let focusShadow = Color.black.opacity(0.6)

  public static let progressTrack = Color.white.opacity(0.3)
  public static let progressFill = Color.white

  public static let placeholder = LinearGradient(
    colors: [Color(white: 0.22), Color(white: 0.12)],
    startPoint: .top,
    endPoint: .bottom
  )

  /// Fades artwork into the background so overlaid text stays readable.
  public static let scrim = LinearGradient(
    colors: [.clear, background.opacity(0.7), background],
    startPoint: .top,
    endPoint: .bottom
  )
}
