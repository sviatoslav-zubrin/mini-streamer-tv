import Features
import SwiftUI
import UIKit

extension AboutInfo {
  /// Asset catalog name for TMDB's official logo (downloaded from TMDB's brand
  /// page and added to Assets.xcassets by hand; their terms require the official artwork).
  static let tmdbLogoAssetName = "tmdb-logo"

  @MainActor
  static func make(catalogSource: AppDependencies.CatalogSource, bundle: Bundle = .main) -> AboutInfo {
    let version = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
    let build = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "?"
    let source =
      switch catalogSource {
      case .tmdb: "The Movie Database (TMDB)"
      case .fixtures: "Bundled sample data (TMDB format)"
      }
    // Show the logo only once it's actually in the asset catalog.
    let logo = UIImage(named: tmdbLogoAssetName, in: bundle, with: nil) != nil ? Image(tmdbLogoAssetName) : nil
    return AboutInfo(
      appName: "MiniStreamer",
      version: "Version \(version) (\(build))",
      catalogSource: source,
      tmdbLogo: logo
    )
  }
}
