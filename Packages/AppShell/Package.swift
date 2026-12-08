// swift-tools-version: 6.0

import PackageDescription

// The app shell both apps share: composition root, launch, navigation and player.
// Sits between the app targets and Features / Data.
let package = Package(
  name: "AppShell",
  platforms: [.tvOS(.v17), .iOS(.v17), .macOS(.v14)],
  products: [
    .library(name: "AppShell", targets: ["AppShell"])
  ],
  dependencies: [
    .package(path: "../Domain"),
    .package(path: "../Data"),
    .package(path: "../DesignSystem"),
    .package(path: "../Features"),
  ],
  targets: [
    .target(name: "AppShell", dependencies: ["Domain", "Data", "DesignSystem", "Features"]),
    .testTarget(name: "AppShellTests", dependencies: ["AppShell", "Features"]),
  ]
)
