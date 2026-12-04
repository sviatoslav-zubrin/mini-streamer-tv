import Domain
import Features
import SwiftUI
import os

/// Navigation shell for tvOS: Home at the root, Detail pushed on selection, and
/// the player presented full screen over everything.
///
/// Navigation lives in the app target, not in Features: screens only report
/// intents (`onSelect`, `onPlay`) and the shell decides where they lead. On tvOS
/// the Menu button pops the stack and closes the player automatically; nothing
/// here overrides it.
struct RootView: View {
  /// One presentation of the player; a new identity each time so playing the
  /// same title twice still presents a fresh player.
  private struct PlaybackSession: Identifiable {
    let id = UUID()
    let source: PlaybackSource
  }

  let homeViewModel: HomeViewModel
  let detailRepository: any MediaDetailRepository
  let playbackSourceProvider: any PlaybackSourceProvider

  @State private var path: [MediaItem] = []
  @State private var playback: PlaybackSession?

  private let logger = Logger(subsystem: "MiniStreamer", category: "Playback")

  var body: some View {
    NavigationStack(path: $path) {
      HomeView(viewModel: homeViewModel) { item in
        path.append(item)
      }
      .navigationDestination(for: MediaItem.self) { item in
        DetailView(
          viewModel: DetailViewModel(item: item, repository: detailRepository),
          onPlay: { play(item) }
        )
      }
    }
    .fullScreenCover(item: $playback) { session in
      PlayerView(source: session.source)
        .ignoresSafeArea()
    }
  }

  private func play(_ item: MediaItem) {
    Task {
      do {
        // Resuming from saved progress comes with watch progress (roadmap step 5).
        let source = try await playbackSourceProvider.playbackSource(
          for: item.id,
          title: item.title,
          startPosition: 0
        )
        playback = PlaybackSession(source: source)
      } catch {
        logger.error("Couldn't start playback: \(String(describing: error), privacy: .public)")
      }
    }
  }
}
