import simd

/// A coordinate is radians for rotation or local length units for translation.
public struct JointAxis: Codable, Sendable {
  /// Selects angular or linear displacement along the unit axis.
  public enum Motion: String, Codable, Sendable { case rotation, translation }
  public let motion: Motion
  public let axis: SIMD3<Float>
  public let min: Float
  public let max: Float

  /// Defines a motion along `axis` with inclusive limits `min` and `max` spanning zero.
  public init(_ motion: Motion, axis: SIMD3<Float>, min: Float, max: Float) {
    self.motion = motion
    self.axis = axis
    self.min = min
    self.max = max
  }

  var valid: Bool {
    abs(simd_length_squared(axis) - 1) < 0.0001 && min.isFinite && max.isFinite && min <= 0
      && max >= 0 && min < max
  }
}
