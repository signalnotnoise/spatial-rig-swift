/// Missing entries use the rest pose. Values follow the declared order of axes.
public struct Pose: Codable, Sendable, Equatable {
  public var joints: [String: [Float]]
  /// Maps joint IDs to coordinates in axis order. An empty map restores rest coordinates.
  public init(joints: [String: [Float]] = [:]) { self.joints = joints }
}
