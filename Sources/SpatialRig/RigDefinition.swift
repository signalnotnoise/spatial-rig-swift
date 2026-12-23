/// Serializable rest hierarchy. Construct a Scene to validate references and numeric constraints.
public struct RigDefinition: Codable, Sendable {
  /// One rigid part or an empty socket in the rest hierarchy.
  public struct Node: Codable, Sendable {
    public let id: String
    public let parent: String?
    public let rest: Transform?
    public let asset: String?
    public let joint: JointComponent?
    /// A named, geometry-free attachment point.
    public let socket: String?

    /// Defines a unique id and optional parent ID, local rest transform, opaque asset ID, joint or named socket. Sockets cannot carry assets or joints.
    public init(
      id: String, parent: String? = nil, rest: Transform? = nil, asset: String? = nil,
      joint: JointComponent? = nil, socket: String? = nil
    ) {
      self.id = id
      self.parent = parent
      self.rest = rest
      self.asset = asset
      self.joint = joint
      self.socket = socket
    }
  }

  public let nodes: [Node]
  /// Stores the nodes in any order, deferring validation to Scene.
  public init(nodes: [Node]) { self.nodes = nodes }
}
