import Foundation

/// One horizontal carousel on the Home screen.
public struct Shelf: Sendable, Hashable, Identifiable {
  public enum Kind: Sendable, Hashable {
    case trending
    case popular
    case topRated
    case genre(Genre)
  }

  public let id: String
  public let title: String
  public let kind: Kind
  public let items: [MediaItem]

  public init(id: String, title: String, kind: Kind, items: [MediaItem]) {
    self.id = id
    self.title = title
    self.kind = kind
    self.items = items
  }
}
