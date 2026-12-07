import XCTest

/// The About tab carries TMDB's required attribution.
final class AboutUITests: XCTestCase {
  override func setUpWithError() throws {
    continueAfterFailure = false
  }

  @MainActor
  func testAboutTabShowsTMDBAttribution() {
    let app = launchApp()
    let remote = XCUIRemote.shared
    assertFocused(app.buttons["home.featured.moreInfo"])

    // Up to the tab bar, then across Search to About.
    remote.press(.up)
    remote.press(.right)
    remote.press(.right)

    let notice = app.staticTexts["about.tmdbNotice"]
    XCTAssertTrue(notice.waitForExistence(timeout: 5), "About tab didn't open")
    // Exact wording required by TMDB's terms.
    XCTAssertEqual(notice.label, "This product uses the TMDB API but is not endorsed or certified by TMDB.")
  }
}
