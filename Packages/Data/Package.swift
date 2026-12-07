// swift-tools-version: 6.0

import PackageDescription

let package = Package(
  name: "Data",
  platforms: [.tvOS(.v17), .iOS(.v17), .macOS(.v14)],
  products: [
    .library(name: "Data", targets: ["Data"])
  ],
  dependencies: [
    .package(path: "../Domain"),
    .package(path: "../Networking"),
    .package(path: "../Persistence"),
  ],
  targets: [
    .target(
      name: "Data",
      dependencies: ["Domain", "Networking", "Persistence"],
      resources: [.process("Fixtures")]
    ),
    .testTarget(name: "DataTests", dependencies: ["Data", "Networking"]),
  ]
)
