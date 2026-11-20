import Foundation

/// A viewer profile. My List and watch progress are scoped to a profile.
public struct Profile: Sendable, Hashable, Identifiable {
  public let id: UUID
  public let name: String
  /// Identifier of a bundled avatar image; resolved to an image by the UI layer.
  public let avatar: String
  public let isKids: Bool

  public init(id: UUID = UUID(), name: String, avatar: String, isKids: Bool = false) {
    self.id = id
    self.name = name
    self.avatar = avatar
    self.isKids = isKids
  }
}
