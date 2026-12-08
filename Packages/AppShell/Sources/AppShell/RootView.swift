// Not macOS, see `AppRootView`.
#if os(tvOS) || os(iOS)
import Data
import Domain
import Features
import SwiftUI
import os

/// Navigation shell for both apps: a tab bar (Home, Search, About), each content tab with its own
/// navigation stack pushing Detail, and the player presented full screen over everything.
///
/// Navigation lives in the app shell, not in Features: screens only report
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
    case about
  }

  /// One presentation of the player; a new identity each time so playing the
  /// same title twice still presents a fresh player.
  private struct PlaybackSession: Identifiable {
    let id = UUID()
    let item: MediaItem
    let source: PlaybackSource
  }

  private let dependencies: AppDependencies
  private let profileID: UUID

  @State private var homeViewModel: HomeViewModel
  @State private var searchViewModel: SearchViewModel
  @State private var selectedTab: Tab = .home
  @State private var homePath: [MediaItem] = []
  @State private var searchPath: [MediaItem] = []
  @State private var playback: PlaybackSession?
  /// Latest progress write, so closing the player can wait for it before
  /// telling screens to refresh.
  @State private var pendingProgressSave: Task<Void, Never>?
  @State private var libraryRevision = 0

  private let logger = Logger(subsystem: "MiniStreamer", category: "Playback")

  init(dependencies: AppDependencies, profileID: UUID) {
    self.dependencies = dependencies
    self.profileID = profileID
    _homeViewModel = State(
      initialValue: HomeViewModel(
        repository: dependencies.homeRepository,
        myList: dependencies.library.myList,
        watchProgress: dependencies.library.watchProgress,
        profileID: profileID
      )
    )
    _searchViewModel = State(initialValue: SearchViewModel(repository: dependencies.searchRepository))
  }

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

      // Also where TMDB's required attribution lives.
      AboutView(info: .make(catalogSource: dependencies.catalogSource))
        .tabItem { Label("About", systemImage: "info.circle") }
        .tag(Tab.about)
    }
    .environment(\.libraryRevision, libraryRevision)
    .fullScreenCover(item: $playback, onDismiss: playerDidClose) { session in
      PlayerScreen(source: session.source) { position, duration in
        saveProgress(for: session.item, position: position, duration: duration)
      }
    }
  }

  private func detail(for item: MediaItem) -> some View {
    DetailView(
      viewModel: DetailViewModel(
        item: item,
        repository: dependencies.detailRepository,
        myList: dependencies.library.myList,
        watchProgress: dependencies.library.watchProgress,
        profileID: profileID
      ),
      onPlay: { startPosition in play(item, from: startPosition) }
    )
  }

  private func play(_ item: MediaItem, from startPosition: TimeInterval) {
    Task {
      do {
        let source = try await dependencies.playbackSourceProvider.playbackSource(
          for: item.id,
          title: item.title,
          startPosition: startPosition
        )
        playback = PlaybackSession(item: item, source: source)
      } catch {
        logger.error("Couldn't start playback: \(String(describing: error), privacy: .public)")
      }
    }
  }

  private func saveProgress(for item: MediaItem, position: TimeInterval, duration: TimeInterval) {
    let progress = WatchProgress(
      mediaID: item.id,
      profileID: profileID,
      position: position,
      duration: duration,
      updatedAt: .now
    )
    let previous = pendingProgressSave
    let repository = dependencies.library.watchProgress
    // Chain writes so they land in order even if one is slow.
    pendingProgressSave = Task {
      await previous?.value
      do {
        try await repository.save(progress, item: item)
      } catch {
        logger.error("Couldn't save progress: \(String(describing: error), privacy: .public)")
      }
    }
  }

  /// After the player closes: wait for the last progress write, then let Detail
  /// and Home refresh (Resume button, Continue Watching).
  private func playerDidClose() {
    let pending = pendingProgressSave
    Task {
      await pending?.value
      libraryRevision += 1
    }
  }
}
#endif
