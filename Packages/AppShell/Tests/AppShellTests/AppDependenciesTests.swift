import Foundation
import Testing

@testable import AppShell

struct AppDependenciesTests {
  @Test func usesTMDBWithAConfiguredToken() {
    let source = AppDependencies.catalogSource(arguments: [], infoDictionary: ["TMDBAccessToken": "abc123"])
    #expect(source == .tmdb(accessToken: "abc123"))
  }

  @Test func trimsWhitespaceAroundTheToken() {
    let source = AppDependencies.catalogSource(arguments: [], infoDictionary: ["TMDBAccessToken": " abc123\n"])
    #expect(source == .tmdb(accessToken: "abc123"))
  }

  @Test func fixturesArgumentWinsOverAToken() {
    let source = AppDependencies.catalogSource(
      arguments: [AppDependencies.useFixturesArgument],
      infoDictionary: ["TMDBAccessToken": "abc123"]
    )
    #expect(source == .fixtures)
  }

  /// Empty is a fresh clone without Secrets.xcconfig; an unresolved `$(…)` means
  /// the xcconfig isn't the target's base configuration.
  @Test(arguments: ["", "   ", "$(TMDB_ACCESS_TOKEN)"])
  func usesFixturesWithoutAUsableToken(token: String) {
    let source = AppDependencies.catalogSource(arguments: [], infoDictionary: ["TMDBAccessToken": token])
    #expect(source == .fixtures)
  }

  @Test func usesFixturesWithoutTheInfoPlistKey() {
    #expect(AppDependencies.catalogSource(arguments: [], infoDictionary: [:]) == .fixtures)
  }

  /// `swift test` runs on macOS, which takes the same branch as iOS. The tvOS
  /// branch (Caches) isn't reachable from here.
  @Test func storesInApplicationSupportOutsideTVOS() {
    #expect(AppDependencies.storeDirectory == .applicationSupportDirectory)
  }
}
