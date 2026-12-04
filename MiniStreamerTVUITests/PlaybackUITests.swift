import XCTest

/// Detail → Play → system player → Menu back to Detail.
///
/// Needs network access: the player streams Apple's public HLS sample.
final class PlaybackUITests: XCTestCase {
  override func setUpWithError() throws {
    continueAfterFailure = false
  }

  @MainActor
  func testPlayOpensPlayerAndMenuReturnsToDetail() {
    let app = launchApp()
    let remote = XCUIRemote.shared

    // Banner → Dune: Part Two's Detail, where Play has default focus.
    remote.press(.select)
    let play = app.buttons["detail.play"]
    assertFocused(play)

    remote.press(.select)

    let player = app.descendants(matching: .any)["player"]
    XCTAssertTrue(player.waitForExistence(timeout: 10), "Player didn't appear")

    // Standard AVKit behavior on tvOS: the transport bar is showing when playback
    // starts, so the first Menu press only hides it; the second closes the player.
    remote.press(.menu)
    XCTAssertFalse(waitUntilGone(player, timeout: 2), "First Menu press should only hide the controls")
    remote.press(.menu)

    XCTAssertTrue(waitUntilGone(player, timeout: 5), "Player is still shown")
    XCTAssertEqual(app.staticTexts["detail.title"].label, "Dune: Part Two")
    assertFocused(play)
  }

  @MainActor
  private func waitUntilGone(_ element: XCUIElement, timeout: TimeInterval) -> Bool {
    let gone = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: element)
    return XCTWaiter().wait(for: [gone], timeout: timeout) == .completed
  }
}
