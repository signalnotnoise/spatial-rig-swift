# 04 · Build, CI and testing

Use an Xcode toolchain matching [Package.swift](../../Package.swift). Run the
[commands in AGENTS.md](../../AGENTS.md#build-and-test) from the root.
Stage new paths before running `/usr/bin/python3 scripts/verify-kg.py`.
The checker compares the index to graph ownership and checks both edge directions.

## Default hosted lane

[CI](../../.github/workflows/ci.yml) runs on main pushes and pull requests.
The hosted `xcode-27` job checks out with read-only contents permission, prints
the toolchain, then runs [the same script](../../.github/scripts/check-platform.sh)
for macOS, iOS and visionOS in order. macOS verifies graph ownership before
the SwiftPM build and rejects skipped XCTest cases. Each destination has a
separate build directory. A new push supersedes the hosted job for that ref.

## Optional Studio lane

Before setting the repository variable `ENABLE_STUDIO_CI=true`, register
a runner with labels `self-hosted`, `macOS`, `mac-studio` and protect the
`mac-studio` GitHub environment with approval and branch policies. Leave the
variable unset when these prerequisites are unavailable. Hosted CI still runs.

Studio accepts main pushes and same-repository PRs excluding Dependabot.
Each platform has independent per-ref cancellation. The checkout, caches and
builds live under `.spatial-rig-ci/<run>-<attempt>-<platform>/` with best-effort
cleanup on exit. A skipped Studio job gives no Studio test evidence.

## Verifying the public package

Run `swift package dump-package` from the root to check the manifest. In a separate
SwiftPM executable, use the [README dependency and example](../../README.md#use-from-another-swift-package)
with the arm and swing fixtures. Expect shoulder, upperArm, forearm, hand and sword
in fixture order. This consumer check needs network access to resolve the tag.
It is separate from the deterministic test suite.

Build the local API reference with `xcodebuild docbuild -scheme SpatialRig -destination 'platform=macOS'`.

The README pins `0.1.1`, the first tag with the [MIT license file](../../LICENSE). For subsequent
releases, verify the tagged tree includes the notice with `git show <tag>:LICENSE`.

## Coverage

macOS prints the toolchain, builds and runs six XCTest cases. They cover the
arm swing and release, turret recoil, invalid graphs and atomic edits, scaled
pivots and axis order, playback validation and handoffs across seeks.
The other two platforms compile SpatialRig for generic iOS and visionOS destinations.
They do not execute tests on those platforms. Rendering, host asset alignment
and frame scheduling require a separate host app on a simulator or device.
There is no live model or service check.

See [D4](../PLAN.md#decision-log) and [verification](../CODING-STANDARDS.md#failure-handling-and-verification).
