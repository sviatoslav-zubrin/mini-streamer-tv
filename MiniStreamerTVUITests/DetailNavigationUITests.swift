import XCTest

/// Home → Detail → back with the Siri Remote, checking Detail content and that
/// focus returns to whatever was selected on Home.
final class DetailNavigationUITests: XCTestCase {
  override func setUpWithError() throws {
    continueAfterFailure = false
  }

  @MainActor
  func testCardOpensDetailAndMenuRestoresFocus() {
    let app = launchApp()
    let remote = XCUIRemote.shared

    remote.press(.down)
    remote.press(.right)
    remote.press(.right)
    let oppenheimer = card("movie-872585", in: "trending", app: app)
    assertFocused(oppenheimer)

    remote.press(.select)

    assertDetailShown(title: "Oppenheimer", app: app)
    assertFocused(app.buttons["detail.play"])
    // Oppenheimer has a detail fixture, so the cast row loads.
    XCTAssertTrue(castCards(app: app).firstMatch.waitForExistence(timeout: 5), "No cast cards")

    remote.press(.menu)

    assertBackOnHome(app: app)
    assertFocused(oppenheimer)
  }

  /// Also covers a title without a detail fixture: Detail shows the summary and no error.
  @MainActor
  func testSecondRowSelectionRestoresFocus() {
    let app = launchApp()
    let remote = XCUIRemote.shared

    remote.press(.down)
    assertFocused(card("movie-693134", in: "trending", app: app))
    remote.press(.down)
    assertFocused(card("movie-27205", in: "popular-movies", app: app))
    remote.press(.right)
    let interstellar = card("movie-157336", in: "popular-movies", app: app)
    assertFocused(interstellar)

    remote.press(.select)

    assertDetailShown(title: "Interstellar", app: app)
    XCTAssertTrue(app.staticTexts["detail.overview"].exists)
    // Give the (failed, notFound) detail load time to finish, then check it stayed quiet.
    XCTAssertFalse(app.staticTexts["detail.loadError"].waitForExistence(timeout: 2))
    XCTAssertEqual(castCards(app: app).count, 0)

    remote.press(.menu)

    assertBackOnHome(app: app)
    assertFocused(interstellar)
  }

  @MainActor
  func testBannerOpensDetailAndMenuRestoresFocus() {
    let app = launchApp()
    let moreInfo = app.buttons["home.featured.moreInfo"]
    assertFocused(moreInfo)

    XCUIRemote.shared.press(.select)

    assertDetailShown(title: "Dune: Part Two", app: app)

    XCUIRemote.shared.press(.menu)

    assertBackOnHome(app: app)
    assertFocused(moreInfo)
  }

  // MARK: - Helpers

  @MainActor
  private func assertDetailShown(
    title: String,
    app: XCUIApplication,
    file: StaticString = #filePath,
    line: UInt = #line
  ) {
    let titleText = app.staticTexts["detail.title"]
    XCTAssertTrue(titleText.waitForExistence(timeout: 5), "Detail didn't appear", file: file, line: line)
    XCTAssertEqual(titleText.label, title, file: file, line: line)
  }

  /// Waits until Detail is gone, i.e. the pop animation has finished.
  @MainActor
  private func assertBackOnHome(app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line) {
    let gone = XCTNSPredicateExpectation(
      predicate: NSPredicate(format: "exists == false"),
      object: app.staticTexts["detail.title"]
    )
    XCTAssertEqual(XCTWaiter().wait(for: [gone], timeout: 5), .completed, "Detail is still shown", file: file, line: line)
  }

  @MainActor
  private func castCards(app: XCUIApplication) -> XCUIElementQuery {
    app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'detail.cast.'"))
  }
}
