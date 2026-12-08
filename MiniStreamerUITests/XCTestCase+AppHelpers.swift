import XCTest

extension XCTestCase {
  /// "Dune: Part Two", the featured title in the fixtures.
  var featuredID: String { "movie-693134" }

  /// Launches on the bundled fixtures with an empty, in-memory library, in
  /// portrait, and waits for Home.
  @MainActor
  func launchApp() -> XCUIApplication {
    XCUIDevice.shared.orientation = .portrait
    let app = XCUIApplication()
    app.launchArguments = ["-useFixtures", "-uiTestsInMemoryStore"]
    app.launch()
    XCTAssertTrue(app.buttons["home.featured.moreInfo"].waitForExistence(timeout: 10), "Home didn't appear")
    return app
  }

  /// Opens the featured title's Detail from Home's banner.
  @MainActor
  func openFeaturedDetail(_ app: XCUIApplication) {
    app.buttons["home.featured.moreInfo"].tap()
    XCTAssertTrue(app.buttons["detail.play"].waitForExistence(timeout: 5), "Detail didn't appear")
  }

  /// Taps the navigation bar's Back button, its first button on Detail.
  @MainActor
  func goBack(_ app: XCUIApplication) {
    app.navigationBars.buttons.element(boundBy: 0).tap()
  }

  /// A Home shelf. Several elements can carry the identifier, so take the first.
  @MainActor
  func shelf(_ shelfID: String, in app: XCUIApplication) -> XCUIElement {
    app.descendants(matching: .any).matching(identifier: "home.shelf.\(shelfID)").firstMatch
  }

  @MainActor
  func assertLabel(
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
}
