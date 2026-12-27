Canonical map of the repository. See [architecture](wiki/01-Architecture.md)
for data flow, [the plan](PLAN.md) for design and the [graph](knowledge-graph.md)
for file and symbol lookups.

## Storage boundaries

| Boundary | Owns | Versioning |
| --- | --- | --- |
| Public GitHub repository | Package, tests, fixtures, docs and workflow | Git commits and PRs |
| Local checkout | Ignored .build/, .swiftpm/, DerivedData and IDE state | Disposable SwiftPM and Xcode outputs |
| Studio job | Ignored .spatial-rig-ci/ checkout, caches and temporary output | Run ID, attempt and platform, cleaned at exit |
| Host or user | Geometry, serialized inputs, live scene and clock | Host controls storage and lifetime |

## Tracked tree

```text
.agents/skills/swift-docs-setup/
  SKILL.md                    Portable Swift Docs Setup instructions
.github/
  scripts/
    check-platform.sh         Shared graph, test and destination checks
  workflows/
    ci.yml                    Hosted job and optional Studio matrix
.gitignore                    Local build and IDE exclusions
AGENTS.md                     Repository router
CLAUDE.md                     Pointer to the router
LICENSE                       MIT license and copyright notice
Package.swift                 Products, targets, deployment and language
README.md                     Installation, usage, contracts and license
Sources/SpatialRig/
  AnimationClip.swift         Keys, handoffs and pickup orientation checks
  AnimationPlayer.swift       Validation, sampling and topology snapshots
  JointAxis.swift             Motion, axis and limits
  JointComponent.swift        Pivot and normalized axis composition
  Pose.swift                  Coordinates by joint ID
  RigDefinition.swift         Rest hierarchy and node records
  RigError.swift              Domain errors
  Scene.swift                 Forest, world evaluation and socket edits
  Transform.swift             Uniform scale, normalized rotation and translation
Tests/SpatialRigTests/
  SceneTests.swift            Six deterministic XCTest cases
  Fixtures/
    Arm.json                  Hinged arm and free prop
    Swing.json                Looping arm motion
    Turret.json               Out-of-order hierarchy and recoil
docs/
  CODING-STANDARDS.md         Engineering and compatibility rules
  FILE-STRUCTURE.md           This inventory
  PLAN.md                     Milestones and decisions
  knowledge-graph.json        Machine-readable ownership and edges
  knowledge-graph.md          Human task and symbol index
  wiki/
    01-Architecture.md        Host-to-library data flow
    02-Rigs.md                Evaluation and sockets
    03-Playback.md            Time and handoffs
    04-Build-and-CI.md        Reproduction and verification
scripts/
  verify-kg.py                Graph and tracked path checker
```
