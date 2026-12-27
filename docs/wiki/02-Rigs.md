# 02 · Rigs, poses and sockets

Start with [Turret.json](../../Tests/SpatialRigTests/Fixtures/Turret.json).
The barrel precedes its parent in the file. Scene indexes unique nonempty IDs,
then traverses from every root. A missing parent fails immediately. Unvisited
nodes after traversal indicate a cycle. Only topology changes rebuild this order.

A joint has one to three unit axes with finite limits that include zero. Apply
coordinates in declared order around the rest-local pivot. Rotations use radians,
translations use local lengths. Uniform scale avoids shear.
Validation allows a squared-length error below 0.0001 for quaternions and axes.
Evaluation normalizes both so rounding in stored data cannot introduce extra
scale or change joint travel. The original definition retains its input values. A pose replaces all
coordinates. Use `setJoint` to preserve the others. Scene publishes pose and world
only after every resolved transform passes validation.

In [Arm.json](../../Tests/SpatialRigTests/Fixtures/Arm.json), `palm` is the node ID
and `grip` is the socket name. Attach by name and query the parent by ID. Sockets
have neither asset nor joint. A free prop root cannot be a joint or socket.
Attach replaces its rest with a socket offset. Detach makes its current world
transform the new root rest. Reset reconstructs the original definition.

See [compatibility](../CODING-STANDARDS.md#compatibility) and [scope](../PLAN.md).
