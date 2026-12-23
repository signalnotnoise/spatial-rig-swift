# 04 · Build, CI and testing

Use an Xcode toolchain matching [Package.swift](../../Package.swift). Run the
[commands in AGENTS.md](../../AGENTS.md#build-and-test) from the root.
Stage new paths before running `/usr/bin/python3 scripts/verify-kg.py`.
The checker compares the index to graph ownership and checks both edge directions.

[CI](../../.github/workflows/ci.yml) accepts main pushes and same-repo PRs.
Fork jobs skip before checkout. Each read-only Studio job needs all three labels
`self-hosted`, `macOS`, `mac-studio`. If queued, check repository runner
registration, labels and availability. Each ref cancels only its own superseded
platform job. Each checkout and build lives under
`.spatial-rig-ci/<run>-<attempt>-<platform>/` with best-effort cleanup on exit.

macOS prints the toolchain, builds and runs six XCTest cases. They cover the
arm swing and release, turret recoil, invalid graphs and atomic edits, scaled
pivots and axis order, playback validation and handoffs across seeks.
The other two jobs compile SpatialRig for generic iOS and visionOS destinations.
They do not execute tests on those platforms. Rendering, host asset alignment
and frame scheduling require a separate host app on a simulator or device.
There is no live model or service check.

See [D4](../PLAN.md#decision-log) and [verification](../CODING-STANDARDS.md#failure-handling-and-verification).
