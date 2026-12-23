/// Validates every key once. The caller supplies elapsed seconds from its own clock.
public struct AnimationPlayer: Sendable {
  public let clip: AnimationClip
  public let duration: Double
  // Only clips with handoffs own topology. Sampling must also work out of order for trails.
  private let stages: [(time: Double, scene: Scene)]
  public private(set) var time: Double = 0
  public private(set) var playing = false

  /// Checks `clip` on a copy of `scene` and caches topology changes for random access.
  /// - Throws: RigError for invalid timing, joint sets, poses or discontinuous handoffs.
  public init(_ clip: AnimationClip, scene: Scene) throws {
    guard let first = clip.keys.first, first.time == 0, let last = clip.keys.last, last.time > 0
    else {
      throw RigError.invalidClip
    }
    var probe = scene
    var stages: [(time: Double, scene: Scene)] = []
    var previous = -Double.infinity
    for key in clip.keys {
      guard key.time.isFinite, key.time > previous, key.pose.joints.keys == first.pose.joints.keys
      else {
        throw RigError.invalidClip
      }
      try probe.apply(key.pose)
      if let event = key.attachment {
        if stages.isEmpty { stages.append((0, scene)) }
        try event.apply(to: &probe)
        stages.append((key.time, probe))
      }
      previous = key.time
    }
    self.stages = stages
    self.clip = clip
    duration = last.time
  }

  /// Enables future advances without sampling a pose.
  public mutating func play() { playing = true }
  /// Stops advances while leaving explicit seeks enabled.
  public mutating func pause() { playing = false }

  /// Advances by finite nonnegative `seconds` while playing, updating `scene` as in seek.
  /// - Throws: RigError on invalid elapsed time or an invalid sample.
  public mutating func advance(by seconds: Double, scene: inout Scene) throws {
    guard seconds.isFinite, seconds >= 0 else { throw RigError.invalidClip }
    guard playing else { return }
    try seek(to: time + seconds, scene: &scene)
  }

  /// Samples absolute `seconds` into `scene` even while paused. Event clips restore cached topology.
  /// Loops wrap, otherwise the last key stops playback. Use the original rig throughout.
  /// - Throws: RigError for negative or nonfinite time or an invalid pose. Failure leaves time and scene intact.
  public mutating func seek(to seconds: Double, scene: inout Scene) throws {
    guard seconds.isFinite, seconds >= 0 else { throw RigError.invalidClip }
    let t = clip.loop ? seconds.truncatingRemainder(dividingBy: duration) : min(duration, seconds)
    var low = 0
    var high = clip.keys.count - 1
    while high - low > 1 {
      let mid = (low + high) / 2
      if clip.keys[mid].time <= t { low = mid } else { high = mid }
    }
    let a = clip.keys[low]
    let b = clip.keys[high]
    let f = Float((t - a.time) / (b.time - a.time))
    var pose = Pose()
    for (id, start) in a.pose.joints {
      guard let end = b.pose.joints[id] else { throw RigError.invalidClip }
      pose.joints[id] = zip(start, end).map { x, y in
        Float(Double(x) * (1 - Double(f)) + Double(y) * Double(f))
      }
    }
    if let stage = stages.last(where: { $0.time <= t }) {
      var resolved = stage.scene
      try resolved.apply(pose)
      scene = resolved
    } else {
      try scene.apply(pose)
    }
    time = t
    if t == duration { playing = false }
  }
}
