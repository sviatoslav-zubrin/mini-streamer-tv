import SwiftUI

extension EnvironmentValues {
  /// The image loader used by `RemoteImage`. The app sets its own instance in the
  /// composition root; the default exists so previews and tests work without setup.
  public var imageLoader: ImageLoader {
    get { self[ImageLoaderKey.self] }
    set { self[ImageLoaderKey.self] = newValue }
  }
}

// A hand-written key instead of `@Entry`: `@Entry` re-evaluates its default on
// every read, which would create a new loader (and an empty cache) each time.
private enum ImageLoaderKey: EnvironmentKey {
  static let defaultValue = ImageLoader()
}

/// Displays a remote image at a fixed size, downsampled to that size, with a
/// placeholder while loading or when `url` is `nil` or fails to load.
public struct RemoteImage<Placeholder: View>: View {
  private let url: URL?
  private let size: CGSize
  private let placeholder: Placeholder

  @Environment(\.imageLoader) private var loader
  @Environment(\.displayScale) private var displayScale
  @State private var image: CGImage?

  public init(url: URL?, size: CGSize, @ViewBuilder placeholder: () -> Placeholder) {
    self.url = url
    self.size = size
    self.placeholder = placeholder()
  }

  public var body: some View {
    ZStack {
      placeholder
      if let image {
        Image(decorative: image, scale: displayScale)
          .resizable()
          .scaledToFill()
          .transition(.opacity)
      }
    }
    .frame(width: size.width, height: size.height)
    .clipped()
    // Restarts when the URL changes and is cancelled when the view goes away
    // (e.g. a lazy cell scrolling off screen), which cancels the download.
    .task(id: url) { await load() }
  }

  private func load() async {
    image = nil
    guard let url else { return }
    let maxPixelSize = Int((max(size.width, size.height) * displayScale).rounded(.up))
    // Failures and cancellation just leave the placeholder in place; the loader logs failures.
    guard let loaded = try? await loader.image(for: url, maxPixelSize: maxPixelSize) else { return }
    withAnimation(.easeOut(duration: 0.2)) {
      image = loaded
    }
  }
}

#Preview {
  RemoteImage(url: nil, size: LayoutMetrics.platformDefault.posterSize) {
    PosterPlaceholder(title: "No Artwork")
  }
}
