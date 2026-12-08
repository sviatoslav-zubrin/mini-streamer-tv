import AVFoundation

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
