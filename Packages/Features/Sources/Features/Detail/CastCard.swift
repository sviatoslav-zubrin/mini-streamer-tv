import DesignSystem
import Domain
import SwiftUI

/// One cast member, shown with the shared `ProfileCard`.
struct CastCard: View {
  let member: CastMember

  @Environment(\.imageURLResolver) private var resolver
  @Environment(\.displayScale) private var displayScale
  @Environment(\.layoutMetrics) private var metrics

  var body: some View {
    // Selecting does nothing for now: person pages are out of scope. The card is
    // still focusable so the cast row can be scrolled with the remote.
    ProfileCard(name: member.name, subtitle: member.character, imageURL: profileURL, action: {})
      .accessibilityIdentifier("detail.cast.\(member.id)")
  }

  private var profileURL: URL? {
    resolver.url(for: member.profile, pointWidth: metrics.castProfileSize, displayScale: displayScale)
  }
}

#Preview {
  CastCard(member: MediaDetail.sample.cast[0])
    .padding(LayoutMetrics.platformDefault.focusOverflow)
    .background(Palette.background)
}
