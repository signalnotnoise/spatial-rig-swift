# SpatialRig

A Swift 6 library for articulated rigid objects on Apple platforms. The only library import is Apple’s `simd` module. No renderer, model runtime, UI, network service or third-party package is required.

## Build and test

[SpatialRig 0.1.0](https://github.com/signalnotnoise/spatial-rig-swift/tree/0.1.0) evaluates poses, attaches and releases props, and plays keyed clips. It supports macOS, iOS and visionOS. [Package.swift](Package.swift) declares the deployment minimums and toolchain.

```sh
swift build
swift test
```

The six XCTest cases run on macOS. See [build and CI](docs/wiki/04-Build-and-CI.md) for generic iOS and visionOS builds and [the plan](docs/PLAN.md) for release criteria.

## Use from another Swift package

In your SwiftPM manifest, add this entry to the package’s `dependencies` array.

```swift
.package(url: "https://github.com/signalnotnoise/spatial-rig-swift.git", exact: "0.1.0")
```

Add `.product(name: "SpatialRig", package: "spatial-rig-swift")` to the consuming target’s dependencies. For local development, replace the URL dependency with `.package(path: "../spatial-rig-swift")` and adjust the checkout path.

The executable example takes the paths to [Arm.json](Tests/SpatialRigTests/Fixtures/Arm.json) and [Swing.json](Tests/SpatialRigTests/Fixtures/Swing.json), in that order. It prints the five asset IDs and their world matrices at 0.75 seconds.

```swift
import Foundation
import SpatialRig

let decoder = JSONDecoder()
let files = CommandLine.arguments.dropFirst().map { URL(fileURLWithPath: $0) }
guard files.count == 2 else { throw CocoaError(.fileReadInvalidFileName) }
let rig = try decoder.decode(RigDefinition.self, from: Data(contentsOf: files[0]))
let clip = try decoder.decode(AnimationClip.self, from: Data(contentsOf: files[1]))
var scene = try Scene(rig)
try scene.attach("blade", to: "grip")
var player = try AnimationPlayer(clip, scene: scene)
player.play()
try player.advance(by: 0.75, scene: &scene)
for node in rig.nodes {
    if let asset = node.asset, let transform = scene.world[node.id] {
        print(asset, transform.matrix)
    }
}
try scene.detach("blade")
```

## Contracts

- A scene owns one hierarchy with any number of roots. IDs and socket names must each be unique within their namespace. Nodes can appear in any order. A missing parent or cycle fails construction.
- A node can reference any asset by string. Supply the geometry separately, aligned to the asset’s local origin. Render each instance with its resolved model matrix. The package never reads or modifies geometry.
- Rest transforms use translation, a unit quaternion in XYZW order and a positive uniform scale. Missing rest means identity. Matrices multiply column vectors. World is parent world times rest times joint delta.
- Pivots and unit axes live in the node’s rest-local frame. One to three axes compose in listed intrinsic order. Rotation uses radians, translation uses local length units. Limits include zero. Omit the joint for fixed parts.
- A pose replaces the previous joint state. Omitted joints return to rest. Invalid edits leave the scene unchanged. Use `setJoint(_:values:)` for a single update.
- Attach a free, non-jointed root to a named socket. The optional offset is the prop transform in socket space. Detach preserves world placement. Reset restores the original hierarchy and rest pose. To animate a jointed prop, give it a plain root.
- Clips start at zero seconds and use strictly increasing times with identical joint keys in every frame. Coordinates interpolate linearly within limits. Match first and last poses for seamless loops. The caller drives time and can pause or seek. Seeking applies a pose immediately. Play only starts the clock.
- Rig definitions, poses and clips are Codable. Decode then construct a Scene or AnimationPlayer for validation. Runtime attachment changes and clock state are transient.

## Examples and tests

[Arm](Tests/SpatialRigTests/Fixtures/Arm.json) and [Swing](Tests/SpatialRigTests/Fixtures/Swing.json) demonstrate three hinges and a detachable prop. [Turret](Tests/SpatialRigTests/Fixtures/Turret.json) combines yaw, elevation and linear recoil. The JSON files contain transforms and asset identifiers only.

Run `swift test` from this directory. The suite checks the swing across three seconds at 24 Hz, socket release, recoil, joint limits, invalid topology, ordered rotations, pivot scale and playback. The package handles rigid parts. Skinning, contact detection, inverse kinematics and rendering remain outside its scope.

## Grasp and release

An optional `attachment` on a key changes the parent after that key's pose is applied. An attach event such as `{"action":"attach","node":"tool","socket":"grip","offset":{"translation":[0,0.982,0],"rotation":[0,0,0,1],"scale":1}}` requires the free prop to match the socket plus offset. Omit offset for identity. Release with `{"action":"detach","node":"tool"}`. The prop keeps its world transform at the release key.

The player validates handoffs when constructed, stores a scene snapshot at each change and samples the most recent stage even after a seek. Event clips own topology during playback. Rebuild the player after manual hierarchy changes. A loop returns to the original scene at time zero, so author matching endpoints for seamless motion. These are explicit constraints, without automatic contact sensing or gravity.

## License

SpatialRig is available under the [MIT License](LICENSE).
