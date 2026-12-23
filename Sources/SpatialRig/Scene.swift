import simd

/// A single forest of rigid parts. Only topology edits rebuild the evaluation order.
public struct Scene: Sendable {
  public let definition: RigDefinition
  public private(set) var pose = Pose()
  public private(set) var world: [String: Transform] = [:]
  private var nodes: [String: RigDefinition.Node] = [:]
  private var order: [String] = []
  private var sockets: [String: String] = [:]
  private var parents: [String: String] = [:]
  private var rests: [String: Transform] = [:]

  /// Builds the rest pose from `definition`, resolving parents independently of input order.
  /// - Throws: RigError for invalid nodes, cycles or unrepresentable world transforms.
  public init(_ definition: RigDefinition) throws {
    self.definition = definition
    for node in definition.nodes {
      let id = node.id
      guard !id.isEmpty, nodes[id] == nil, node.rest?.valid != false else {
        throw RigError.invalidNode(id)
      }
      if let joint = node.joint {
        guard simd_length_squared(joint.pivot).isFinite, (1...3).contains(joint.axes.count),
          joint.axes.allSatisfy(\.valid)
        else { throw RigError.invalidNode(id) }
      }
      if let name = node.socket {
        guard !name.isEmpty, sockets[name] == nil, node.asset == nil, node.joint == nil else {
          throw RigError.invalidNode(id)
        }
        sockets[name] = id
      }
      nodes[id] = node
      parents[id] = node.parent
      rests[id] = node.rest
    }
    try rebuild()
  }

  /// Returns the current parent ID for `id`, or nil for a root or unknown ID.
  public func parent(of id: String) -> String? { parents[id] }

  private mutating func rebuild() throws {
    var children: [String: [String]] = [:]
    order.removeAll(keepingCapacity: true)
    for node in definition.nodes {
      if let parent = parents[node.id] {
        guard nodes[parent] != nil else { throw RigError.invalidNode(node.id) }
        children[parent, default: []].append(node.id)
      } else {
        order.append(node.id)
      }
    }
    var index = 0
    while index < order.count {
      if let kids = children[order[index]] { order.append(contentsOf: kids) }
      index += 1
    }
    guard order.count == nodes.count else { throw RigError.cycle }
    try apply(pose)
  }

  /// Replace the pose atomically. Each node is evaluated once, parents first.
  /// Omitted joints in `next` return to rest.
  /// - Throws: RigError.invalidPose for invalid coordinates, unknown joints or invalid world transforms.
  public mutating func apply(_ next: Pose) throws {
    for id in next.joints.keys where nodes[id]?.joint == nil { throw RigError.invalidPose(id) }
    var result = [String: Transform](minimumCapacity: order.count)
    for id in order {
      var local = rests[id] ?? Transform()
      if let values = next.joints[id], let joint = nodes[id]?.joint {
        local = local.composed(with: try joint.transform(values, id: id))
      }
      let resolved = parents[id].flatMap { result[$0] }?.composed(with: local) ?? local
      guard resolved.valid else { throw RigError.invalidPose(id) }
      result[id] = resolved
    }
    world = result
    pose = next
  }

  /// Replaces only joint `id` with `values` in axis order.
  /// - Throws: RigError.invalidPose if the resulting pose fails validation.
  public mutating func setJoint(_ id: String, values: [Float]) throws {
    var next = pose
    next.joints[id] = values
    try apply(next)
  }

  /// Snap a free prop root to a socket. Offset aligns the prop's grip with the socket.
  /// Reparents `id` under the named `socket` using a socket-local `offset`.
  /// - Throws: RigError for illegal attachment, a cycle or invalid world transforms. Failure preserves the scene.
  public mutating func attach(_ id: String, to socket: String, offset: Transform = Transform())
    throws
  {
    guard let target = sockets[socket], let node = nodes[id], node.joint == nil, node.socket == nil,
      parents[id] == nil, offset.valid
    else { throw RigError.invalidAttachment(id) }
    var candidate = self
    candidate.parents[id] = target
    candidate.rests[id] = offset
    try candidate.rebuild()
    self = candidate
  }

  /// Release a prop at its current world transform, preserving all descendants.
  /// Makes the attached node `id` a root.
  /// - Throws: RigError if the node cannot be released or rebuilt. Failure preserves the scene.
  public mutating func detach(_ id: String) throws {
    guard let parent = parents[id], nodes[parent]?.socket != nil, let transform = world[id],
      nodes[id]?.joint == nil, nodes[id]?.socket == nil
    else { throw RigError.invalidAttachment(id) }
    var candidate = self
    candidate.parents[id] = nil
    candidate.rests[id] = transform
    try candidate.rebuild()
    self = candidate
  }

  /// Rebuilds the original definition, discarding runtime attachments and pose edits.
  /// - Throws: RigError if reconstruction fails validation.
  public mutating func reset() throws { self = try Scene(definition) }
}
