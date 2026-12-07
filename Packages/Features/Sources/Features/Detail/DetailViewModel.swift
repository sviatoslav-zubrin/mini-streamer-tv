import Domain
import Foundation
import Observation

/// Drives the Detail screen. Starts with the summary the previous screen already
/// had, so Detail shows something immediately, then loads the full detail.
/// Platform-agnostic: focus and remote input live in the views.
@Observable @MainActor
public final class DetailViewModel {
  public enum State: Equatable {
    case idle
    case loading
    case loaded(MediaDetail)
    case failed(RepositoryError)
  }

  public private(set) var state: State = .idle
  public private(set) var isInMyList = false
  /// Where to resume playback; `nil` when the title wasn't started or was finished.
  public private(set) var resumePosition: TimeInterval?

  private let summary: MediaItem
  private let repository: any MediaDetailRepository
  private let myList: any MyListRepository
  private let watchProgress: any WatchProgressRepository
  private let profileID: UUID
  private let locale: Locale

  /// - Parameter locale: Used to format runtime and rating; injectable for tests.
  public init(
    item: MediaItem,
    repository: any MediaDetailRepository,
    myList: any MyListRepository,
    watchProgress: any WatchProgressRepository,
    profileID: UUID,
    locale: Locale = .autoupdatingCurrent
  ) {
    self.summary = item
    self.repository = repository
    self.myList = myList
    self.watchProgress = watchProgress
    self.profileID = profileID
    self.locale = locale
  }

  public var canResume: Bool { resumePosition != nil }

  /// The loaded detail, if any.
  public var detail: MediaDetail? {
    if case .loaded(let detail) = state { detail } else { nil }
  }

  /// Best available summary: the loaded one (may have fresher artwork/text), else the initial one.
  public var item: MediaItem {
    detail?.item ?? summary
  }

  public var tagline: String? { detail?.tagline }
  public var cast: [CastMember] { detail?.cast ?? [] }
  public var isLoading: Bool { state == .loading }

  /// A failure worth telling the user about. `notFound` isn't one: it just means
  /// there are no extra details for this title, and the summary is all we show.
  public var loadError: RepositoryError? {
    guard case .failed(let error) = state, error != .notFound else { return nil }
    return error
  }

  /// e.g. "2024 · 2h 46m · Science Fiction, Adventure · ★ 8.1", or for series
  /// "2023 · 2 Seasons · Drama · ★ 8.6". Uses whatever is known so far.
  public var metadata: String {
    var parts: [String] = []
    if let year = item.releaseYear {
      parts.append(String(year))
    }
    if let seasons = detail?.seasonCount {
      // English-only for now, like the other UI strings; revisit when localizing.
      parts.append(seasons == 1 ? "1 Season" : "\(seasons) Seasons")
    } else if let runtime = detail?.runtime {
      parts.append(
        Duration.seconds(runtime).formatted(
          .units(allowed: [.hours, .minutes], width: .narrow).locale(locale)
        )
      )
    }
    if let genres = detail?.genres, !genres.isEmpty {
      parts.append(genres.prefix(2).map(\.name).joined(separator: ", "))
    }
    if let rating = item.rating {
      parts.append("★ " + rating.formatted(.number.precision(.fractionLength(1)).locale(locale)))
    }
    return parts.joined(separator: " · ")
  }

  /// Loads the detail unless it's already loading or loaded. Call from `.task`
  /// so leaving the screen cancels it; calling again after a failure retries.
  public func load() async {
    switch state {
    case .loading, .loaded:
      return
    case .idle, .failed:
      break
    }

    state = .loading
    do {
      state = .loaded(try await repository.detail(for: summary.id))
    } catch .cancelled {
      state = .idle
    } catch {
      state = .failed(error)
    }
  }

  /// Reloads My List membership and the resume position. Call whenever the
  /// screen appears or the user's library changed (e.g. after the player closes).
  /// Storage errors leave the defaults: not in My List, play from the start.
  public func refreshLibraryState() async {
    async let inList = try? myList.contains(summary.id, for: profileID)
    async let progress = try? watchProgress.progress(for: summary.id, profileID: profileID)

    isInMyList = await inList ?? false
    if let progress = await progress ?? nil, progress.position > 0, !progress.isFinished {
      resumePosition = progress.position
    } else {
      resumePosition = nil
    }
  }

  /// Adds the title to My List or removes it. Updates the button immediately and
  /// rolls back if saving fails.
  public func toggleMyList() async {
    let wasInList = isInMyList
    isInMyList.toggle()
    do {
      if wasInList {
        try await myList.remove(summary.id, for: profileID)
      } else {
        try await myList.add(item, for: profileID)
      }
    } catch {
      isInMyList = wasInList
    }
  }
}
