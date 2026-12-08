#if os(iOS)
import Domain
import SwiftUI

/// The full-screen player as presented on iOS: the system player under a slim
/// bar with a close button.
///
/// `AVPlayerViewController` embedded in a SwiftUI full-screen cover shows no Done
/// button, so the shell provides one. It sits above the video rather than over
/// it, so it can't collide with any of the system's controls.
struct PlayerScreen: View {
  let source: PlaybackSource
  let onProgress: (TimeInterval, TimeInterval) -> Void

  @Environment(\.dismiss) private var dismiss

  var body: some View {
    VStack(spacing: 0) {
      HStack {
        Button {
          dismiss()
        } label: {
          Image(systemName: "xmark")
            .font(.headline)
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
        }
        .tint(.white)
        .accessibilityLabel("Close")
        .accessibilityIdentifier("player.close")
        Spacer()
      }
      .padding(.horizontal, 8)

      PlayerView(source: source, onProgress: onProgress)
        .ignoresSafeArea(edges: .bottom)
    }
    .background(Color.black)
  }
}
#endif
