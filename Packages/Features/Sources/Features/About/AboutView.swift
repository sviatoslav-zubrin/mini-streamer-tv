import DesignSystem
import SwiftUI

/// What the About screen shows. Built by the app shell, which knows the app's
/// version, data source and assets.
public struct AboutInfo {
  public let appName: String
  public let version: String
  /// Where catalog data comes from, e.g. "The Movie Database (TMDB)".
  public let catalogSource: String
  /// TMDB's logo from the app's asset catalog; `nil` until it's been added.
  public let tmdbLogo: Image?

  public init(appName: String, version: String, catalogSource: String, tmdbLogo: Image?) {
    self.appName = appName
    self.version = version
    self.catalogSource = catalogSource
    self.tmdbLogo = tmdbLogo
  }
}

/// App information and the TMDB attribution required by TMDB's API terms
/// (logo plus the exact notice text).
///
/// Nothing here is focusable, so on tvOS focus stays on the tab bar while this
/// tab is shown; the content is sized to fit one screen so nothing needs scrolling.
public struct AboutView: View {
  /// Wording required by TMDB; don't rephrase.
  public static let tmdbNotice = "This product uses the TMDB API but is not endorsed or certified by TMDB."

  private let info: AboutInfo

  @Environment(\.layoutMetrics) private var metrics

  public init(info: AboutInfo) {
    self.info = info
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: metrics.detailSectionSpacing) {
      VStack(alignment: .leading, spacing: 12) {
        Text(info.appName)
          .font(Typography.detailTitle)
          .foregroundStyle(Palette.primaryText)
        Text(info.version)
          .font(Typography.detailMetadata)
          .foregroundStyle(Palette.secondaryText)
        Text("A non-commercial learning project.")
          .font(Typography.detailOverview)
          .foregroundStyle(Palette.secondaryText)
      }

      VStack(alignment: .leading, spacing: 16) {
        detailLine("Catalog", info.catalogSource)
        detailLine("Video", "Apple's HLS sample stream for every title")
        detailLine("My List & progress", "Stored on this device only")
      }

      attribution
    }
    .frame(maxWidth: metrics.detailTextMaxWidth, alignment: .leading)
    .padding(.horizontal, metrics.screenHorizontalInset)
    .padding(.vertical, metrics.screenVerticalInset)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .background(Palette.background)
  }

  private var attribution: some View {
    VStack(alignment: .leading, spacing: 20) {
      if let logo = info.tmdbLogo {
        logo
          .resizable()
          .scaledToFit()
          .frame(height: Layout.attributionLogoHeight)
          .accessibilityLabel("TMDB")
          .accessibilityIdentifier("about.tmdbLogo")
      }
      Text(Self.tmdbNotice)
        .font(Typography.detailOverview)
        .foregroundStyle(Palette.primaryText)
        .accessibilityIdentifier("about.tmdbNotice")
    }
    .accessibilityElement(children: .contain)
  }

  private func detailLine(_ title: String, _ value: String) -> some View {
    HStack(alignment: .firstTextBaseline, spacing: 16) {
      Text(title)
        .font(Typography.detailMetadata)
        .foregroundStyle(Palette.secondaryText)
      Text(value)
        .font(Typography.detailOverview)
        .foregroundStyle(Palette.primaryText)
    }
  }
}

#Preview {
  AboutView(
    info: AboutInfo(
      appName: "MiniStreamer",
      version: "Version 0.0.1 (1)",
      catalogSource: "The Movie Database (TMDB)",
      tmdbLogo: nil
    )
  )
}
