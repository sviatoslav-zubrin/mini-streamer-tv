import SwiftUI

/// A tappable card with the app's focus effect: on tvOS the focused card grows,
/// gets a light border and casts a shadow.
///
/// Why custom instead of the system `.buttonStyle(.card)`: the system style adds
/// its own lift/parallax effect and background, which we can't tune to match the
/// rest of the design. Any `Button` with a custom `ButtonStyle` gets no system
/// focus effect on tvOS, so this style is fully responsible for showing focus.
public struct FocusableCard<Content: View>: View {
  private let action: () -> Void
  private let content: Content

  public init(action: @escaping () -> Void, @ViewBuilder content: () -> Content) {
    self.action = action
    self.content = content()
  }

  public var body: some View {
    Button(action: action) { content }
      .buttonStyle(FocusableCardButtonStyle())
  }
}

public struct FocusableCardButtonStyle: ButtonStyle {
  public init() {}

  public func makeBody(configuration: Configuration) -> some View {
    FocusableCardBody(configuration: configuration)
  }
}

private struct FocusableCardBody: View {
  let configuration: ButtonStyleConfiguration

  /// Focus of the nearest focusable ancestor, which here is the button itself.
  /// Always `false` on iOS without a keyboard, so iOS only gets press feedback.
  @Environment(\.isFocused) private var isFocused
  @Environment(\.layoutMetrics) private var metrics

  var body: some View {
    let shape = RoundedRectangle(cornerRadius: Layout.cardCornerRadius, style: .continuous)

    configuration.label
      .clipShape(shape)
      .overlay {
        shape.strokeBorder(Palette.focusBorder, lineWidth: 4)
          .opacity(isFocused ? 1 : 0)
      }
      .scaleEffect(scale)
      // Touch feedback: without focus, dimming is the only sign of a press.
      .opacity(configuration.isPressed && !isFocused ? 0.7 : 1)
      .shadow(
        color: isFocused ? Palette.focusShadow : .clear,
        radius: isFocused ? 24 : 0,
        y: isFocused ? 16 : 0
      )
      .animation(.easeOut(duration: 0.18), value: isFocused)
      .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
  }

  private var scale: CGFloat {
    if configuration.isPressed { return 1.0 }
    return isFocused ? metrics.focusScale : 1.0
  }
}

#Preview {
  HStack(spacing: LayoutMetrics.platformDefault.cardSpacing) {
    ForEach(0..<3) { index in
      FocusableCard(action: {}) {
        PosterPlaceholder(title: "Card \(index + 1)")
          .frame(width: LayoutMetrics.platformDefault.posterSize.width, height: LayoutMetrics.platformDefault.posterSize.height)
      }
    }
  }
  .padding(LayoutMetrics.platformDefault.focusOverflow)
  .background(Palette.background)
}
