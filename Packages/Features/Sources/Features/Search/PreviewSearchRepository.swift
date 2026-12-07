import Domain
import Foundation

/// Repository for previews: title search over `HomeFeed.sample`.
struct PreviewSearchRepository: SearchRepository {
  func search(query: String, page: Int) async throws(RepositoryError) -> Page<MediaItem> {
    let items = HomeFeed.sample.shelves
      .flatMap(\.items)
      .filter { $0.title.localizedCaseInsensitiveContains(query) }
    var seen = Set<MediaID>()
    return Page(items: items.filter { seen.insert($0.id).inserted }, page: 1, totalPages: 1)
  }
}
