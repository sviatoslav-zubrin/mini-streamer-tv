import Foundation

/// A genre label, e.g. "Drama".
public struct Genre: Sendable, Hashable, Identifiable {
  public let id: Int
  public let name: String

  public init(id: Int, name: String) {
    self.id = id
    self.name = name
  }
}
