import Domain
import Features
import SwiftUI

/// Navigation shell for tvOS: Home at the root, Detail pushed on selection.
///
/// Navigation lives in the app target, not in Features: screens only report
/// intents (`onSelect`, `onPlay`) and the shell decides where they lead. On tvOS
/// the Menu button pops the stack automatically; nothing here overrides it.
struct RootView: View {
  let homeViewModel: HomeViewModel
  let detailRepository: any MediaDetailRepository

  @State private var path: [MediaItem] = []

  var body: some View {
    NavigationStack(path: $path) {
      HomeView(viewModel: homeViewModel) { item in
        path.append(item)
      }
      .navigationDestination(for: MediaItem.self) { item in
        DetailView(
          viewModel: DetailViewModel(item: item, repository: detailRepository),
          // TODO: start playback via PlayerService (roadmap step 4).
          onPlay: {}
        )
      }
    }
  }
}
