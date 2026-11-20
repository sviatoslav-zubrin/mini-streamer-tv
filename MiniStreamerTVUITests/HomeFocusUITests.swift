import XCTest

/// Drives the Siri Remote to check focus behavior on the Home screen.
final class HomeFocusUITests: XCTestCase {
  override func setUpWithError() throws {
    continueAfterFailure = false
  }

  @MainActor
  func testInitialFocusIsOnFeaturedBanner() {
    let app = launchApp()

    assertFocused(app.buttons["home.featured.moreInfo"])
  }

  @MainActor
  func testDownFromBannerFocusesFirstTrendingCard() {
    let app = launchApp()
    assertFocused(app.buttons["home.featured.moreInfo"])

    XCUIRemote.shared.press(.down)

    // First Trending card in the bundled fixtures: Dune: Part Two.
    assertFocused(card("movie-693134", in: "trending", app: app))
  }

  /// Focus a card deep in one row, move down and sideways in the next row, then
  /// come back up: focus must return to the remembered card, not to the card
  /// geometrically above the current one.
  @MainActor
  func testRowRemembersLastFocusedCard() {
    let app = launchApp()
    let remote = XCUIRemote.shared
    assertFocused(app.buttons["home.featured.moreInfo"])

    // Card IDs come from the bundled fixtures (Data package): Trending starts
    // Dune: Part Two, The Last of Us, Oppenheimer; Popular Movies starts Inception.
    remote.press(.down)
    assertFocused(card("movie-693134", in: "trending", app: app))
    remote.press(.right)
    assertFocused(card("series-100088", in: "trending", app: app))
    remote.press(.right)
    let rememberedCard = card("movie-872585", in: "trending", app: app)
    assertFocused(rememberedCard)

    remote.press(.down)
    remote.press(.left)
    remote.press(.left)
    assertFocused(card("movie-27205", in: "popular-movies", app: app))

    remote.press(.up)

    assertFocused(rememberedCard)
  }

  // MARK: - Helpers

  @MainActor
  private func launchApp() -> XCUIApplication {
    let app = XCUIApplication()
    app.launch()
    XCTAssertTrue(app.buttons["home.featured.moreInfo"].waitForExistence(timeout: 10))
    return app
  }

  @MainActor
  private func card(_ id: String, in shelfID: String, app: XCUIApplication) -> XCUIElement {
    app.descendants(matching: .any)["home.shelf.\(shelfID)"]
      .buttons["home.card.\(id)"]
  }

  /// Focus moves with an animation, so wait for it instead of checking once.
  @MainActor
  private func assertFocused(
    _ element: XCUIElement,
    file: StaticString = #filePath,
    line: UInt = #line
  ) {
    let focused = NSPredicate(format: "hasFocus == true")
    let expectation = XCTNSPredicateExpectation(predicate: focused, object: element)
    let result = XCTWaiter().wait(for: [expectation], timeout: 5)
    XCTAssertEqual(result, .completed, "Expected \(element) to have focus", file: file, line: line)
  }
}
