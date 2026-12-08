//
//  MiniStreamerTVApp.swift
//  MiniStreamerTV
//
//  Created by Slava Zubrin on 2026-11-20.
//

import AppShell
import DesignSystem
import SwiftUI

@main
struct MiniStreamerTVApp: App {
  // The composition root itself is `AppDependencies` in AppShell, shared with iOS.
  private let dependencies = AppDependencies.live()
  private let imageLoader = ImageLoader()

  init() {
    AppSetup.configureAudioSession()
  }

  var body: some Scene {
    WindowGroup {
      AppRootView(dependencies: dependencies)
        .environment(\.imageLoader, imageLoader)
        .preferredColorScheme(.dark)
    }
  }
}
