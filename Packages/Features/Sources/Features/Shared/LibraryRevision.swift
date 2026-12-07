import SwiftUI

extension EnvironmentValues {
  /// Bumped by the app whenever the user's library may have changed outside the
  /// current screen (e.g. progress saved when the player closes). Screens showing
  /// library state use it as a `.task(id:)` to refresh.
  @Entry public var libraryRevision = 0
}
