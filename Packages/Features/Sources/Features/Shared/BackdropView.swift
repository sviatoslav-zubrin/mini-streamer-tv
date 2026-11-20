import DesignSystem
import Domain
import SwiftUI

/// Wide artwork filling its container, faded into the background at the bottom
/// so text drawn on top stays readable. Used behind the Home banner and the Detail header.
struct BackdropView: View {
  let asset: ImageAsset?

  @Environment(\.imageURLResolver) private var resolver
  @Environment(\.displayScale) private var displayScale

  var body: some View {
    GeometryReader { proxy in
      RemoteImage(
        url: resolver.url(for: asset, pointWidth: proxy.size.width, displayScale: displayScale),
        size: proxy.size
      ) {
        Rectangle().fill(Palette.placeholder)
      }
      .overlay { Rectangle().fill(Palette.scrim) }
    }
    .accessibilityHidden(true)
  }
}
