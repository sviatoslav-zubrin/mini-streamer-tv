#if os(tvOS)
import Domain
import SwiftUI

/// The full-screen player as presented on tvOS: just the system player.
///
/// There is deliberately no close button: the Menu button dismisses the
/// presentation, which is what people expect on the Siri Remote.
struct PlayerScreen: View {
  let source: PlaybackSource
  let onProgress: (TimeInterval, TimeInterval) -> Void

  var body: some View {
    PlayerView(source: source, onProgress: onProgress)
      .ignoresSafeArea()
  }
}
#endif
