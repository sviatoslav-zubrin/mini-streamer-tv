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
    /// The user picked a title (card or banner). Navigation to Detail comes later.
    case select(MediaID)
  }

  public private(set) var state: State = .idle
  /// Last title the user selected; the view uses it to restore focus after returning from Detail.
  public private(set) var lastSelectedItemID: MediaID?

  private let repository: any HomeRepository

  public init(repository: any HomeRepository) {
    self.repository = repository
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

  public func send(_ intent: Intent) {
    switch intent {
    case .select(let id):
      lastSelectedItemID = id
    }
  }
}
