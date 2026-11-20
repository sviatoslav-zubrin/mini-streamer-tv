//
//  MiniStreamerTVApp.swift
//  MiniStreamerTV
//
//  Created by Slava Zubrin on 2026-11-20.
//

import Data
import DesignSystem
import Features
import SwiftUI

@main
struct MiniStreamerTVApp: App {
  // Composition root: the only place that knows concrete implementations.
  @State private var homeViewModel = HomeViewModel(repository: DataFactory.fixtureHomeRepository())
  private let detailRepository = DataFactory.fixtureMediaDetailRepository()
  private let imageURLResolver = DataFactory.imageURLResolver()
  private let imageLoader = ImageLoader()

  var body: some Scene {
    WindowGroup {
      RootView(homeViewModel: homeViewModel, detailRepository: detailRepository)
        .environment(\.imageURLResolver, imageURLResolver)
        .environment(\.imageLoader, imageLoader)
        .preferredColorScheme(.dark)
    }
  }
}
