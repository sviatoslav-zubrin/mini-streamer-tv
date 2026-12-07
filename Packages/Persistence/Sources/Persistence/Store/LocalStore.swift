import Domain
import Foundation
import SwiftData

/// On-device store for profiles, My List and watch progress.
///
/// **Best effort on tvOS.** Apple TV may purge an app's local storage at any
/// time (there's no guaranteed persistent local storage on tvOS), so anything here
/// can disappear between launches. This store is device-only by design for now;
/// a sync/backup layer belongs in the Data repositories that wrap it.
///
/// A `@ModelActor`: all SwiftData work runs on this actor's own context, off the
/// main thread, and only Domain values (which are `Sendable`) cross its boundary.
@ModelActor
public actor LocalStore {
  /// Longest we keep cached TMDB title summaries. TMDB's API terms allow caching
  /// their data for a limited time (6 months at the time of writing; re-check the
  /// current terms before shipping anything public).
  public static let cacheMaxAge: TimeInterval = 60 * 60 * 24 * 182

  // MARK: Profiles

  public func profiles() throws -> [Profile] {
    let records = try modelContext.fetch(
      FetchDescriptor<ProfileRecord>(sortBy: [SortDescriptor(\.createdAt)])
    )
    return records.map { $0.toDomain() }
  }

  public func saveProfile(_ profile: Profile, now: Date) throws {
    let id = profile.id
    if let existing = try modelContext.fetch(
      FetchDescriptor<ProfileRecord>(predicate: #Predicate { $0.id == id })
    ).first {
      existing.name = profile.name
      existing.avatar = profile.avatar
      existing.isKids = profile.isKids
    } else {
      modelContext.insert(
        ProfileRecord(id: id, name: profile.name, avatar: profile.avatar, isKids: profile.isKids, createdAt: now)
      )
    }
    try modelContext.save()
  }

  /// Deletes the profile together with its My List and watch progress.
  public func deleteProfile(id: UUID) throws {
    try modelContext.delete(model: ProfileRecord.self, where: #Predicate { $0.id == id })
    try modelContext.delete(model: ListRecord.self, where: #Predicate { $0.profileID == id })
    try modelContext.delete(model: ProgressRecord.self, where: #Predicate { $0.profileID == id })
    try modelContext.save()
  }

  // MARK: My List

  /// Most recently added first; titles without a valid cached summary are skipped.
  public func listItems(profileID: UUID, now: Date) throws -> [MediaItem] {
    try listRecords(profileID: profileID).compactMap { record in
      guard let id = MediaID(kindRaw: record.mediaKindRaw, tmdbID: record.tmdbID) else { return nil }
      return try cachedItem(id, now: now)
    }
  }

  public func listEntries(profileID: UUID) throws -> [ListEntry] {
    try listRecords(profileID: profileID).compactMap { $0.toDomain() }
  }

  public func isInList(_ mediaID: MediaID, profileID: UUID) throws -> Bool {
    try listRecord(RecordKey.profileMedia(profileID, mediaID)) != nil
  }

  public func addToList(_ item: MediaItem, profileID: UUID, now: Date) throws {
    let key = RecordKey.profileMedia(profileID, item.id)
    if try listRecord(key) == nil {
      modelContext.insert(
        ListRecord(
          key: key,
          mediaKindRaw: item.id.kind.rawValue,
          tmdbID: item.id.value,
          profileID: profileID,
          addedAt: now
        )
      )
    }
    try cache(item, now: now)
    try modelContext.save()
  }

  public func removeFromList(_ mediaID: MediaID, profileID: UUID) throws {
    let key = RecordKey.profileMedia(profileID, mediaID)
    try modelContext.delete(model: ListRecord.self, where: #Predicate { $0.key == key })
    try modelContext.save()
  }

  // MARK: Watch progress

  public func progress(for mediaID: MediaID, profileID: UUID) throws -> WatchProgress? {
    try progressRecord(RecordKey.profileMedia(profileID, mediaID))?.toDomain()
  }

  /// Unfinished titles with a valid cached summary, most recently watched first.
  public func continueWatching(profileID: UUID, now: Date) throws -> [ContinueWatchingEntry] {
    let records = try modelContext.fetch(
      FetchDescriptor<ProgressRecord>(
        predicate: #Predicate { $0.profileID == profileID },
        sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
      )
    )
    return try records.compactMap { record in
      guard let progress = record.toDomain(), !progress.isFinished, progress.position > 0,
        let item = try cachedItem(progress.mediaID, now: now)
      else { return nil }
      return ContinueWatchingEntry(item: item, progress: progress)
    }
  }

  public func saveProgress(_ progress: WatchProgress, item: MediaItem, now: Date) throws {
    let key = RecordKey.profileMedia(progress.profileID, progress.mediaID)
    if let existing = try progressRecord(key) {
      existing.update(from: progress)
    } else {
      modelContext.insert(
        ProgressRecord(
          key: key,
          mediaKindRaw: progress.mediaID.kind.rawValue,
          tmdbID: progress.mediaID.value,
          profileID: progress.profileID,
          position: progress.position,
          duration: progress.duration,
          updatedAt: progress.updatedAt
        )
      )
    }
    try cache(item, now: now)
    try modelContext.save()
  }

  public func removeProgress(for mediaID: MediaID, profileID: UUID) throws {
    let key = RecordKey.profileMedia(profileID, mediaID)
    try modelContext.delete(model: ProgressRecord.self, where: #Predicate { $0.key == key })
    try modelContext.save()
  }

  // MARK: Cache

  /// Deletes cached summaries older than `cacheMaxAge`. List and progress
  /// records stay; their titles are hidden until the summary is cached again
  /// (adding to My List or playing refreshes it).
  public func purgeExpiredCache(now: Date) throws {
    let cutoff = now.addingTimeInterval(-Self.cacheMaxAge)
    try modelContext.delete(model: CachedMediaRecord.self, where: #Predicate { $0.cachedAt < cutoff })
    try modelContext.save()
  }

  // MARK: Helpers

  private func listRecords(profileID: UUID) throws -> [ListRecord] {
    try modelContext.fetch(
      FetchDescriptor<ListRecord>(
        predicate: #Predicate { $0.profileID == profileID },
        sortBy: [SortDescriptor(\.addedAt, order: .reverse)]
      )
    )
  }

  private func listRecord(_ key: String) throws -> ListRecord? {
    var descriptor = FetchDescriptor<ListRecord>(predicate: #Predicate { $0.key == key })
    descriptor.fetchLimit = 1
    return try modelContext.fetch(descriptor).first
  }

  private func progressRecord(_ key: String) throws -> ProgressRecord? {
    var descriptor = FetchDescriptor<ProgressRecord>(predicate: #Predicate { $0.key == key })
    descriptor.fetchLimit = 1
    return try modelContext.fetch(descriptor).first
  }

  private func cachedItem(_ id: MediaID, now: Date) throws -> MediaItem? {
    let key = RecordKey.media(id)
    var descriptor = FetchDescriptor<CachedMediaRecord>(predicate: #Predicate { $0.key == key })
    descriptor.fetchLimit = 1
    guard let record = try modelContext.fetch(descriptor).first,
      now.timeIntervalSince(record.cachedAt) <= Self.cacheMaxAge
    else { return nil }
    return record.toDomain()
  }

  private func cache(_ item: MediaItem, now: Date) throws {
    let key = RecordKey.media(item.id)
    var descriptor = FetchDescriptor<CachedMediaRecord>(predicate: #Predicate { $0.key == key })
    descriptor.fetchLimit = 1
    if let existing = try modelContext.fetch(descriptor).first {
      existing.update(from: item, cachedAt: now)
    } else {
      modelContext.insert(CachedMediaRecord(item: item, cachedAt: now))
    }
  }
}
