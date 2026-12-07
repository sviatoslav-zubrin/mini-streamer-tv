import XCTest

/// My List and watch progress, end to end on the device's (in-memory) store.
final class LibraryUITests: XCTestCase {
  override func setUpWithError() throws {
    continueAfterFailure = false
  }

  @MainActor
  func testAddToMyListShowsRowOnHome() {
    let app = launchApp()
    let remote = XCUIRemote.shared
    // Fresh library: no personal rows.
    XCTAssertFalse(app.descendants(matching: .any)["home.shelf.my-list"].exists)

    // Banner → Dune: Part Two's Detail; right from Play to My List.
    remote.press(.select)
    assertFocused(app.buttons["detail.play"])
    remote.press(.right)
    let myListButton = app.buttons["detail.myList"]
    assertFocused(myListButton)

    remote.press(.select)
    assertLabel(of: myListButton, becomes: "In My List")

    remote.press(.menu)

    XCTAssertTrue(
      card("movie-693134", in: "my-list", app: app).waitForExistence(timeout: 5),
      "My List row with Dune: Part Two didn't appear on Home"
    )
  }

  /// Needs network access: plays Apple's public HLS sample for a few seconds.
  @MainActor
  func testWatchingShowsResumeAndContinueWatching() {
    let app = launchApp()
    let remote = XCUIRemote.shared

    remote.press(.select)
    let play = app.buttons["detail.play"]
    assertFocused(play)
    XCTAssertEqual(play.label, "Play")

    remote.press(.select)
    let player = app.descendants(matching: .any)["player"]
    XCTAssertTrue(player.waitForExistence(timeout: 10), "Player didn't appear")
    // Let the stream start and play a little so there's progress to save.
    sleep(8)

    // First Menu hides the transport bar, second closes the player.
    remote.press(.menu)
    remote.press(.menu)
    XCTAssertTrue(waitUntilGone(player, timeout: 5), "Player is still shown")

    assertLabel(of: play, becomes: "Resume")

    remote.press(.menu)

    let continueCard = card("movie-693134", in: "continue-watching", app: app)
    XCTAssertTrue(continueCard.waitForExistence(timeout: 5), "Continue Watching row didn't appear on Home")
  }

  // MARK: - Helpers

  @MainActor
  private func assertLabel(
    of element: XCUIElement,
    becomes label: String,
    file: StaticString = #filePath,
    line: UInt = #line
  ) {
    let expectation = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label == %@", label), object: element)
    XCTAssertEqual(
      XCTWaiter().wait(for: [expectation], timeout: 5), .completed,
      "Expected label \"\(label)\", got \"\(element.label)\"", file: file, line: line
    )
  }

  @MainActor
  private func waitUntilGone(_ element: XCUIElement, timeout: TimeInterval) -> Bool {
    let gone = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: element)
    return XCTWaiter().wait(for: [gone], timeout: timeout) == .completed
  }
}
