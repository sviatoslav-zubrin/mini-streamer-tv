// swift-tools-version: 6.0

import PackageDescription

let package = Package(
  name: "Features",
  platforms: [.tvOS(.v17), .iOS(.v17), .macOS(.v14)],
  products: [
    .library(name: "Features", targets: ["Features"])
  ],
  dependencies: [
    .package(path: "../Domain"),
    .package(path: "../DesignSystem"),
  ],
  targets: [
    .target(name: "Features", dependencies: ["Domain", "DesignSystem"]),
    .testTarget(name: "FeaturesTests", dependencies: ["Features"]),
  ]
)
