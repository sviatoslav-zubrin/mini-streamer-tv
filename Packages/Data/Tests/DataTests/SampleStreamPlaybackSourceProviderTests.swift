import Domain
import Foundation
import Testing
@testable import Data

struct SampleStreamPlaybackSourceProviderTests {
  private let provider = SampleStreamPlaybackSourceProvider()

  @Test func everyTitleMapsToTheSampleStream() async throws {
    let movie = try await provider.playbackSource(
      for: MediaID(kind: .movie, value: 1), title: "A Movie", startPosition: 0
    )
    let series = try await provider.playbackSource(
      for: MediaID(kind: .series, value: 2), title: "A Show", startPosition: 0
    )

    #expect(
      movie.url.absoluteString
        == "https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_adv_example_hevc/master.m3u8"
    )
    #expect(series.url == movie.url)
  }

  @Test func passesTitleAndStartPosition() async throws {
    let source = try await provider.playbackSource(
      for: MediaID(kind: .movie, value: 1), title: "Inception", startPosition: 90
    )

    #expect(source.title == "Inception")
    #expect(source.startPosition == 90)
  }

  @Test func negativeStartPositionStartsFromBeginning() async throws {
    let source = try await provider.playbackSource(
      for: MediaID(kind: .movie, value: 1), title: "A", startPosition: -5
    )

    #expect(source.startPosition == 0)
  }

  @Test func invalidStreamConfigurationThrowsInvalidData() async {
    var broken = URLComponents()
    broken.path = "//not-a-valid-path-without-host"
    let provider = SampleStreamPlaybackSourceProvider(stream: broken)

    await #expect(throws: RepositoryError.invalidData) {
      try await provider.playbackSource(for: MediaID(kind: .movie, value: 1), title: "A", startPosition: 0)
    }
  }
}
