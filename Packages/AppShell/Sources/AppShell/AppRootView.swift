// tvOS only for now: `RootView` needs Home, Detail and Search, which have no
// iOS views yet (roadmap step 7, chunk 3).
#if os(tvOS)
import Data
import Domain
import Features
import SwiftUI
import os

/// The root of the app: the one view an app target puts in its window.
///
/// Prepares what the app needs before showing it: the current profile (until a
/// profile picker exists, the single default profile created on first launch)
/// and the image URL configuration (live TMDB needs one request for it).
public struct AppRootView: View {
  private struct Session {
    let profileID: UUID
    let imageURLResolver: any ImageURLResolver
  }

  private let dependencies: AppDependencies

  @State private var session: Session?

  public init(dependencies: AppDependencies) {
    self.dependencies = dependencies
  }

  public var body: some View {
    if let session {
      RootView(dependencies: dependencies, profileID: session.profileID)
        .environment(\.imageURLResolver, session.imageURLResolver)
    } else {
      ProgressView()
        .task { session = await prepareSession() }
    }
  }

  private func prepareSession() async -> Session {
    async let profileID = loadProfileID()
    async let resolver = dependencies.makeImageURLResolver()
    return await Session(profileID: profileID, imageURLResolver: resolver)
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
#endif
