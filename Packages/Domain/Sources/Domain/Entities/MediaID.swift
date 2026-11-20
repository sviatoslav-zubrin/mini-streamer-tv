import Foundation

/// The kind of media a title represents.
public enum MediaKind: String, Sendable, Hashable, CaseIterable {
  case movie
  case series
}

/// Identity of a media title.
///
/// TMDB movie and TV IDs live in separate namespaces and can collide,
/// so the identifier always carries its kind.
public struct MediaID: Sendable, Hashable {
  public let kind: MediaKind
  public let value: Int

  public init(kind: MediaKind, value: Int) {
    self.kind = kind
    self.value = value
  }
}
