This is the SpatialRig router. Read the linked docs before broad searches. The layout follows Camino, MacBrowser, FeedRiver and VoizleKit.

## Identity and scope

Public `signalnotnoise/spatial-rig-swift` ships one SwiftPM library product. The graph is
`SpatialRig (library) ← SpatialRigTests (XCTest)`. The [manifest](Package.swift)
sets macOS 27, iOS 27 and visionOS 27 with tools 6.4 and Swift 6 mode.
The first public tag is `0.1.0`. Rig evaluation, sockets and clip playback are implemented.

Keep all scene state in caller-owned memory. No network or model calls, telemetry,
storage, asset loading, rendering, app shell, skinning, physics, inverse kinematics,
automatic contact detection or autonomous clock. Asset IDs are opaque data.

## Documentation index

- [README](README.md) gives usage and examples.
- [Plan](docs/PLAN.md) records milestones, boundaries and decisions.
- [Coding standards](docs/CODING-STANDARDS.md) define mandatory engineering and compatibility rules.
- [File structure](docs/FILE-STRUCTURE.md) maps storage and every tracked file.
- [Graph index](docs/knowledge-graph.md) maps tasks to symbols and pages.
- [Graph data](docs/knowledge-graph.json) records file ownership and reciprocal edges.
- [Architecture](docs/wiki/01-Architecture.md) traces input to output.
- [Rig evaluation](docs/wiki/02-Rigs.md) covers transforms, validation and sockets.
- [Playback](docs/wiki/03-Playback.md) covers sampling and handoffs.
- [Build and CI](docs/wiki/04-Build-and-CI.md) gives platform checks and limits.
- [Swift Docs Setup](.agents/skills/swift-docs-setup/SKILL.md) is the reusable Repo Docs Setup skill.
- [Claude pointer](CLAUDE.md) routes Claude here.

## Build and test

```sh
swift --version
swift build
swift test
xcodebuild -scheme SpatialRig -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
xcodebuild -scheme SpatialRig -destination 'generic/platform=visionOS' CODE_SIGNING_ALLOWED=NO build
/usr/bin/python3 scripts/verify-kg.py
```

[CI](.github/workflows/ci.yml) runs one hosted `xcode-27` job on main pushes
and PRs. It verifies the graph, builds and tests on macOS and compiles for
iOS and visionOS. Skipped XCTest cases fail the job. The optional Studio matrix
requires `ENABLE_STUDIO_CI=true`, a protected `mac-studio` environment and
a matching runner. Never run fork or Dependabot PR code there.
Report hosted and Studio outcomes separately.

## Mandatory rules

Keep one primary type per file, document public contracts, validate inputs and
preserve Sendable value semantics. Alex approves dependencies and test additions.
Use deterministic fixtures. Never weaken, remove or skip tests for green. Coverage
never gates merges. Submit a PR and leave merging to Alex unless directed otherwise.
Set author and committer to Ismael Alex Otero <alex@signalnotnoise.dev> and include
`Co-authored-by: Ismael Alex Otero <alex@signalnotnoise.dev>`.

## Zero-drift rule

A commit that adds, moves, renames or changes files or public APIs updates, in that same commit, docs/FILE-STRUCTURE.md when the tree changes, docs/knowledge-graph.json and docs/knowledge-graph.md with every added file in a node's modules, the affected docs/wiki/*.md pages, and docs/PLAN.md when a decision changes or a milestone moves.

Process is Implement, then Test, then Document. No done claim without test evidence
(a CI run or local output) and updated docs. Stage files before checking the graph.
