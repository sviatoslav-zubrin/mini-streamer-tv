import Domain
import Foundation

/// Plays Apple's public HLS sample stream for every title.
///
/// TMDB provides metadata only, no video, so all titles map to the same stream.
/// This is the one place that knows the stream's location; swap it here (or inject
/// a different provider) to play something else.
struct SampleStreamPlaybackSourceProvider: PlaybackSourceProvider {
  /// Apple's "Advanced stream" HEVC/H.264 example: multiple bitrates, subtitles
  /// and alternate audio, so AVKit's transport and track menus have content.
  static let defaultStream: URLComponents = {
    var components = URLComponents()
    components.scheme = "https"
    components.host = "devstreaming-cdn.apple.com"
    components.path = "/videos/streaming/examples/bipbop_adv_example_hevc/master.m3u8"
    return components
  }()

  private let stream: URLComponents

  init(stream: URLComponents = Self.defaultStream) {
    self.stream = stream
  }

  func playbackSource(
    for mediaID: MediaID,
    title: String,
    startPosition: TimeInterval
  ) async throws(RepositoryError) -> PlaybackSource {
    guard let url = stream.url else { throw .invalidData }
    return PlaybackSource(url: url, title: title, startPosition: max(startPosition, 0))
  }
}
