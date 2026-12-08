import AVFoundation
import os

/// One-time process setup an app target runs at launch.
public enum AppSetup {
  /// `.playback` + `.moviePlayback` is the recommended setup for a video app:
  /// audio keeps playing with the Silent switch / other apps' audio rules, and the
  /// system tunes audio processing for film and TV content.
  @MainActor
  public static func configureAudioSession() {
    // `AVAudioSession` doesn't exist on macOS.
    #if os(iOS) || os(tvOS)
      do {
        try AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
      } catch {
        Logger(subsystem: "MiniStreamer", category: "Playback")
          .error("Couldn't configure audio session: \(String(describing: error), privacy: .public)")
      }
    #endif
  }
}
