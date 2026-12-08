import XCTest

final class PlaybackUITests: XCTestCase {
  override func setUpWithError() throws {
    continueAfterFailure = false
  }

  /// Needs network access: plays Apple's public HLS sample for a few seconds.
  @MainActor
  func testPlayAndCloseReturnsToDetail() {
    let app = launchApp()
    openFeaturedDetail(app)
    let play = app.buttons["detail.play"]
    XCTAssertEqual(play.label, "Play")

    play.tap()
    let close = app.buttons["player.close"]
    XCTAssertTrue(close.waitForExistence(timeout: 10), "Player didn't appear")
    // Let the stream start and play a little so there's progress to save.
    sleep(12)
    close.tap()

    // Back on Detail, which has picked up the saved progress.
    assertLabel(of: play, becomes: "Resume")
    XCTAssertFalse(close.exists)

    goBack(app)
    XCTAssertTrue(
      shelf("continue-watching", in: app).waitForExistence(timeout: 5),
      "Continue Watching row didn't appear on Home"
    )
  }
}
