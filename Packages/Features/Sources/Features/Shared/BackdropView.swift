import DesignSystem
import Domain
import SwiftUI

/// Wide artwork filling its container. Used behind the Home banner and the Detail
/// header, where it fades into the background at the bottom so text drawn on top
/// stays readable; `showsScrim: false` shows it plain.
struct BackdropView: View {
  let asset: ImageAsset?
  var showsScrim = true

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
      .overlay {
        if showsScrim {
          Rectangle().fill(Palette.scrim)
        }
      }
    }
    .accessibilityHidden(true)
  }
}
