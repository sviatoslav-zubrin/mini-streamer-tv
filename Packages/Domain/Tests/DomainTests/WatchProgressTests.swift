import Foundation
import Testing
@testable import Domain

struct WatchProgressTests {
  private func progress(position: TimeInterval, duration: TimeInterval) -> WatchProgress {
    WatchProgress(
      mediaID: MediaID(kind: .movie, value: 1),
      profileID: UUID(),
      position: position,
      duration: duration,
      updatedAt: Date(timeIntervalSince1970: 0)
    )
  }

  @Test func fractionIsPositionOverDuration() {
    #expect(progress(position: 30, duration: 120).fraction == 0.25)
  }

  @Test func fractionIsZeroWhenDurationIsUnknown() {
    #expect(progress(position: 30, duration: 0).fraction == 0)
  }

  @Test func fractionIsClampedToUnitRange() {
    #expect(progress(position: 200, duration: 100).fraction == 1)
    #expect(progress(position: -5, duration: 100).fraction == 0)
  }

  @Test(arguments: [
    (94.0, false),
    (95.0, true),
    (100.0, true),
  ])
  func isFinishedUsesThreshold(position: TimeInterval, expected: Bool) {
    #expect(progress(position: position, duration: 100).isFinished == expected)
  }
}
