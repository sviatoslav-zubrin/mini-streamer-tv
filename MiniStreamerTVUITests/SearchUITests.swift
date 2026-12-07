import XCTest

/// Search tab: type a query, open a result, come back with Menu.
final class SearchUITests: XCTestCase {
  override func setUpWithError() throws {
    continueAfterFailure = false
  }

  @MainActor
  func testSearchOpensResultAndMenuRestoresFocus() {
    let app = launchApp()
    let remote = XCUIRemote.shared
    assertFocused(app.buttons["home.featured.moreInfo"])

    // Up to the tab bar, right to Search: moving focus onto a tab selects it.
    remote.press(.up)
    remote.press(.right)
    let searchField = app.searchFields.firstMatch
    XCTAssertTrue(searchField.waitForExistence(timeout: 5), "Search tab didn't open")

    // Down from the tab bar into the keyboard, then type.
    remote.press(.down)
    searchField.typeText("dune")

    XCTAssertTrue(app.buttons["search.result.movie-693134"].waitForExistence(timeout: 5), "Dune: Part Two not found")
    XCTAssertTrue(app.buttons["search.result.movie-438631"].exists, "Dune not found")

    // Down from the keyboard lands on whichever result is geometrically below
    // the focused key, so don't assume a particular one.
    let result = moveFocusDownToAnyResult(app: app)
    let resultTitle = result.label

    remote.press(.select)
    let title = app.staticTexts["detail.title"]
    XCTAssertTrue(title.waitForExistence(timeout: 5), "Detail didn't open")
    XCTAssertEqual(title.label, resultTitle)

    remote.press(.menu)

    let gone = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: title)
    XCTAssertEqual(XCTWaiter().wait(for: [gone], timeout: 5), .completed, "Detail is still shown")
    assertFocused(app.buttons[result.identifier])
  }

  /// Presses down until a search result has focus and returns it.
  @MainActor
  private func moveFocusDownToAnyResult(app: XCUIApplication, maxPresses: Int = 4) -> XCUIElement {
    let focusedResult = app.buttons
      .matching(NSPredicate(format: "hasFocus == true AND identifier BEGINSWITH 'search.result.'"))
      .firstMatch
    for _ in 0..<maxPresses where !focusedResult.exists {
      XCUIRemote.shared.press(.down)
      _ = focusedResult.waitForExistence(timeout: 1)
    }
    XCTAssertTrue(focusedResult.exists, "No search result got focus")
    // Resolve to a stable element by identifier; the predicate query would
    // match nothing once focus moves elsewhere.
    return app.buttons[focusedResult.identifier]
  }
}
