@tool
extends McpTestSuite
## Peus al terra, mirada i boca que segueix la veu gravada.

const STEP := 1.0 / 60.0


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


## Fa caminar la capa de peus prou fotogrames perquè s'estabilitzi.
func _settle(who: ModularCharacter, ground: Callable, on := true) -> CharacterFeet:
	var skel := who.skeleton()
	var feet := CharacterFeet.new()
	feet.bind(skel)
	var layer := PoseLayer.new()
	for i in range(90):
		layer.restore(skel)
		feet.apply(skel, layer, STEP, on, ground)
	return feet


func test_each_foot_rests_on_its_own_step() -> void:
	for gender in ["home", "dona"]:
		var who := _character(gender)
		var skel := who.skeleton()
		var before := [_bone(skel, "foot_l"), _bone(skel, "foot_r"), _bone(skel, "pelvis")]
		_settle(who, func(at: Vector3) -> Dictionary:
			return {"y": -0.16 if at.x > 0.0 else 0.0, "normal": Vector3.UP, "exact": true})
		assert_true(absf(_bone(skel, "foot_l").y - (before[0] as Vector3).y + 0.16) < 0.012, "El peu del graó de sota hi arriba")
		assert_true(absf(_bone(skel, "foot_r").y - (before[1] as Vector3).y) < 0.012, "L'altre no es mou de lloc")
		assert_true(_bone(skel, "foot_r").distance_to(before[1]) < 0.02, "Ni rellisca")
		assert_true(absf(_bone(skel, "pelvis").y - (before[2] as Vector3).y + 0.16) < 0.005, "La pelvis baixa fins al peu més baix")


func test_flat_ground_changes_nothing() -> void:
	var who := _character()
	var skel := who.skeleton()
	var before := _bone(skel, "foot_l")
	_settle(who, func(_at: Vector3) -> Dictionary: return {"y": 0.0, "normal": Vector3.UP, "exact": true})
	assert_true(_bone(skel, "foot_l").distance_to(before) < 0.001)


func test_big_drops_and_missing_ground_are_ignored() -> void:
	for ground in [{}, {"y": -1.4, "normal": Vector3.UP, "exact": true}]:
		var who := _character()
		var feet := _settle(who, func(_at: Vector3) -> Dictionary: return ground)
		assert_true(absf(feet.height_of(0)) < 0.001, "La cama no s'estira cap al buit")


func test_knee_bends_forward_and_keeps_the_leg_length() -> void:
	var hip := Vector3(0.1, 0.9, 0.0)
	var knee := Vector3(0.1, 0.48, 0.0)
	var ankle := Vector3(0.1, 0.08, 0.0)
	var bent := CharacterFeet.solve_knee(hip, knee, ankle, Vector3(0.1, 0.28, 0.0))
	assert_gt(bent.z, 0.1, "El genoll va endavant, encara que la cama fos recta")
	assert_true(absf(bent.distance_to(hip) - 0.42) < 0.001)
	assert_true(absf(bent.distance_to(Vector3(0.1, 0.28, 0.0)) - 0.40) < 0.001)


## Sense desfer els retocs, un os que el clip no mou giraria cada cop més.
func test_layer_leaves_the_pose_as_it_was() -> void:
	var who := _character()
	var skel := who.skeleton()
	var head := skel.find_bone("head")
	var before := skel.get_bone_pose_rotation(head)
	var layer := PoseLayer.new()
	for i in range(30):
		layer.restore(skel)
		layer.rotate(skel, head, Quaternion(Vector3.UP, 0.4))
		layer.rotate(skel, head, Quaternion(Vector3.RIGHT, 0.1))
		layer.move(skel, 1, Vector3.DOWN * 0.1)
	layer.restore(skel)
	assert_true(skel.get_bone_pose_rotation(head).is_equal_approx(before))
	assert_true(skel.get_bone_pose_position(1).is_equal_approx(skel.get_bone_rest(1).origin)
		or skel.get_bone_pose_position(1).y > skel.get_bone_rest(1).origin.y - 0.05)


func test_head_and_eyes_add_up_to_the_target() -> void:
	var who := _character()
	var skel := who.skeleton()
	var gaze := CharacterGaze.new()
	gaze.bind(skel, who)
	var layer := PoseLayer.new()
	var eyes := who.presence().eye_position()
	for direction in [Vector3(0.4, 0.0, 1.0), Vector3(-0.8, 0.0, 1.0), Vector3(0.0, 0.3, 1.0)]:
		for i in range(150):
			layer.restore(skel)
			gaze.apply(skel, layer, STEP, eyes + direction * 3.0)
		var wanted := CharacterGaze.angles(direction)
		var total := _facing(skel) + gaze.eyes()
		assert_true(total.distance_to(wanted) < 0.12, "Mira a %s i ha de ser %s" % [total, wanted])
		assert_true(signf(_facing(skel).x) == signf(wanted.x) or absf(wanted.x) < 0.1, "El cap gira cap al mateix costat")


func test_nobody_turns_the_head_backwards() -> void:
	var who := _character()
	var skel := who.skeleton()
	var gaze := CharacterGaze.new()
	gaze.bind(skel, who)
	var layer := PoseLayer.new()
	var before := _facing(skel)
	for i in range(120):
		layer.restore(skel)
		gaze.apply(skel, layer, STEP, who.presence().eye_position() + Vector3(0.2, 0.0, -3.0))
	assert_true(_facing(skel).distance_to(before) < 0.02)
	assert_true(absf(gaze.eyes().x) <= CharacterGaze.EYE_YAW)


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
	assert_eq(npcs[0]._attention._pick_target(), null, "Si ningú no parla, mira endavant")
	npcs[1].set_speaking(true)
	assert_eq(npcs[0]._attention._pick_target(), npcs[1])
	assert_eq(npcs[2]._attention._pick_target(), null, "De lluny no hi para atenció")
	npcs[1].set_speaking(false)
	assert_eq(npcs[0]._attention._pick_target(), null)


func test_both_eyes_have_the_gaze_parameter() -> void:
	var code := FileAccess.get_file_as_string("res://shaders/character_eye.gdshader")
	assert_contains(code, "instance uniform vec2 %s" % CharacterGaze.PARAMETER)
