import simd

/// Serializable timeline. AnimationPlayer validates timing, poses and handoffs against a scene.
public struct AnimationClip: Codable, Sendable {
  /// Changes a prop’s parent immediately after the key pose takes effect.
  public struct Attachment: Codable, Sendable {
    /// Pick up a prop at contact or release it in place.
    public enum Action: String, Codable, Sendable { case attach, detach }
    public let action: Action
    public let node: String
    public let socket: String?
    public let offset: Transform?

    /// For the given action and node ID, supply a socket and optional local offset on pickup. Omit both on release.
    public init(action: Action, node: String, socket: String? = nil, offset: Transform? = nil) {
      self.action = action
      self.node = node
      self.socket = socket
      self.offset = offset
    }

    func apply(to scene: inout Scene) throws {
      switch action {
      case .attach:
        guard let socket, let before = scene.world[node] else {
          throw RigError.invalidAttachment(node)
        }
        try scene.attach(node, to: socket, offset: offset ?? Transform())
        // Reject a distant pickup or a discontinuous rotation/scale at contact.
        guard let after = scene.world[node],
          simd_distance(before.translation, after.translation) <= 0.0001,
          // Valid rotations can be near unit length. Compare orientation modulo sign.
          abs(simd_dot(simd_normalize(before.rotation), simd_normalize(after.rotation))) >= 0.999999,
          abs(before.scale / after.scale - 1) <= 0.0001
        else { throw RigError.invalidAttachment(node) }
      case .detach:
        guard socket == nil, offset == nil else { throw RigError.invalidAttachment(node) }
        try scene.detach(node)
      }
    }
  }

  /// A complete pose sample with at most one handoff.
  public struct Key: Codable, Sendable {
    public let time: Double
    public let pose: Pose
    public let attachment: Attachment?
    /// Records a pose at a time in seconds and an optional post-pose attachment event.
    public init(time: Double, pose: Pose, attachment: Attachment? = nil) {
      self.attachment = attachment
      self.time = time
      self.pose = pose
    }
  }
  public let keys: [Key]
  public let loop: Bool
  /// Stores increasing keys starting at zero. Enable loop to wrap at the final time.
  public init(keys: [Key], loop: Bool = false) {
    self.keys = keys
    self.loop = loop
  }
}
