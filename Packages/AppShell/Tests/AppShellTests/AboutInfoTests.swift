import Features
import Foundation
import Testing

@testable import AppShell

@MainActor
struct AboutInfoTests {
  @Test func showsTheAppVersionAndBuild() throws {
    let bundle = try makeBundle(["CFBundleShortVersionString": "1.2", "CFBundleVersion": "34"])
    let info = AboutInfo.make(catalogSource: .fixtures, bundle: bundle)
    #expect(info.appName == "MiniStreamer")
    #expect(info.version == "Version 1.2 (34)")
    #expect(info.tmdbLogo == nil)
  }

  @Test func marksAMissingVersion() throws {
    let info = AboutInfo.make(catalogSource: .fixtures, bundle: try makeBundle([:]))
    #expect(info.version == "Version ? (?)")
  }

  @Test func namesTheCatalogSource() throws {
    let bundle = try makeBundle([:])
    let live = AboutInfo.make(catalogSource: .tmdb(accessToken: "secret"), bundle: bundle)
    let fixtures = AboutInfo.make(catalogSource: .fixtures, bundle: bundle)
    #expect(live.catalogSource == "The Movie Database (TMDB)")
    #expect(fixtures.catalogSource == "Bundled sample data (TMDB format)")
  }

  /// A throwaway bundle on disk with just an Info.plist.
  private func makeBundle(_ info: [String: String]) throws -> Bundle {
    let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString).bundle")
    try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    let plist = try PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
    try plist.write(to: url.appending(path: "Info.plist"))
    return try #require(Bundle(url: url))
  }
}
