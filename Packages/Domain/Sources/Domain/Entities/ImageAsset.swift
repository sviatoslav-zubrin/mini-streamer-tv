import Foundation

/// A reference to a remote image by path and role.
///
/// Holds no URL on purpose: the final URL depends on the image configuration
/// (base URL, size) and is resolved outside Domain for the size a view needs.
public struct ImageAsset: Sendable, Hashable {
  public enum Kind: String, Sendable, Hashable, CaseIterable {
    case poster
    case backdrop
    case logo
    case profile
  }

  public let path: String
  public let kind: Kind

  public init(path: String, kind: Kind) {
    self.path = path
    self.kind = kind
  }
}
