@tool
extends McpTestSuite
## Peus al terra, mirada i boca que segueix la veu gravada.

const STEP := 1.0 / 60.0
const AnimatorScript := preload("res://scripts/character_animator.gd")
const MotionScript := preload("res://scripts/character_motion.gd")
const ActionPoses := preload("res://scripts/character_action_poses.gd")


func suite_name() -> String:
	return "character_presence"


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func _character(gender := "home") -> ModularCharacter:
	var who := ModularCharacter.new()
	_root().add_child(who)
	track(who)
	who.set_process(false)
	who.setup({"gender": gender})
	who.set_process(false)
	return who


func _bone(skel: Skeleton3D, bone: String) -> Vector3:
	return skel.get_bone_global_pose(skel.find_bone(bone)).origin


func _facing(skel: Skeleton3D) -> Vector2:
	var head := skel.find_bone("head")
	var turn := skel.get_bone_global_pose(head).basis * skel.get_bone_global_rest(head).basis.inverse()
	return CharacterGaze.angles(turn * Vector3.BACK)


## Personatge amb l'animador i el terra que toca sota cada peu, ja estabilitzat.
func _standing(gender: String, left: float, right: float, normal := Vector3.UP) -> ModularCharacter:
	var who := _character(gender)
	var animator = AnimatorScript.new()
	who.set_animator(animator)
	animator.motion.seed_offset = 0.0
	animator.motion.ground_left = left
	animator.motion.ground_right = right
	animator.motion.normal_left = normal
	animator.motion.normal_right = normal
	_play(who, 90)
	return who


func _play(who: ModularCharacter, frames: int) -> void:
	for i in frames:
		who._process(STEP)


func test_each_foot_rests_on_its_own_step() -> void:
	for gender in ["home", "dona"]:
		var flat := _standing(gender, 0.0, 0.0).skeleton()
		var step := _standing(gender, -0.16, 0.0).skeleton()
		assert_true(absf(_bone(step, "foot_l").y - _bone(flat, "foot_l").y + 0.16) < 0.015, "El peu del graó de sota hi arriba")
		assert_true(_bone(step, "foot_r").distance_to(_bone(flat, "foot_r")) < 0.02, "L'altre no es mou ni rellisca")
		assert_true(absf(_bone(step, "pelvis").y - _bone(flat, "pelvis").y + 0.16) < 0.01, "La pelvis baixa fins al peu més baix")


func test_sole_follows_the_slope() -> void:
	var normal := Vector3(0.0, 1.0, -0.3).normalized()
	var tilt := MotionScript.ground_tilt(normal, 1.0)
	assert_true((tilt * Vector3.UP).distance_to(normal) < 0.001)
	assert_eq(MotionScript.ground_tilt(normal, 0.0), Quaternion.IDENTITY, "Un peu a l'aire no s'inclina")
	var flat := _standing("home", 0.0, 0.0).skeleton()
	var slope := _standing("home", 0.0, 0.0, normal).skeleton()
	var foot := flat.find_bone("foot_l")
	var turned := slope.get_bone_global_pose(foot).basis.get_rotation_quaternion() \
		* flat.get_bone_global_pose(foot).basis.get_rotation_quaternion().inverse()
	assert_true(turned.angle_to(tilt) < 0.03, "La sola s'inclina com el terra")


func test_ground_out_of_reach_is_ignored() -> void:
	var npc := NPC.new()
	npc.position = Vector3(5000.0, 0.0, 300.0)
	_root().add_child(npc)
	track(npc)
	assert_eq(npc._presence._drop({}), 0.0, "Sense terra, la cama no s'estira")
	assert_eq(npc._presence._drop({"y": -1.4}), 0.0, "Ni cap al buit")
	assert_true(absf(npc._presence._drop({"y": -0.16}) + 0.16) < 0.001)


func test_head_and_eyes_add_up_to_the_target() -> void:
	for direction in [Vector3(0.4, 0.0, 1.0), Vector3(-0.8, 0.0, 1.0), Vector3(0.0, 0.3, 1.0)]:
		var who := _standing("home", 0.0, 0.0)
		var target: Vector3 = who.gaze().eye_position() + direction * 3.0
		who._animator.look_at_point(target)
		var gaze := CharacterGaze.new(who.skeleton(), who)
		_play(who, 150)
		var way: Vector3 = target - gaze.eye_position()
		var wanted := CharacterGaze.angles(way)
		var head := _facing(who.skeleton())
		assert_true(absf(wanted.x) < 0.1 or signf(head.x) == signf(wanted.x), "El cap gira cap al mateix costat")
		var left := CharacterGaze.angles(gaze._facing().inverse() * way)
		assert_true(absf(left.x) < CharacterGaze.EYE_YAW and absf(left.y) < CharacterGaze.EYE_PITCH, "Els ulls cobreixen el que falta: %s" % left)


func test_nobody_turns_the_head_backwards() -> void:
	var who := _standing("home", 0.0, 0.0)
	var before := _facing(who.skeleton())
	who._animator.look_at_point(who.gaze().eye_position() + Vector3(0.2, 0.0, -3.0))
	_play(who, 120)
	assert_true(_facing(who.skeleton()).distance_to(before) < 0.06)


## Al diàleg la càmera és davant: una mà a l'alçada de la boca tapa la cara.
func test_talking_hands_stay_below_the_chin() -> void:
	for i in ActionPoses.TALK.size():
		var who := _standing("dona", 0.0, 0.0)
		who._animator.set_talking(true)
		who._animator._speech._from = ActionPoses.TALK[i]
		who._animator._speech._to = ActionPoses.TALK[i]
		who._animator._speech._hold = 100.0
		_play(who, 60)
		var chin := _bone(who.skeleton(), "head").y
		for hand in ["middle_03_l", "middle_03_r"]:
			assert_true(_bone(who.skeleton(), hand).y < chin - 0.04, "Gest %d: %s a %.2f i la barbeta a %.2f" % [i, hand, _bone(who.skeleton(), hand).y, chin])


func test_worker_looks_up_to_talk() -> void:
	var who := _standing("home", 0.0, 0.0)
	who._animator.snap_pose(&"work")
	_play(who, 60)
	var working := _facing(who.skeleton()).y
	who._animator.set_talking(true)
	_play(who, 60)
	assert_gt(_facing(who.skeleton()).y, working + 0.1)


func test_mouth_opens_with_vowels_and_closes_with_esses() -> void:
	assert_eq(VoiceMouth.openness(0.0, 0.0, 0.05), 0.0, "Silenci: tancada")
	assert_gt(VoiceMouth.openness(0.05, 0.001, 0.05), 0.9, "Vocal forta: oberta")
	assert_true(VoiceMouth.openness(0.02, 0.06, 0.05) < 0.25, "Essa: gairebé tancada")
	assert_gt(VoiceMouth.openness(0.04, 0.0, 0.05), VoiceMouth.openness(0.01, 0.0, 0.05))


func test_voice_drives_the_mouth_instead_of_the_text() -> void:
	var who := _character()
	var face := CharacterFace.new(who)
	for i in range(30):
		face.update(STEP, true, false, 1.0)
	assert_true(absf(face.value_of(CharacterFace.TALK) - CharacterFace.VOICE_OPEN) < 0.02)
	for i in range(30):
		face.update(STEP, true, false, 0.0)
	assert_eq(face.value_of(CharacterFace.TALK), 0.0, "En una pausa de la veu es tanca encara que parli")


func test_npc_looks_at_whoever_speaks_nearby() -> void:
	var npcs: Array[NPC] = []
	for i in range(3):
		var npc := NPC.new()
		npc.display_name = "Prova %d" % i
		npc.position = Vector3(5000.0 + [0.0, 2.0, 40.0][i], 0.0, 0.0)
		_root().add_child(npc)
		track(npc)
		npcs.append(npc)
	assert_eq(npcs[0]._presence._nearest_speaker(), null, "Si ningú no parla, mira endavant")
	npcs[1].set_speaking(true)
	assert_eq(npcs[0]._presence._nearest_speaker(), npcs[1])
	assert_eq(npcs[2]._presence._nearest_speaker(), null, "De lluny no hi para atenció")
	npcs[1].set_speaking(false)
	assert_eq(npcs[0]._presence._nearest_speaker(), null)


func test_both_eyes_have_the_gaze_parameter() -> void:
	var code := FileAccess.get_file_as_string("res://shaders/character_eye.gdshader")
	assert_contains(code, "instance uniform vec2 %s" % CharacterGaze.PARAMETER)
