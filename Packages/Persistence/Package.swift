// swift-tools-version: 6.0

import PackageDescription

let package = Package(
  name: "Persistence",
  platforms: [.tvOS(.v17), .iOS(.v17), .macOS(.v14)],
  products: [
    .library(name: "Persistence", targets: ["Persistence"])
  ],
  dependencies: [
    .package(path: "../Domain")
  ],
  targets: [
    .target(name: "Persistence", dependencies: ["Domain"]),
    .testTarget(name: "PersistenceTests", dependencies: ["Persistence"]),
  ]
)
