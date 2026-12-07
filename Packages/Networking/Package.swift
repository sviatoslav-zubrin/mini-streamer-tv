// swift-tools-version: 6.0

import PackageDescription

let package = Package(
  name: "Networking",
  platforms: [.tvOS(.v17), .iOS(.v17), .macOS(.v14)],
  products: [
    .library(name: "Networking", targets: ["Networking"])
  ],
  targets: [
    .target(name: "Networking"),
    .testTarget(name: "NetworkingTests", dependencies: ["Networking"]),
  ]
)
