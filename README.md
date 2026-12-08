# Mini Streamer

A streaming-style media browser in the spirit of Netflix or Apple TV+, built for **tvOS** and
also running on **iOS / iPadOS**.

**This is a non-commercial learning project, made to get familiar with tvOS development:**
focus, Siri Remote input and designing for the 10-foot screen.

## Features

- Home with a featured banner and horizontal carousels
- Detail screen with cast
- Search
- My List, watch progress and Continue Watching, stored on the device
- Playback with the system player

Title data and artwork come from TMDB. TMDB provides no video, so every title plays the same
public Apple HLS sample stream.

## Tech

Swift 6, SwiftUI, Observation, SwiftData and AVKit, with no third-party dependencies. The code
follows Clean Architecture with MVVM, split into local Swift packages under `Packages/`.
See [`CLAUDE.md`](CLAUDE.md) for the architecture and conventions.

## Running it

Open `MiniStreamer.xcodeproj` in Xcode and run one of the schemes:

- `MiniStreamerTV` for Apple TV
- `MiniStreamer` for iPhone and iPad

Without a TMDB token the apps use bundled sample data. For live data, copy
`Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` and add your TMDB read access
token. `Secrets.xcconfig` is ignored by git; don't commit it.

## Attribution

This product uses the TMDB API but is not endorsed or certified by TMDB.
