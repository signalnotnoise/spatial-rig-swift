# 03 · Playback and handoffs

[AnimationPlayer](../../Sources/SpatialRig/AnimationPlayer.swift) validates
strictly increasing finite key times from zero to a positive duration. Each
pose must name the same joints. A probe scene checks coordinates and processes
each event after its key pose. Attach requires contact with the target offset.
Pickup compares the absolute dot product of normalized rotations against
0.999999. This preserves sign equivalence and prevents near-unit lengths from
changing the angular tolerance. Stored rotations remain unchanged.
Detach accepts neither socket nor offset.

Play enables advances. Pause ignores valid advances. Seek applies immediately,
even while paused. Supply finite nonnegative seconds. The player wraps looping
clips or clamps and stops at the end. Binary search selects neighboring keys.
Interpolation is linear per coordinate. [Swing.json](../../Tests/SpatialRigTests/Fixtures/Swing.json)
samples three seconds at 24 Hz.

An event clip saves the starting scene and a snapshot after each handoff.
Seeking uses the last snapshot at or before the sampled time. That preserves
release placement across skipped keys and rewind. Rebuild the player after
manual topology edits. Clips without events use the supplied scene directly.

See [compatibility](../CODING-STANDARDS.md#compatibility) and [scope](../PLAN.md).
