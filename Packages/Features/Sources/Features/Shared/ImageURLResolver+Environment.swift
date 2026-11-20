import CoreGraphics
import Domain
import Foundation
import SwiftUI

extension EnvironmentValues {
  /// Resolves `ImageAsset`s to URLs. Set once by the app's composition root;
  /// `nil` (the default, e.g. in previews) makes views show placeholders.
  @Entry public var imageURLResolver: (any ImageURLResolver)? = nil
}

extension Optional where Wrapped == any ImageURLResolver {
  /// URL for `asset` displayed `pointWidth` points wide on a screen with `displayScale`.
  func url(for asset: ImageAsset?, pointWidth: CGFloat, displayScale: CGFloat) -> URL? {
    guard let self, let asset else { return nil }
    return self.url(for: asset, pixelWidth: Int((pointWidth * displayScale).rounded(.up)))
  }
}
