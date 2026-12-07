//
//  MiniStreamerTVApp.swift
//  MiniStreamerTV
//
//  Created by Slava Zubrin on 2026-11-20.
//

import AVFoundation
import DesignSystem
import Features
import SwiftUI
import os

@main
struct MiniStreamerTVApp: App {
  // Composition root: the only place that knows concrete implementations.
  private let dependencies = AppDependencies.live()
  private let imageLoader = ImageLoader()

  init() {
    Self.configureAudioSession()
  }

  var body: some Scene {
    WindowGroup {
      LaunchView(dependencies: dependencies)
        .environment(\.imageURLResolver, dependencies.imageURLResolver)
        .environment(\.imageLoader, imageLoader)
        .preferredColorScheme(.dark)
    }
  }

  /// `.playback` + `.moviePlayback` is the recommended setup for a video app:
  /// audio keeps playing with the Silent switch / other apps' audio rules, and the
  /// system tunes audio processing for film and TV content.
  private static func configureAudioSession() {
    do {
      try AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
    } catch {
      Logger(subsystem: "MiniStreamer", category: "Playback")
        .error("Couldn't configure audio session: \(String(describing: error), privacy: .public)")
    }
  }
}
