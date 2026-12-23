# 01 · Architecture and data flow

`SpatialRig ← SpatialRigTests` keeps XCTest, Foundation file reads and fixtures
outside the reusable library. There is one product and no app or CLI.
See [D3](../PLAN.md#decision-log) and the [standards](../CODING-STANDARDS.md).

1. A host decodes RigDefinition and AnimationClip or constructs values directly.
   Decoding checks shape. Scene and AnimationPlayer check domain constraints.
2. [Scene](02-Rigs.md) builds a parent-first order and computes world transforms.
   The host may attach a prop before constructing the player.
3. The host supplies elapsed seconds or a seek time to [AnimationPlayer](03-Playback.md).
   The player applies a pose to the caller's scene.
4. Match each definition node's asset ID to host geometry. Read its matrix from
   `scene.world[node.id]`. The library does no asset I/O.

The [README example](../../README.md) follows the same path as the arm test.
