import Domain
import Foundation
import Observation

/// Drives the Home screen. Platform-agnostic: focus handling lives in the views.
@Observable @MainActor
public final class HomeViewModel {
  public enum State: Equatable {
    case idle
    case loading
    case loaded(HomeFeed)
    case failed(RepositoryError)
  }

  public enum Intent: Equatable {
    /// The user picked a title (card or banner).
    case select(MediaID)
  }

  public private(set) var state: State = .idle
  /// Last title the user selected; the view uses it to restore focus after returning from Detail.
  public private(set) var lastSelectedItemID: MediaID?

  /// The profile's started titles; empty hides the row.
  public private(set) var continueWatching: [ContinueWatchingEntry] = []
  /// The profile's saved titles; empty hides the row.
  public private(set) var myList: [MediaItem] = []

  private let repository: any HomeRepository
  private let myListRepository: any MyListRepository
  private let watchProgressRepository: any WatchProgressRepository
  private let profileID: UUID

  public init(
    repository: any HomeRepository,
    myList: any MyListRepository,
    watchProgress: any WatchProgressRepository,
    profileID: UUID
  ) {
    self.repository = repository
    self.myListRepository = myList
    self.watchProgressRepository = watchProgress
    self.profileID = profileID
  }

  /// Loads the feed unless it's already loading or loaded. Call from `.task` so
  /// leaving the screen cancels the load; calling again after a failure retries.
  public func load() async {
    switch state {
    case .loading, .loaded:
      return
    case .idle, .failed:
      break
    }

    state = .loading
    do {
      state = .loaded(try await repository.homeFeed())
    } catch .cancelled {
      // The view went away mid-load; start over next time it appears.
      state = .idle
    } catch {
      state = .failed(error)
    }
  }

  /// Reloads Continue Watching and My List from local storage. Unlike the feed,
  /// these change while the app runs (Detail, player), so call this every time
  /// Home appears. Storage errors keep the rows as they were.
  public func refreshPersonalRows() async {
    async let continueWatching = try? watchProgressRepository.continueWatching(for: profileID)
    async let myList = try? myListRepository.items(for: profileID)

    if let entries = await continueWatching {
      self.continueWatching = entries
    }
    if let items = await myList {
      self.myList = items
    }
  }

  public func send(_ intent: Intent) {
    switch intent {
    case .select(let id):
      lastSelectedItemID = id
    }
  }
}
