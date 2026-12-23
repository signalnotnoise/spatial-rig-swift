/// Validation failures for rigs, scene edits and playback. Associated strings identify the offending node or joint.
public enum RigError: Error, Equatable, Sendable {
  case invalidNode(String)
  case cycle
  case invalidPose(String)
  case invalidAttachment(String)
  case invalidClip
}
