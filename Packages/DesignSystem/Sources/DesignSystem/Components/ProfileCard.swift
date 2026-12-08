import SwiftUI

/// A person card: round photo with name and subtitle underneath (e.g. cast).
///
/// On tvOS only the photo shows the focus effect (scale, ring, shadow) and the
/// name brightens. `FocusableCard` doesn't fit here: it clips and outlines the
/// whole label, which would box the text in with the photo.
public struct ProfileCard: View {
  private let name: String
  private let subtitle: String
  private let imageURL: URL?
  private let action: () -> Void

  public init(name: String, subtitle: String, imageURL: URL?, action: @escaping () -> Void) {
    self.name = name
    self.subtitle = subtitle
    self.imageURL = imageURL
    self.action = action
  }

  public var body: some View {
    Button(action: action) {
      ProfileCardLabel(name: name, subtitle: subtitle, imageURL: imageURL)
    }
    // A custom style turns off the system focus effect so the label can draw its own.
    .buttonStyle(ProfileCardButtonStyle())
  }
}

private struct ProfileCardButtonStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .opacity(configuration.isPressed ? 0.8 : 1)
  }
}

private struct ProfileCardLabel: View {
  let name: String
  let subtitle: String
  let imageURL: URL?

  /// The enclosing button's focus; always `false` on iOS without a keyboard.
  @Environment(\.isFocused) private var isFocused
  @Environment(\.layoutMetrics) private var metrics

  var body: some View {
    let size = CGSize(width: metrics.castProfileSize, height: metrics.castProfileSize)

    VStack(spacing: 12) {
      RemoteImage(url: imageURL, size: size) {
        ProfilePlaceholder(name: name)
      }
      .clipShape(Circle())
      .overlay {
        Circle()
          .strokeBorder(Palette.focusBorder, lineWidth: 4)
          .opacity(isFocused ? 1 : 0)
      }
      .scaleEffect(isFocused ? metrics.focusScale : 1)
      .shadow(
        color: isFocused ? Palette.focusShadow : .clear,
        radius: isFocused ? 20 : 0,
        y: isFocused ? 12 : 0
      )
      .padding(.bottom, isFocused ? 8 : 0)

      VStack(spacing: 4) {
        Text(name)
          .font(Typography.profileName)
          .foregroundStyle(isFocused ? Palette.primaryText : Palette.secondaryText)
        Text(subtitle)
          .font(Typography.profileSubtitle)
          .foregroundStyle(Palette.secondaryText)
      }
      .lineLimit(1)
      .multilineTextAlignment(.center)
    }
    .frame(width: metrics.castCaptionWidth)
    .animation(.easeOut(duration: 0.18), value: isFocused)
    .accessibilityElement(children: .combine)
  }
}

#Preview {
  HStack(spacing: LayoutMetrics.platformDefault.cardSpacing) {
    ProfileCard(name: "Timothée Chalamet", subtitle: "Paul Atreides", imageURL: nil, action: {})
    ProfileCard(name: "Zendaya", subtitle: "Chani", imageURL: nil, action: {})
  }
  .padding(LayoutMetrics.platformDefault.focusOverflow)
  .background(Palette.background)
}
