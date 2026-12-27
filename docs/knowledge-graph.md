# SpatialRig knowledge graph

Human index for [the JSON graph](knowledge-graph.json), modelled on Camino.
Update both files, module ownership, the tree map and affected wiki in the
same commit. Update the plan for decisions or milestone changes.

## Shape

Arrows point to dependencies. The docs node owns repository tooling and CI.

```mermaid
flowchart LR
  tests[SpatialRigTests] --> spatial-rig[SpatialRig]
  docs[Documentation and CI]
```

## Where to find things

| Task | Start here |
| --- | --- |
| Inspect the baseline and product | [Manifest](../Package.swift) and [decisions](PLAN.md#decision-log) |
| Check redistribution terms | [MIT license](../LICENSE) and [D6](PLAN.md#decision-log) |
| Trace data flow | [Architecture](wiki/01-Architecture.md) |
| Check JSON or coordinate conventions | [Compatibility](CODING-STANDARDS.md#compatibility) |
| Diagnose a rejected pose | [Scene.apply](../Sources/SpatialRig/Scene.swift) and [rigs](wiki/02-Rigs.md) |
| Inspect skipped handoffs | [AnimationPlayer.seek](../Sources/SpatialRig/AnimationPlayer.swift) and [playback](wiki/03-Playback.md) |
| Reproduce a failure | [SceneTests](../Tests/SpatialRigTests/SceneTests.swift) and [CI](wiki/04-Build-and-CI.md) |
| Find any tracked path | [File structure](FILE-STRUCTURE.md) |

## Public release

[Installation and usage](../README.md#use-from-another-swift-package) cover tag
`0.1.1`, the first tag with the MIT license. [The plan](PLAN.md#milestones) records the consumer check and index submission.

## M0 changes

- **spatial-rig** groups the existing math, scene and player APIs by primary type.
  [Pickup validation](../Sources/SpatialRig/AnimationClip.swift) compares normalized rotations.
  [Rig evaluation](wiki/02-Rigs.md) normalizes rotations and axes to preserve distances.
- **tests** preserves the six XCTest cases and three bundled fixtures.
- **docs** adds [shared platform checks](../.github/scripts/check-platform.sh)
  for hosted Xcode 27 and opt-in Studio CI alongside the router, wiki and graph verifier.
