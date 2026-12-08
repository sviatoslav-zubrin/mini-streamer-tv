# Mini Streamer

A streaming-style media browser (Netflix / Apple TV+ style). Primary target is **tvOS**; also runs on **iOS/iPadOS**. **macOS is planned later** — don't block it, don't build for it yet.

This is a non-commercial learning/portfolio project. The author is an experienced iOS developer who is new to tvOS, so when making tvOS-specific choices (focus, remote input, 10-foot UI), briefly explain the *why* in PR descriptions or code comments.

## Tech stack

- Swift 6 (strict concurrency on), SwiftUI, Observation (`@Observable`), async/await
- **SwiftData** for local persistence (My List, watch progress, cached metadata)
- **Custom networking layer** on `URLSession` (no Alamofire/Moya). No third-party dependencies unless discussed first.
- AVKit / AVFoundation for playback (public HLS stream; TMDB provides metadata and images only, no video)
- Swift Testing for new unit tests (XCTest only where needed, e.g. UI tests)
- Deployment targets: tvOS 17, iOS 17, macOS 14 (later). Raise only if a needed API requires it.

## Architecture: Clean Architecture + MVVM

Dependency rule: **dependencies point inward**. Nothing in Domain knows about SwiftUI, SwiftData, URLSession, or TMDB.

```
App targets (tvOS / iOS / macOS later)   ← entry points, assets
        │
   AppShell   ← composition root, navigation, player (shared by the apps)
        │        also uses Domain, Data, DesignSystem
   Features (Home, Detail, Player, Search, Profile)   ← Views + ViewModels
        │
   DesignSystem  ·  Domain  ←──── Data ────→ Networking
                    ▲  ▲           │
                    │  │           └──────→ Persistence (SwiftData)
                    │  └──────────────────────────┘
                    └── entities, repository protocols, use cases
```

### Layers

- **Domain** — entities (`Title`, `Season`, `WatchProgress`…), repository protocols, use cases *only where there is real business logic*. Pure Swift, Foundation only, platform-agnostic.
- **Data** — repository implementations, TMDB DTOs (`Codable`), DTO→entity mappers, remote/local data sources. Depends on Domain, Networking, Persistence.
- **Networking** — generic, TMDB-agnostic HTTP client: request builder, endpoint protocol, error mapping, retry/cancellation. No Domain types.
- **Persistence** — SwiftData `@Model` types, `ModelContainer` setup, local data source implementations. Depends on Domain: its `@ModelActor` `LocalStore` returns Domain entities. SwiftData models never leave this package; map to Domain entities at the boundary. Data's repositories wrap the store (error mapping, future sync).
- **DesignSystem** — shared UI primitives: colors, typography, layout constants, image loading/caching, reusable components. Platform differences are handled here with `#if os(...)`.
- **Features** — SwiftUI Views and `@Observable` ViewModels, one module/folder per feature. ViewModels depend on repository protocols / use cases, never on concrete Data types.
- **AppShell** — what both apps share above Features: composition root (`AppDependencies`, builds the dependency graph), launch, navigation shell (`TabView`, `NavigationStack`), the `AVPlayerViewController` wrapper and audio session setup. Depends on Domain, Data, DesignSystem, Features. Public API is `AppDependencies.live()`, `AppRootView` and `AppSetup`.
- **App targets** — thin: the `@main` entry point, assets (app icon, TMDB logo) and later extensions such as Top Shelf.

Keep it simple: `ViewModel → Repository protocol → Remote/Local data source`. Do not add use cases, coordinators, or generic abstractions without a concrete need.

### Modularization with SPM

Layers live in **local Swift packages** under `Packages/` so the compiler enforces boundaries (a package cannot import what it doesn't declare).

```
MiniStreamer.xcodeproj
├── MiniStreamerTV/              # tvOS app target
├── MiniStreamer/                # iOS + iPadOS app target
├── Config/                      # xcconfig files + App-Info.plist, shared by both apps
├── Packages/
│   ├── Domain/
│   ├── Networking/
│   ├── Persistence/
│   ├── Data/
│   ├── DesignSystem/
│   ├── Features/                # may split per feature later
│   └── AppShell/
└── CLAUDE.md
```

Rules:
- Each package declares `platforms: [.tvOS(.v17), .iOS(.v17), .macOS(.v14)]` so macOS stays buildable.
- Allowed dependencies only follow the diagram above. If you need a new edge, stop and ask.
- Public API of a package is minimal: mark things `public` only when another package needs them.
- Package-level unit tests live in each package's `Tests/` and must run with `swift test` without a simulator where possible (Domain, Networking, Data mappers).
- Split a package further only when there's a real reason (build time, boundary violation, reuse). Don't pre-split.

## Platform guidelines

### Shared across platforms
- Domain, Data, Networking, Persistence, and ViewModels are platform-agnostic. No `#if os(...)` in them.
- Platform differences belong in Views, DesignSystem, AppShell, or the app target. Prefer small protocols injected from AppShell (e.g. `PlayerService`) over `#if` scattered through features.
- Use `#if os(tvOS)` / `#if os(iOS)` sparingly and as locally as possible; prefer separate files (`Foo+tvOS.swift`) when a block grows past a few lines.

### tvOS (primary)
- **Focus state lives in Views** (`@FocusState`, `focusSection()`, `prefersDefaultFocus`, `defaultFocus`). ViewModels may hold domain-level state such as `lastSelectedItemID`, never `FocusState`.
- Restore focus after returning from Detail using the ViewModel's last-selected ID, applied by the View.
- **Remote input** (`onExitCommand`, `onPlayPauseCommand`, `onMoveCommand`) is handled in Views and forwarded to the ViewModel as intents (`viewModel.send(.select(id))`). Menu button = back; never override it on the root screen.
- Custom focus effects live in reusable components (`FocusableCard`, `CarouselRow`) in DesignSystem — don't reimplement per screen.
- 10-foot UI: respect safe areas / overscan, large type, generous spacing, minimum focusable target sizes. Layout constants go in DesignSystem, not hard-coded in Views.
- Performance: `LazyHStack`/`LazyVStack`, downsample images to display size, cancel image loads for off-screen cells, avoid heavy work in `body`.
- Playback: `AVPlayerViewController` hidden behind a small `PlayerService`/protocol. Custom overlay must not break the default transport controls or Menu-button behavior.
- Local storage on tvOS can be purged by the system. **Treat everything on disk as re-creatable**, cache only what can be re-downloaded, and treat anything that must survive (My List, watch progress) as needing a sync/backup strategy. Flag any persistence decision for tvOS explicitly and verify it on device/simulator — do not assume iOS behavior.
  - **Current decision:** My List, watch progress and profiles are stored **on device only** (SwiftData), at `Library/Caches/MiniStreamer.store` (chosen in AppShell's `AppDependencies`; verified on the simulator, still to verify on a real Apple TV). The purge risk is accepted: a purged store means a new default profile with an empty library. A sync/backup layer, if added, goes into Data's `Local*Repository` types; callers only see the Domain protocols.

### iOS / iPadOS
- Same ViewModels; touch-first Views (`Foo+iOS.swift`). Use size classes for iPad layouts: screens pick a `LayoutMetrics` preset (`compact` / `regular`) and pass it down in `\.layoutMetrics`.
- The store is at `Application Support/MiniStreamer.store`: unlike on tvOS, it persists.
- The player has its own close button, since `AVPlayerViewController` in a SwiftUI full-screen cover shows none.
- Don't carry tvOS-only focus APIs into iOS views.

### macOS (later)
- Not a target yet. Just avoid iOS/tvOS-only APIs in shared packages (`UIKit` imports) so adding it later is cheap.

## Domain model

Three separate model families. **Never share a type across them**; map at the boundary.

| Family | Lives in | Notes |
|---|---|---|
| Domain entities | `Domain` | `Sendable` value types, no TMDB/SwiftData/SwiftUI knowledge |
| DTOs | `Data` | `Codable`, mirror TMDB JSON, never leave the package |
| `@Model` records | `Persistence` | SwiftData only, never leave the package |

### Entities (`Domain`)

| Entity | Purpose | Key fields |
|---|---|---|
| `MediaID` | Identity; TMDB movie/TV IDs can collide, so the ID carries its kind | `kind: MediaKind`, `value: Int` |
| `MediaKind` | Enum | `movie`, `series` |
| `MediaItem` | Lightweight summary for cards, rows, search results | `id`, `title`, `overview`, `poster`, `backdrop`, `releaseYear`, `rating`, `genreIDs` |
| `MediaDetail` | Detail screen | `item: MediaItem`, `tagline`, `genres`, `runtime`, `status`, `cast`, `seasonCount?`, `logo?` |
| `Genre` | Genre label | `id`, `name` |
| `CastMember` | Cast list | `id`, `name`, `character`, `profile: ImageAsset?` |
| `ImageAsset` | TMDB image path + role, **no URL** | `path`, `kind: poster / backdrop / logo / profile` |
| `Shelf` | One horizontal carousel | `id`, `title`, `kind: trending / popular / topRated / genre(Genre)`, `items: [MediaItem]` |
| `HomeFeed` | Whole Home screen | `featured: MediaItem`, `shelves: [Shelf]` |
| `Page<T>` | Pagination | `items`, `page`, `totalPages` |
| `Profile` | Profile picker | `id: UUID`, `name`, `avatar`, `isKids` |
| `WatchProgress` | Resume / Continue Watching | `mediaID`, `profileID`, `position`, `duration`, `updatedAt`, computed `fraction`, `isFinished` |
| `ListEntry` | My List item | `mediaID`, `profileID`, `addedAt` |
| `ContinueWatchingEntry` | Continue Watching row item | `item: MediaItem`, `progress: WatchProgress` |
| `PlaybackSource` | What the player needs | `url`, `title`, `startPosition` |

### Model rules

- `MediaItem` (light, used in rows) and `MediaDetail` (full, used on Detail) stay separate. Don't add detail-only fields to `MediaItem`.
- `ImageAsset` holds only a path and role. The final URL depends on TMDB's image configuration (base URL, size) and is resolved in `Data`/`DesignSystem` for the size the view needs. Domain never builds image URLs.
- TMDB has no video. `PlaybackSource` comes from a `PlaybackSourceProvider` protocol that maps any `MediaID` to the public HLS sample stream. Nothing else should know where streams come from.
- Progress and My List are keyed by `profileID`. Don't add global (profile-less) state for them.
- Search returns `Page<MediaItem>`; no separate search-result entity.
- Out of scope for now: seasons/episodes, reviews, trailers, person pages. Don't add them without asking.

### DTOs (`Data`)

`MovieDTO`, `TVShowDTO`, `MovieDetailDTO`, `CreditsDTO`, `GenreListDTO`, `PagedResponseDTO<T>`, `ImageConfigurationDTO`. Mappers convert DTO → Domain entity; mapper tests use fixture JSON.

### SwiftData records (`Persistence`)

Keep this small and store only what can't be re-downloaded (tvOS storage can be purged):

- `ProgressRecord`: `mediaKindRaw`, `tmdbID`, `profileID`, `position`, `duration`, `updatedAt`
- `ListRecord`: `mediaKindRaw`, `tmdbID`, `profileID`, `addedAt`
- `ProfileRecord`
- Optional `CachedMediaRecord` for offline-ish rendering: purgeable cache, subject to TMDB's cache TTL.

Store `kind` as a raw string/int and the TMDB ID as `Int`. Don't store Domain enums with associated values directly in SwiftData.

Each record has a string `key` with `@Attribute(.unique)` (e.g. `"<profileID>|<kind>|<tmdbID>"`) so saves update instead of duplicating; `#Unique` needs iOS/tvOS 18. `CachedMediaRecord` (title summaries for My List / Continue Watching) expires after `LocalStore.cacheMaxAge` and is purged at launch.

## Data & TMDB

- Source: TMDB API (metadata and images). Attribution is mandatory: show the TMDB logo and the text "This product uses the TMDB API but is not endorsed or certified by TMDB" in the About/Credits screen.
- API key/token is read from a git-ignored `Secrets.xcconfig` (see `Secrets.example.xcconfig`). **Never commit keys, never log them.** It reaches both apps through `Config/App.xcconfig` (their base configuration) and the shared `Config/App-Info.plist`.
- Respect TMDB's cache guidance (don't keep cached TMDB data longer than the permitted TTL).
- Development flow: start with bundled JSON fixtures of saved TMDB responses (`Fixtures/`), then switch to live calls behind the same repository protocols. Previews, UI tests and unit tests should use the fixtures.
- Playback uses a public HLS sample stream (e.g. Apple's `bipbop_adv_example_hevc`), configured in one place.

## Code conventions

- Swift API Design Guidelines. `final` by default, `struct` over `class` unless identity/Observation needed.
- `@Observable @MainActor` ViewModels; async work via structured concurrency; no `DispatchQueue` unless unavoidable.
- Domain entities are `Sendable` value types. DTOs are separate from entities and never reach Views.
- Errors: typed errors per layer, mapped at layer boundaries. ViewModels expose a simple view state (`idle / loading / loaded / failed`).
- Dependency injection via initializers (protocol types). No singletons, no service locators. Composition happens in AppShell's `AppDependencies`.
- SwiftUI Views stay small; extract subviews instead of nesting. Every reusable component gets a `#Preview`.
- No force unwraps or `try!` outside tests/previews. No `print` — use `os.Logger`.
- Prefer SwiftLint/swift-format if configured; follow the repo config rather than personal style.

## Testing

- Domain use cases and ViewModels: unit tests with fake repositories (hand-written fakes, no mocking framework).
- Data: mapper tests and repository tests against fixture JSON and a stubbed `URLProtocol`/HTTP client.
- Persistence: tests with an in-memory `ModelContainer`.
- UI/focus: a small set of UI tests on tvOS driving the Siri Remote via `XCUIRemote` for focus traversal and focus restoration, and a few touch flows on iOS.
- New logic ships with tests. Don't change production code just to make a test pass without saying so.

## Build & run

```bash
# Package tests (fast, no simulator; tvOS-only views are compiled out on macOS)
swift test --package-path Packages/Domain
swift test --package-path Packages/Persistence
swift test --package-path Packages/Data
swift test --package-path Packages/DesignSystem
swift test --package-path Packages/Features
swift test --package-path Packages/Networking
swift test --package-path Packages/AppShell

# Compile a package's tvOS-only code
(cd Packages/Features && xcodebuild build -scheme Features -destination 'generic/platform=tvOS Simulator')

# UI tests of both apps pass -useFixtures (no token or live data) and
# -uiTestsInMemoryStore (each run starts with an empty library)

# tvOS app
xcodebuild -scheme MiniStreamerTV -destination 'platform=tvOS Simulator,name=Apple TV 4K (4th generation)' test

# iOS app, on an iPhone and on an iPad
xcodebuild -scheme MiniStreamer -destination 'platform=iOS Simulator,name=iPhone 17' test
xcodebuild -scheme MiniStreamer -destination 'platform=iOS Simulator,name=iPad Pro 11-inch (M5)' test
```

Before finishing a change: build the tvOS **and** iOS schemes, and run the tests of every package you touched.

## Working agreements for Claude

- Read the relevant package's code before changing it; follow the existing patterns.
- Respect the dependency rule. If a change seems to need a new dependency between packages, or a new third-party library, stop and ask.
- Keep changes small and focused; one concern per PR/commit.
- Don't edit `.pbxproj` by hand if avoidable; prefer SPM packages and file-system-synchronized groups. If a project-file change is necessary, say so explicitly.
- When something is tvOS-specific or surprising (focus quirks, remote behavior, purged storage), explain it in a short comment or in your summary.
- Don't guess about tvOS/SwiftData behavior you can't verify; say what is unverified and how to check it (simulator vs. device).
- Don't commit secrets, `.xcuserdata`, or build artifacts.

## Suggested build order (roadmap)

1. Static Home with one carousel and custom focus visuals (fixture data)
2. Multiple rows + featured banner, focus sections
3. Detail screen, navigation, focus restoration
4. Playback (`PlayerService` + AVKit)
5. Search + persistence (My List, watch progress)
6. Live TMDB client behind the repository protocols
7. iOS/iPadOS target polish
8. Stretch: Top Shelf extension, UIKit `UICollectionView` carousel for comparison, macOS target
