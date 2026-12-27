import simd

/// A joint rotates or translates around a rest-local pivot in declared axis order.
public struct JointComponent: Codable, Sendable {
  /// Pivot in the node's rest-local frame. Axes compose in intrinsic order.
  public let pivot: SIMD3<Float>
  public let axes: [JointAxis]

  /// Stores a rest-local pivot and one to three ordered axes for Scene to validate.
  public init(pivot: SIMD3<Float> = .zero, axes: [JointAxis]) {
    self.pivot = pivot
    self.axes = axes
  }

  func transform(_ coordinates: [Float], id: String) throws -> Transform {
    guard coordinates.count == axes.count else { throw RigError.invalidPose(id) }
    var delta = Transform(translation: pivot)
    for (axis, value) in zip(axes, coordinates) {
      guard (axis.min...axis.max).contains(value) else { throw RigError.invalidPose(id) }
      let direction = simd_normalize(axis.axis)
      switch axis.motion {
      case .rotation:
        delta = delta.composed(
          with: Transform(rotation: simd_quatf(angle: value, axis: direction).vector))
      case .translation:
        delta = delta.composed(with: Transform(translation: direction * value))
      }
    }
    return delta.composed(with: Transform(translation: -pivot))
  }
}
