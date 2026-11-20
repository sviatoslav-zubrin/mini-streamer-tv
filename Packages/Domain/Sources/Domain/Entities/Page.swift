import Foundation

/// One page of a paginated result. Pages are 1-based.
public struct Page<Item> {
  public let items: [Item]
  public let page: Int
  public let totalPages: Int

  public var hasNextPage: Bool { page < totalPages }

  public init(items: [Item], page: Int, totalPages: Int) {
    self.items = items
    self.page = page
    self.totalPages = totalPages
  }
}

extension Page: Sendable where Item: Sendable {}
extension Page: Equatable where Item: Equatable {}
extension Page: Hashable where Item: Hashable {}
