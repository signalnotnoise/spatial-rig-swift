import Foundation
import SpatialRig
import XCTest
import simd

final class SceneTests: XCTestCase {
  private func load<T: Decodable>(_ name: String) throws -> T {
    let file = try XCTUnwrap(
      Bundle.module.url(forResource: name, withExtension: "json", subdirectory: "Fixtures"))
    return try JSONDecoder().decode(T.self, from: Data(contentsOf: file))
  }

  func testArmMatchesReferenceSwingAndReleasesProp() throws {
    var scene = try Scene(load("Arm"))
    let original = scene.world
    try scene.attach("blade", to: "grip")
    var player = try AnimationPlayer(load("Swing"), scene: scene)
    for i in 0...72 {
      let time = Double(i) / 24
      try player.seek(to: time, scene: &scene)
      let phase = Double.pi * 2 * time / 3
      let upper = 26 * sin(phase)
      let lower = upper + 30 + 17 * (1 - cos(phase))
      let hand = lower - 15 - 32 * sin(phase)
      var expected = SIMD3<Float>(0, 0, -0.2772)
      for (length, degrees) in [(1.0004, upper), (0.8374, lower), (0.27, hand)] {
        let angle = degrees * .pi / 180
        expected += SIMD3(0, Float(length * sin(angle)), Float(-length * cos(angle)))
      }
      let sword = try XCTUnwrap(scene.world["blade"])
      XCTAssertLessThan(simd_distance(sword.translation, expected), 0.00001)
      XCTAssertEqual(sword.matrix[1].z, Float(sin(hand * .pi / 180)), accuracy: 0.00001)
    }
    XCTAssertEqual(player.time, 0)
    let held = scene.world["blade"]
    try scene.detach("blade")
    try scene.apply(Pose())
    XCTAssertNil(scene.parent(of: "blade"))
    XCTAssertEqual(scene.world["blade"], held)
    try scene.reset()
    XCTAssertEqual(original, scene.world)
  }

  func testTurretRecoilFollowsYaw() throws {
    var scene = try Scene(load("Turret"))
    try scene.apply(Pose(joints: ["yaw": [.pi / 2], "barrel": [-0.4]]))
    let position = try XCTUnwrap(scene.world["barrel"]).translation
    XCTAssertLessThan(simd_distance(position, [0, -0.4, 1.25]), 0.00001)
    let before = scene.world
    XCTAssertThrowsError(try scene.setJoint("barrel", values: [1]))
    XCTAssertThrowsError(try scene.setJoint("yaw", values: [.nan]))
    XCTAssertThrowsError(try scene.setJoint("unknown", values: [0]))
    XCTAssertEqual(before, scene.world)
  }

  func testInvalidGraphsAndReparentingAreAtomic() throws {
    typealias Node = RigDefinition.Node
    for nodes in [
      [Node(id: "a"), Node(id: "a")], [Node(id: "a", parent: "missing")],
      [Node(id: "a", parent: "b"), Node(id: "b", parent: "a")],
      [Node(id: "a", socket: "s"), Node(id: "b", socket: "s")],
      [Node(id: "a", rest: Transform(scale: 0))],
    ] {
      XCTAssertThrowsError(try Scene(.init(nodes: nodes)))
    }
    var scene = try Scene(load("Arm"))
    let before = scene.world
    XCTAssertThrowsError(try scene.attach("shell", to: "grip"))
    XCTAssertThrowsError(try scene.attach("elbow", to: "grip"))
    XCTAssertEqual(before, scene.world)
    XCTAssertNil(scene.parent(of: "shell"))
  }

  func testPivotScaleAndOrderedAxes() throws {
    let joint = JointComponent(
      pivot: [1, 0, 0],
      axes: [
        JointAxis(.rotation, axis: [0, 0, 1], min: 0, max: 2),
        JointAxis(.rotation, axis: [1, 0, 0], min: 0, max: 2),
      ])
    var scene = try Scene(
      .init(nodes: [.init(id: "part", rest: Transform(scale: 2), joint: joint)]))
    try scene.setJoint("part", values: [.pi / 2, .pi / 2])
    let part = try XCTUnwrap(scene.world["part"])
    XCTAssertLessThan(simd_distance(part.applying(to: [1, 0, 0]), [2, 0, 0]), 0.00001)
    XCTAssertLessThan(simd_distance(part.applying(to: [1, 1, 0]), [2, 0, 2]), 0.00001)
  }

  func testPlaybackAndValidation() throws {
    var scene = try Scene(load("Turret"))
    let a = AnimationClip.Key(time: 0, pose: Pose(joints: ["barrel": [0]]))
    let b = AnimationClip.Key(time: 1, pose: Pose(joints: ["barrel": [-0.5]]))
    XCTAssertThrowsError(try AnimationPlayer(.init(keys: [a, b, b]), scene: scene))
    XCTAssertThrowsError(
      try AnimationPlayer(.init(keys: [a, .init(time: 1, pose: Pose())]), scene: scene))
    var player = try AnimationPlayer(.init(keys: [a, b]), scene: scene)
    player.play()
    try player.advance(by: 0.5, scene: &scene)
    XCTAssertEqual(scene.pose.joints["barrel"], [-0.25])
    player.pause()
    try player.advance(by: 1, scene: &scene)
    XCTAssertEqual(player.time, 0.5)
    player.play()
    try player.advance(by: 1, scene: &scene)
    XCTAssertFalse(player.playing)
    XCTAssertEqual(scene.pose.joints["barrel"], [-0.5])
  }

  func testGraspAndReleaseAcrossSkippedFramesAndRewind() throws {
    let slide = JointAxis(.translation, axis: [1, 0, 0], min: -2, max: 2)
    var scene = try Scene(
      .init(nodes: [
        .init(id: "hand", joint: JointComponent(axes: [slide])),
        .init(id: "socket", parent: "hand", socket: "grip"),
        .init(id: "prop", rest: Transform(translation: [0, 1, 0])),
      ]))
    func key(_ t: Double, _ x: Float, _ event: AnimationClip.Attachment? = nil) -> AnimationClip.Key
    {
      .init(time: t, pose: Pose(joints: ["hand": [x]]), attachment: event)
    }
    let grasp = AnimationClip.Attachment(
      action: .attach, node: "prop", socket: "grip",
      offset: Transform(translation: [0, 1, 0]))
    let release = AnimationClip.Attachment(action: .detach, node: "prop")
    let keys = [key(0, -1), key(1, 0, grasp), key(2, 1, release), key(3, -1)]
    var player = try AnimationPlayer(.init(keys: keys, loop: true), scene: scene)
    for (t, x, held) in [
      (2.8, 1, false), (1.5, 0.5, true), (1, 0, true), (2, 1, false), (3, 0, false),
      (10.5, 0.5, true),
    ] {
      try player.seek(to: t, scene: &scene)
      XCTAssertEqual(scene.parent(of: "prop"), held ? "socket" : nil)
      XCTAssertEqual(scene.world["prop"]?.translation, [Float(x), 1, 0])
    }
    try scene.reset()
    XCTAssertThrowsError(
      try AnimationPlayer(.init(keys: [key(0, -1, grasp), key(1, 0)]), scene: scene))
    XCTAssertThrowsError(
      try AnimationPlayer(.init(keys: [key(0, 0, release), key(1, 0)]), scene: scene))
    XCTAssertNil(scene.parent(of: "prop"))
  }
}
