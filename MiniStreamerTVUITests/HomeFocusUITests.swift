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
}
