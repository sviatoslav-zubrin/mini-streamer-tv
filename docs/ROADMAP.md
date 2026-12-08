# MiniStreamer: roadmap and next steps

Working plan to continue from in a new session. Read together with `CLAUDE.md`
(architecture, conventions, platform rules). Last updated: 2026-12-08.

## How we work

- Work is split into **chunks**. After each chunk: tests pass, a short summary, then **stop**.
  The user reviews and **commits** themselves. Don't run `git commit`, `git push`, or other
  history-changing git commands.
- Before stopping: `swift test` for every touched package, build the tvOS **and** iOS schemes,
  and run the tvOS UI tests (11 at the moment) on the Apple TV 4K simulator.
- Project-file changes: build settings through Xcode's build-setting tool. Adding packages,
  linking products, base configurations and target membership are done by the user in Xcode,
  with exact steps provided. Don't hand-edit `project.xcproj`.
- Report anything unverified (tvOS/SwiftData behavior, device-only behavior) instead of assuming.
- Xcode often only partly stages files; remind the user to `git add -A <paths>` before committing.

## Status

| Step | What | State |
|---|---|---|
| 1–2 | Home: featured banner, shelves, custom focus, per-row focus memory | ✅ done |
| 3 | Detail, navigation, focus restoration (explicit restoration kept as a backup to the system's) | ✅ done |
| 4 | Playback: `AVPlayerViewController`, HLS sample stream | ✅ done |
| 5a | Search (TabView shell, `.searchable`, debounced ViewModel) | ✅ done |
| 5b | SwiftData persistence: My List, watch progress, Continue Watching, Resume, default profile | ✅ done |
| 6 | Live TMDB: Networking package, TMDB data source, xcconfig token, image configuration, About tab with attribution | ✅ done (TMDB logo asset still to add, see below) |
| 7 | iOS / iPadOS app | ⏳ **next**, planned below |
| 8 | Stretch: Top Shelf, UIKit carousel, macOS | ⏸ not planned in detail |

Packages: `Domain`, `Networking`, `Persistence`, `Data`, `DesignSystem`, `Features` (+ `AppShell` in step 7).
Key app-side facts:
- **Fixtures vs live:** the app uses fixtures without a token, and always with `-useFixtures`.
- **UI tests:** they pass `-useFixtures -uiTestsInMemoryStore`.
- **Token:** lives in git-ignored `Config/Secrets.xcconfig`, included by `Config/App.xcconfig`, which is the target's base configuration.
- **Opt-in live checks:** run them with
  `TMDB_ACCESS_TOKEN=… swift test --package-path Packages/Data --filter LiveTMDBTests`.

## Step 7: iOS / iPadOS (agreed plan)

### Context

The iOS target `MiniStreamer` is still Xcode's multiplatform template:
- It supports iPhone, iPad, visionOS and macOS, with the macOS sandbox and outgoing network connections off.
- It uses Swift 5 and targets iOS 27.2.
- It contains only `ContentView` and the app file.

Everything below the views is already shared: Domain, Data, Networking, Persistence, DesignSystem, and all ViewModels with their tests. Step 7 adds touch views and an iOS app.

### Decisions

- **Target:** reuse `MiniStreamer`, restricted to iPhone and iPad, Swift 6, iOS 17. It can be renamed to `MiniStreamerIOS` later.
- **Layout:** one set of touch views adapting with size classes. **Compact** covers iPhone and iPad in split view; **regular** is full-screen iPad, with bigger posters and a wider Detail.
- **Shared app-shell code goes into a new `AppShell` package** used by both apps. It's a new layer between the app targets and Features/Data, so update CLAUDE.md's diagram.
- **Pacing:** a stop after each chunk.

### Code to reuse

- **ViewModels:** `HomeViewModel`, `DetailViewModel`, `SearchViewModel`, all platform-neutral and tested.
- **Shared views:** `FeaturedBanner`, `DetailHeader`, `CastCard`, `MediaCard`, `BackdropView`, `AboutView`, plus the `\.imageURLResolver` and `\.libraryRevision` environment values.
- **DesignSystem:** `CarouselRow` (its focus code is tvOS-only), `FocusableCard` (press feedback only on iOS), `ProfileCard`, `RemoteImage`, `ProgressBar`, and the `Layout` iOS values under `#else`.
- **App shell, today in `MiniStreamerTV/`:** `AppDependencies`, `LaunchView`, `RootView`, `PlayerView` (+ `ProgressReporter`), `AboutInfo+App`, the audio-session setup.
- **Config:** `Config/App.xcconfig`, `Secrets.xcconfig`, `Config/MiniStreamerTV-Info.plist` (the `TMDBAccessToken` key).

### Chunk 1: iOS target setup

- **Build settings, changed with the build-setting tool** on `MiniStreamer`, `MiniStreamerTests` and `MiniStreamerUITests`:
  - `SUPPORTED_PLATFORMS = iphoneos iphonesimulator`
  - `TARGETED_DEVICE_FAMILY = 1,2`
  - `SWIFT_VERSION = 6.0`
  - `IPHONEOS_DEPLOYMENT_TARGET = 17.0`
  - remove the macOS and visionOS deployment targets and the macOS-only sandbox, hardened-runtime and file-access settings
- **Info.plist:** rename `Config/MiniStreamerTV-Info.plist` to `Config/App-Info.plist`, shared by both apps. Point both targets' `INFOPLIST_FILE` at it.
- **User, in Xcode:** set **App** (`Config/App.xcconfig`) as the base configuration for `MiniStreamer`, Debug and Release.
- **Check:** both apps build, and the iOS Info.plist contains `TMDBAccessToken`.

### Chunk 2: AppShell package

- **New `Packages/AppShell`**, depending on Domain, Data, DesignSystem and Features. Platforms tvOS 17 and iOS 17; macOS 14 is declared, with UIKit-only parts behind `#if canImport(UIKit)`.
- **Moved from `MiniStreamerTV/`:** `AppDependencies`, `LaunchView`, `RootView`, `PlayerView` and `ProgressReporter`, the `AboutInfo` factory, and the audio-session setup.
  - Small public API: `AppDependencies.live()`, `AppRootView(dependencies:)` (`LaunchView` renamed), `AppSetup.configureAudioSession()`.
- **Platform differences, kept inside AppShell:**
  - **Store location:** tvOS keeps **Caches**, since only Caches is reliably writable there and it's purgeable. iOS uses **Application Support**, which is persistent. Comment the reason.
  - **Player:** shared `PlayerView` plus `+iOS` / `+tvOS` parts. On tvOS Menu closes it. On iOS, `AVPlayerViewController` inside a SwiftUI full-screen cover shows no Done button, so add a close control that doesn't cover the system transport bar. Verify on the simulator.
- **The tvOS app becomes thin:** setup plus `AppRootView(dependencies: .live())` with the image loader in the environment.
- **Tests (`swift test`):** `AppDependencies.catalogSource` (fixtures argument, empty token, unresolved `$(…)`, real token) and the `AboutInfo` text.
- **User, in Xcode:** add `Packages/AppShell` as a local package and link **AppShell** to **MiniStreamerTV**.
- **Check:** all 11 tvOS UI tests still pass.

### Chunk 3: iOS views (Features and DesignSystem)

- **DesignSystem `LayoutMetrics`:**
  - Carries poster size, cast photo size, insets, banner/header heights and text width.
  - Presets `.tv`, `.compact` and `.regular`, passed through the environment as `\.layoutMetrics` (default `.tv` on tvOS, `.compact` elsewhere).
  - `CarouselRow`, `ProfileCard` and the cards read it instead of fixed `Layout.*`, so tvOS doesn't change.
  - Uses DesignSystem's own size-class enum; SwiftUI's `UserInterfaceSizeClass` doesn't exist on macOS.
- **iOS views with the same public names and initializers as tvOS**, so `RootView` uses them unchanged. Each sets `\.layoutMetrics` from `horizontalSizeClass`.
  - **`Home/iOS/HomeView+iOS.swift`:** vertical scroll with the banner, Continue Watching, My List and the shelves as horizontal rows. Tapping opens Detail; pull to refresh reloads the personal rows.
  - **`Detail/iOS/DetailView+iOS.swift`:** compact has the header with stacked Play/Resume and My List, then cast. Regular is wider, with the backdrop on the side.
  - **`Search/iOS/SearchView+iOS.swift`:** `.searchable` in the navigation bar and an adaptive grid with more columns on regular. Same states as tvOS.
  - **About:** shared, unchanged.
- **Previews** for each iOS view in compact and regular, and a small test for `LayoutMetrics` preset selection.
- **Check:** packages build for iOS, tvOS and macOS, and the tvOS UI tests still pass.

### Chunk 4: iOS app, player and tests

- **`MiniStreamer/MiniStreamerApp.swift`** becomes the same thin shell as tvOS; delete the template `ContentView`.
- **User, in Xcode:** link **AppShell** to `MiniStreamer`.
- **Navigation:** the system `TabView` (Home, Search, About), at the bottom on iPhone and the top on iPad. The sidebar style needs iOS 18.
- **iOS UI tests (`MiniStreamerUITests`)**, launched with `-useFixtures -uiTestsInMemoryStore`:
  - More Info → Detail "Dune: Part Two" → back
  - Search "dune" → result → Detail
  - My List → back → the My List row on Home
  - Play → player → close → back on Detail
- **CLAUDE.md:** add AppShell to the diagram and layer list, the iOS store location, Build & run (iOS scheme and simulator), and the shared `Config/App-Info.plist`.

### Verification (each chunk)

- `swift test` for every touched package; build the packages for the iOS and tvOS simulators.
- `BuildProject` for both schemes, test targets included. Run all tvOS UI tests after every chunk.
- From chunk 4: the iOS UI tests on an iPhone and an iPad simulator, plus screenshots of Home, Detail and Search in compact and regular layouts.
- **Unverified until it runs:**
  - how the player closes on iOS inside a full-screen cover
  - `.searchable` placement on iPad
  - that the Application Support store survives relaunch on iOS

## Step 8: stretch goals (not planned in detail)

- **Top Shelf extension (tvOS):** show Continue Watching or Trending on the Apple TV home screen. Needs a TV Services extension target and an App Group for shared data. Note that the SwiftData store sits in Caches today, so check how the extension reads it.
- **UIKit `UICollectionView` carousel** as a comparison to `CarouselRow`, using compositional layout and `remembersLastFocusedIndexPath`.
- **macOS target:** the packages already declare macOS 14. It needs a macOS app shell, pointer/keyboard views and the sandbox network entitlement.

Plan each with the user before implementing (scope questions, then chunks).

## Open follow-ups (small)

- [ ] **TMDB logo:** download it from TMDB's brand page and add an image set named exactly `tmdb-logo` to `MiniStreamerTV/Assets.xcassets`. The About tab shows it automatically, with no code change. In step 7, the iOS asset catalog needs it too.
- [ ] **CLAUDE.md for step 6:** the Networking package, the xcconfig/token setup, `-useFixtures`, opt-in `LiveTMDBTests`, the About tab.
- [ ] **TMDB cache period:** confirm `LocalStore.cacheMaxAge` (currently 6 months) against TMDB's current API terms.
- [ ] **Real Apple TV:** confirm the SwiftData store in `Library/Caches` works on a device; only the simulator has been checked.
- [ ] **tvOS 17:** nothing has run on tvOS 17 (only 27.2 simulators exist), though everything compiles against the tvOS 17 deployment target.
- [ ] Delete the template test files `MiniStreamerTVTests/MiniStreamerTVTests.swift` and `MiniStreamerTVUITests/MiniStreamerTVUITests.swift`.
- [ ] **Localization:** UI strings, including the shelf titles in Data, are plain English; there's no string catalog yet.
- [ ] **Optional:** rename the `Data` package (it shares a name with Foundation's `Data`) if that ever causes trouble.
