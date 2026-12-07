import AVKit
import Domain
import SwiftUI

/// Full-screen system player for a `PlaybackSource`.
///
/// Wraps `AVPlayerViewController` instead of SwiftUI's `VideoPlayer`: on tvOS the
/// controller brings the full system experience for free: transport bar, Siri
/// Remote scrubbing and skip gestures, the Info/Audio/Subtitles panels, and voice
/// commands like "skip ahead 15 seconds". Nothing here customizes those, so the
/// default controls and the Menu button keep working as people expect.
struct PlayerView: UIViewControllerRepresentable {
  let source: PlaybackSource
  /// Called with `(position, duration)` in seconds every few seconds while
  /// playing and once more when the player closes. Used to save watch progress.
  let onProgress: (TimeInterval, TimeInterval) -> Void

  /// How often progress is reported during playback. Frequent enough that a
  /// crash or purge loses little, rare enough not to churn storage.
  static let progressInterval: TimeInterval = 10

  func makeCoordinator() -> ProgressReporter {
    ProgressReporter(onProgress: onProgress)
  }

  func makeUIViewController(context: Context) -> AVPlayerViewController {
    let item = AVPlayerItem(url: source.url)
    // The stream has no embedded title; this makes the player's title view and
    // Info panel show the selected title instead of nothing.
    item.externalMetadata = [Self.titleMetadata(source.title)]

    let player = AVPlayer(playerItem: item)
    if source.startPosition > 0 {
      player.seek(to: CMTime(seconds: source.startPosition, preferredTimescale: 600))
    }
    context.coordinator.attach(to: player, interval: Self.progressInterval)

    let controller = AVPlayerViewController()
    controller.player = player
    controller.view.accessibilityIdentifier = "player"
    player.play()
    return controller
  }

  func updateUIViewController(_ controller: AVPlayerViewController, context: Context) {}

  /// Called when the player is dismissed: report the final position, then stop
  /// playback and release the stream right away instead of waiting for deallocation.
  static func dismantleUIViewController(_ controller: AVPlayerViewController, coordinator: ProgressReporter) {
    coordinator.detach()
    controller.player?.pause()
    controller.player = nil
  }

  private static func titleMetadata(_ title: String) -> AVMetadataItem {
    let item = AVMutableMetadataItem()
    item.identifier = .commonIdentifierTitle
    item.value = title as NSString
    // "und": undefined language, as the title isn't localized.
    item.extendedLanguageTag = "und"
    return item
  }
}

/// Observes an `AVPlayer` and reports its position periodically and on detach.
@MainActor
final class ProgressReporter {
  private let onProgress: (TimeInterval, TimeInterval) -> Void
  private weak var player: AVPlayer?
  private var timeObserver: Any?

  init(onProgress: @escaping (TimeInterval, TimeInterval) -> Void) {
    self.onProgress = onProgress
  }

  func attach(to player: AVPlayer, interval: TimeInterval) {
    self.player = player
    timeObserver = player.addPeriodicTimeObserver(
      forInterval: CMTime(seconds: interval, preferredTimescale: 600),
      queue: .main
    ) { [weak self] _ in
      // Delivered on the main queue, as requested above.
      MainActor.assumeIsolated { self?.report() }
    }
  }

  func detach() {
    report()
    if let player, let timeObserver {
      player.removeTimeObserver(timeObserver)
    }
    timeObserver = nil
    player = nil
  }

  private func report() {
    guard let player, let item = player.currentItem else { return }
    let position = player.currentTime().seconds
    let duration = item.duration.seconds
    // Duration is indefinite until the stream's playlist has loaded.
    guard position.isFinite, duration.isFinite, duration > 0 else { return }
    onProgress(position, duration)
  }
}
