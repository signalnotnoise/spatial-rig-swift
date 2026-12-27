# SpatialRig plan

## Design and boundaries

A host supplies decoded rig data and elapsed time. Scene validates the forest and
resolves world transforms. AnimationPlayer interpolates coordinates and replays
explicit handoffs. The host owns geometry, rendering, time and persistence.

Keep state local and in memory. No service or model calls, telemetry, file storage,
geometry loading, UI, renderer, skinning, physics, inverse kinematics, automatic
grasp detection or background playback. Asset strings never trigger work.

## Milestones

- **M0 · complete.** [PR #1](https://github.com/signalnotnoise/spatial-rig-swift/pull/1)
  merged at `535d210`. [Hosted CI](https://github.com/signalnotnoise/spatial-rig-swift/actions/runs/52104858444)
  verified the graph, ran the macOS suite and built for iOS and visionOS.
- **0.1.0 · public tag.** A clean SwiftPM consumer resolved the tagged library
  and ran the README example with the arm and swing fixtures. The Swift
  Package Index [submission](https://github.com/SwiftPackageIndex/PackageList/issues/17064)
  passed initial validation and generated [PackageList PR #17065](https://github.com/SwiftPackageIndex/PackageList/pull/17065).
- **0.1.1 · MIT license.** A clean consumer fetched the tagged package,
  verified the license against the repository copy and reproduced all five
  asset IDs from the README example.

## Decision log

- **D1** Final names are `signalnotnoise/spatial-rig-swift` and `SpatialRig`. Private at M0.
- **D2** Use the [manifest](../Package.swift) baseline across all three platforms.
  Tools 6.4 provides the platform constants. Retain the existing Swift 6 semantics.
- **D3** Keep the Apple simd library and its tests. No dependencies, executable,
  Xcode project or separate feature target are needed.
- **D4 · revised** Follow HybridMetal's two-lane setup. The original Studio-only
  jobs queued with no registered runner. Use hosted `xcode-27` for the package
  baseline and reserve the isolated Studio matrix for explicit opt-in after
  runner registration and environment protection.
- **D5** Made the repository public on 2026-12-27 and tagged the reviewed M0 commit as `0.1.0`.
- **D6** Adopt the [MIT license](../LICENSE) for SpatialRig. The original `0.1.0` tag predates the license file.
