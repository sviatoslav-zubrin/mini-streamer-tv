import XCTest

/// Shared helpers for driving the tvOS app with the Siri Remote.
///
/// Card IDs used by the tests come from the Data package's bundled fixtures:
/// Trending starts Dune: Part Two (movie-693134), The Last of Us (series-100088),
/// Oppenheimer (movie-872585); Popular Movies starts Inception (movie-27205),
/// Interstellar (movie-157336). Detail fixtures exist for Dune: Part Two,
/// Oppenheimer, Inception, The Last of Us and Breaking Bad only.
extension XCTestCase {
  /// Launches the app with an empty in-memory library (no My List, no progress)
  /// and waits for Home to finish loading.
  @MainActor
  func launchApp() -> XCUIApplication {
    let app = XCUIApplication()
    // Matches `AppDependencies.inMemoryStoreArgument`: each test starts clean and
    // nothing a test saves leaks into the next run.
    app.launchArguments.append("-uiTestsInMemoryStore")
    // Matches `AppDependencies.useFixturesArgument`: tests assert on fixture
    // titles and IDs, so they must never hit live TMDB even if a token is set.
    app.launchArguments.append("-useFixtures")
    app.launch()
    XCTAssertTrue(app.buttons["home.featured.moreInfo"].waitForExistence(timeout: 10))
    return app
  }

  /// A poster card on Home, scoped to its shelf (the same title can appear in two shelves).
  @MainActor
  func card(_ id: String, in shelfID: String, app: XCUIApplication) -> XCUIElement {
    app.descendants(matching: .any)["home.shelf.\(shelfID)"]
      .buttons["home.card.\(id)"]
  }

  /// Focus moves with an animation, so wait for it instead of checking once.
  @MainActor
  func assertFocused(
    _ element: XCUIElement,
    timeout: TimeInterval = 5,
    file: StaticString = #filePath,
    line: UInt = #line
  ) {
    let focused = NSPredicate(format: "hasFocus == true")
    let expectation = XCTNSPredicateExpectation(predicate: focused, object: element)
    let result = XCTWaiter().wait(for: [expectation], timeout: timeout)
    XCTAssertEqual(result, .completed, "Expected \(element) to have focus", file: file, line: line)
  }
}
