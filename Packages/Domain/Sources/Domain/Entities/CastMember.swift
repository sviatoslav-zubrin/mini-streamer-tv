import Foundation

/// A person in a title's cast list.
public struct CastMember: Sendable, Hashable, Identifiable {
  public let id: Int
  public let name: String
  public let character: String
  public let profile: ImageAsset?

  public init(id: Int, name: String, character: String, profile: ImageAsset? = nil) {
    self.id = id
    self.name = name
    self.character = character
    self.profile = profile
  }
}
