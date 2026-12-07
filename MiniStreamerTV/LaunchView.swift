import Data
import Domain
import SwiftUI
import os

/// Resolves the current profile before showing the app. Until a profile picker
/// exists this is the single default profile, created on first launch.
struct LaunchView: View {
  let dependencies: AppDependencies

  @State private var profileID: UUID?

  var body: some View {
    if let profileID {
      RootView(dependencies: dependencies, profileID: profileID)
    } else {
      ProgressView()
        .task { profileID = await loadProfileID() }
    }
  }

  private func loadProfileID() async -> UUID {
    do {
      try await dependencies.library.purgeExpiredCache()
      return try await dependencies.library.defaultProfile().id
    } catch {
      // Storage is broken: keep the app usable with a throwaway profile.
      // My List and progress won't be saved for this session.
      Logger(subsystem: "MiniStreamer", category: "Persistence")
        .error("Couldn't load the default profile: \(String(describing: error), privacy: .public)")
      return UUID()
    }
  }
}
