import Foundation
import Testing
@testable import Domain

struct PageTests {
  @Test func hasNextPageWhenNotOnLastPage() {
    #expect(Page(items: [1, 2], page: 1, totalPages: 3).hasNextPage)
    #expect(!Page(items: [1, 2], page: 3, totalPages: 3).hasNextPage)
    #expect(!Page<Int>(items: [], page: 1, totalPages: 0).hasNextPage)
  }
}
