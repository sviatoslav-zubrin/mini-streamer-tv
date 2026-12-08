import SwiftUI

/// Round placeholder with a person's initials, shown while a profile photo loads
/// or when there is none.
public struct ProfilePlaceholder: View {
  private let name: String

  public init(name: String) {
    self.name = name
  }

  public var body: some View {
    ZStack {
      Circle().fill(Palette.placeholder)
      Text(Self.initials(of: name))
        .font(Typography.placeholderTitle)
        .foregroundStyle(Palette.secondaryText)
    }
    .accessibilityHidden(true)
  }

  /// First letters of the first and last words, e.g. "Timothée Chalamet" → "TC".
  nonisolated static func initials(of name: String) -> String {
    let words = name.split(whereSeparator: \.isWhitespace)
    let letters = [words.first, words.count > 1 ? words.last : nil].compactMap { $0?.first }
    return String(letters).uppercased()
  }
}

#Preview {
  ProfilePlaceholder(name: "Timothée Chalamet")
    .frame(width: LayoutMetrics.platformDefault.castProfileSize, height: LayoutMetrics.platformDefault.castProfileSize)
}
