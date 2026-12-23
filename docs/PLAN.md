# SpatialRig plan

## Design and boundaries

A host supplies decoded rig data and elapsed time. Scene validates the forest and
resolves world transforms. AnimationPlayer interpolates coordinates and replays
explicit handoffs. The host owns geometry, rendering, time and persistence.

Keep state local and in memory. No service or model calls, telemetry, file storage,
geometry loading, UI, renderer, skinning, physics, inverse kinematics, automatic
grasp detection or background playback. Asset strings never trigger work.

## Milestones

- **M0 · repository setup, in review.** The existing library and six deterministic
  XCTest cases are implemented. Exit requires the verified graph, reviewed PR,
  passing Studio SwiftPM tests and both generic destination builds. Local evidence
  alone leaves the Studio gate open.
- **First public release · unscheduled.** Review visibility, API and fixture
  compatibility before tagging. No feature expansion has been approved.

## Decision log

- **D1** Final names are `signalnotnoise/spatial-rig-swift` and `SpatialRig`. Private at M0.
- **D2** Use the [manifest](../Package.swift) baseline across all three platforms.
  Tools 6.4 provides the platform constants. Retain the existing Swift 6 semantics.
- **D3** Keep the Apple simd library and its tests. No dependencies, executable,
  Xcode project or separate feature target are needed.
- **D4** Use Studio for the shared SDK generation. Restrict the runner to trusted
  repository events and isolate each matrix leg.
- **D5 · open** Reconsider visibility at the first public release.
