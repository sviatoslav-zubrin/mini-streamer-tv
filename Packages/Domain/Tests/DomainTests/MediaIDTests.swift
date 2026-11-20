import Foundation
import Testing
@testable import Domain

struct MediaIDTests {
  @Test func sameNumericValueWithDifferentKindIsDistinct() {
    #expect(MediaID(kind: .movie, value: 42) != MediaID(kind: .series, value: 42))
  }
}
