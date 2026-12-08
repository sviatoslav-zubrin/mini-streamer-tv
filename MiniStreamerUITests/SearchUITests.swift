import XCTest

final class SearchUITests: XCTestCase {
  override func setUpWithError() throws {
    continueAfterFailure = false
  }

  @MainActor
  func testSearchResultOpensDetail() {
    let app = launchApp()
    // The tab bar is at the bottom on iPhone and at the top on iPad.
    app.buttons["Search"].firstMatch.tap()

    let field = app.searchFields.firstMatch
    XCTAssertTrue(field.waitForExistence(timeout: 5), "No search field")
    field.tap()
    field.typeText("dune")

    let result = app.buttons["search.result.\(featuredID)"]
    XCTAssertTrue(result.waitForExistence(timeout: 5), "Dune: Part Two not found")
    XCTAssertTrue(app.buttons["search.result.movie-438631"].exists, "Dune not found")

    result.tap()
    let title = app.staticTexts["detail.title"]
    XCTAssertTrue(title.waitForExistence(timeout: 5), "Detail didn't appear")
    XCTAssertEqual(title.label, "Dune: Part Two")
  }
}
