import DesignSystem
import Domain
import SwiftUI

/// Shown when the feed can't be loaded.
struct HomeErrorView: View {
  let error: RepositoryError
  let retry: () -> Void

  @Environment(\.layoutMetrics) private var metrics

  var body: some View {
    VStack(spacing: 32) {
      Text(message)
        .font(Typography.rowTitle)
        .foregroundStyle(Palette.primaryText)
        .multilineTextAlignment(.center)
      Button("Try Again", action: retry)
    }
    .frame(maxWidth: metrics.bannerTextMaxWidth)
  }

  private var message: String {
    switch error {
    case .unavailable: "Can't connect right now. Check your network and try again."
    default: "Something went wrong while loading. Please try again."
    }
  }
}

#Preview {
  HomeErrorView(error: .unavailable) {}
    .background(Palette.background)
}
