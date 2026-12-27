import simd

/// Local to parent. Uniform scale keeps composition and inversion free of shear.
public struct Transform: Codable, Sendable, Equatable {
  public var translation: SIMD3<Float>
  /// Unit quaternion in x, y, z, w order.
  public var rotation: SIMD4<Float>
  public var scale: Float

  /// Builds a local transform from a parent-space translation, unit XYZW rotation and positive uniform scale. Scene validates these on admission.
  public init(
    translation: SIMD3<Float> = .zero, rotation: SIMD4<Float> = [0, 0, 0, 1], scale: Float = 1
  ) {
    self.translation = translation
    self.rotation = rotation
    self.scale = scale
  }

  // Validation allows rounding error. A non-unit quaternion can distort lengths.
  var quaternion: simd_quatf { simd_quatf(vector: rotation).normalized }

  var valid: Bool {
    simd_length_squared(translation).isFinite && abs(simd_length_squared(rotation) - 1) < 0.0001
      && scale > 0 && scale.isFinite && (1 / scale).isFinite
  }

  /// Returns the parent-space position of local point `point`, scaling before rotation.
  public func applying(to point: SIMD3<Float>) -> SIMD3<Float> {
    translation + quaternion.act(point * scale)
  }

  /// Returns the transform from `child` space to this transform’s parent, applying the child first.
  public func composed(with child: Self) -> Self {
    Self(
      translation: applying(to: child.translation),
      rotation: (quaternion * child.quaternion).normalized.vector, scale: scale * child.scale)
  }

  /// Column-vector model matrix with translation in the final column.
  public var matrix: simd_float4x4 {
    var result = simd_float4x4(quaternion)
    for i in 0..<3 { result[i] *= scale }
    result[3] = SIMD4(translation, 1)
    return result
  }
}
