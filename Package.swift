// swift-tools-version: 6.4
// SpatialRig — pose articulated rigid objects and play caller-timed clips.
//
// SpatialRig (sole library product, Apple simd only) <- SpatialRigTests (XCTest).
// The 27 SDK generation is the shared baseline. Tools 6.4 exposes its platform
// constants. Swift 6 mode preserves the original package's concurrency checks.
import PackageDescription

let package = Package(
  name: "SpatialRig",
  platforms: [.macOS(.v27), .iOS(.v27), .visionOS(.v27)],
  products: [.library(name: "SpatialRig", targets: ["SpatialRig"])],
  targets: [
    .target(name: "SpatialRig"),
    .testTarget(
      name: "SpatialRigTests", dependencies: ["SpatialRig"], resources: [.copy("Fixtures")])
  ],
  swiftLanguageModes: [.v6]
)
