import Foundation

/// A title saved to a profile's My List.
public struct ListEntry: Sendable, Hashable {
  public let mediaID: MediaID
  public let profileID: UUID
  public let addedAt: Date

  public init(mediaID: MediaID, profileID: UUID, addedAt: Date) {
    self.mediaID = mediaID
    self.profileID = profileID
    self.addedAt = addedAt
  }
}
