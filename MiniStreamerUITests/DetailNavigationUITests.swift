import XCTest

final class DetailNavigationUITests: XCTestCase {
  override func setUpWithError() throws {
    continueAfterFailure = false
  }

  @MainActor
  func testMoreInfoOpensDetailAndBackReturnsHome() {
    let app = launchApp()

    openFeaturedDetail(app)
    XCTAssertEqual(app.staticTexts["detail.title"].label, "Dune: Part Two")
    XCTAssertTrue(app.staticTexts["detail.overview"].exists)

    goBack(app)
    XCTAssertTrue(app.buttons["home.featured.moreInfo"].waitForExistence(timeout: 5), "Didn't return to Home")
    XCTAssertFalse(app.staticTexts["detail.title"].exists)
  }
}
