import Domain
import Features
import SwiftUI
import os

/// Navigation shell for tvOS: a top tab bar (Home, Search), each tab with its own
/// navigation stack pushing Detail, and the player presented full screen over everything.
///
/// Navigation lives in the app target, not in Features: screens only report
/// intents (`onSelect`, `onPlay`) and the shell decides where they lead.
///
/// tvOS behavior worth knowing:
/// - The tab bar sits at the top of the screen; swiping up from a tab's content
///   reaches it, and moving focus across it switches tabs (no click needed).
/// - Each tab keeps its own stack, so switching tabs doesn't lose your place.
/// - Menu pops the current stack; on a tab's root it moves focus to the tab bar,
///   and from there it leaves the app. All system behavior, nothing overridden.
struct RootView: View {
  private enum Tab: Hashable {
    case home
    case search
  }

  /// One presentation of the player; a new identity each time so playing the
  /// same title twice still presents a fresh player.
  private struct PlaybackSession: Identifiable {
    let id = UUID()
    let source: PlaybackSource
  }

  let homeViewModel: HomeViewModel
  let searchViewModel: SearchViewModel
  let detailRepository: any MediaDetailRepository
  let playbackSourceProvider: any PlaybackSourceProvider

  @State private var selectedTab: Tab = .home
  @State private var homePath: [MediaItem] = []
  @State private var searchPath: [MediaItem] = []
  @State private var playback: PlaybackSession?

  private let logger = Logger(subsystem: "MiniStreamer", category: "Playback")

  var body: some View {
    TabView(selection: $selectedTab) {
      NavigationStack(path: $homePath) {
        HomeView(viewModel: homeViewModel) { item in
          homePath.append(item)
        }
        .navigationDestination(for: MediaItem.self, destination: detail)
      }
      .tabItem { Label("Home", systemImage: "house") }
      .tag(Tab.home)

      NavigationStack(path: $searchPath) {
        SearchView(viewModel: searchViewModel) { item in
          searchPath.append(item)
        }
        .navigationDestination(for: MediaItem.self, destination: detail)
      }
      .tabItem { Label("Search", systemImage: "magnifyingglass") }
      .tag(Tab.search)
    }
    .fullScreenCover(item: $playback) { session in
      PlayerView(source: session.source)
        .ignoresSafeArea()
    }
  }

  private func detail(for item: MediaItem) -> some View {
    DetailView(
      viewModel: DetailViewModel(item: item, repository: detailRepository),
      onPlay: { play(item) }
    )
  }

  private func play(_ item: MediaItem) {
    Task {
      do {
        // Resuming from saved progress comes with watch progress (roadmap step 5b).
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
