import Domain
import Foundation
import Persistence

/// The user's on-device data: profiles, My List and watch progress, all sharing
/// one store. Created once by the app's composition root.
public struct LocalLibrary: Sendable {
  public enum Location: Sendable {
    /// Nothing touches disk (tests, previews, UI tests).
    case inMemory
    /// A store file at this URL, chosen by the app target for its platform.
    case file(URL)
  }

  public let profiles: any ProfileRepository
  public let myList: any MyListRepository
  public let watchProgress: any WatchProgressRepository

  private let store: LocalStore
  private let now: @Sendable () -> Date

  /// Name and avatar of the profile created on first launch.
  static let defaultProfileName = "Default"
  static let defaultProfileAvatar = "avatar-1"

  public init(location: Location, now: @escaping @Sendable () -> Date = { Date() }) throws {
    let store = try PersistenceFactory.makeStore(
      at: {
        switch location {
        case .inMemory: .inMemory
        case .file(let url): .file(url)
        }
      }()
    )
    self.store = store
    self.now = now
    self.profiles = LocalProfileRepository(store: store, now: now)
    self.myList = LocalMyListRepository(store: store, now: now)
    self.watchProgress = LocalWatchProgressRepository(store: store, now: now)
  }

  /// The profile to use until a profile picker exists: the first stored one, or a
  /// new "Default" profile. On tvOS a purged store means a new default profile
  /// with an empty My List and no progress. A known, accepted limitation for now.
  public func defaultProfile() async throws(RepositoryError) -> Profile {
    if let existing = try await profiles.profiles().first {
      return existing
    }
    let profile = Profile(name: Self.defaultProfileName, avatar: Self.defaultProfileAvatar)
    try await profiles.save(profile)
    return profile
  }

  /// Drops cached title summaries older than TMDB allows us to keep them.
  public func purgeExpiredCache() async throws(RepositoryError) {
    do {
      try await store.purgeExpiredCache(now: now())
    } catch {
      throw .storageFailure
    }
  }
}
