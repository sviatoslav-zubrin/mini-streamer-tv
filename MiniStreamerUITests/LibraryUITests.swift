import XCTest

/// My List end to end on the device's (in-memory) store.
final class LibraryUITests: XCTestCase {
  override func setUpWithError() throws {
    continueAfterFailure = false
  }

  @MainActor
  func testAddToMyListShowsRowOnHome() {
    let app = launchApp()
    // Fresh library: no personal rows.
    XCTAssertFalse(shelf("my-list", in: app).exists)

    openFeaturedDetail(app)
    let myList = app.buttons["detail.myList"]
    myList.tap()
    assertLabel(of: myList, becomes: "In My List")
    goBack(app)

    let row = shelf("my-list", in: app)
    XCTAssertTrue(row.waitForExistence(timeout: 5), "My List row didn't appear on Home")
    XCTAssertTrue(app.buttons["home.card.\(featuredID)"].firstMatch.exists)
  }
}
