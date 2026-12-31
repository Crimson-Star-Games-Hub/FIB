@tool
extends McpTestSuite
## Braços en primera persona: postures de totes les armes, roba, pell i recàrrega.

const Arms := preload("res://scripts/first_person_arms.gd")
const Viewmodel := preload("res://scripts/weapon_viewmodel.gd")
const TOLERANCE := 0.002
## Graus que es pot doblegar cada canell sense semblar trencat.
const MAX_LEFT_BEND := 50.0
const MAX_RIGHT_BEND := 70.0
## Durant tota la recàrrega, mentre la mà és dins del quadre.
const MAX_RELOAD_BEND := 50.0

var _equipped: Dictionary
var _tone: int


func suite_name() -> String:
	return "first_person_arms"


func setup() -> void:
	_equipped = GameState._equipped.duplicate()
	_tone = GameState.character_skin_tone


func teardown() -> void:
	GameState._equipped = _equipped
	GameState.character_skin_tone = _tone


func _make(id: StringName) -> FirstPersonArms:
	var arms := Arms.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(arms)
	arms.refresh_look()
	arms.set_weapon(id)
	return arms


func _hand(arms: FirstPersonArms, side: String) -> Vector3:
	return arms._skeleton.get_bone_global_pose(arms._bones["hand_" + side]).origin


func test_every_weapon_has_a_grip() -> void:
	for id in HeroWeaponLibrary.model_ids():
		var grip: Dictionary = Arms.grips().get(id, {})
		assert_true(grip.has("right"), "'%s' ha de tenir postura de la mà dreta" % id)
		if not grip.has("right"):
			continue
		assert_eq((grip["right"]["fingers"] as Dictionary).size(), Arms.FINGER_BONES.size(),
			"'%s' ha de plegar tots els dits" % id)
		assert_true((grip["right"]["pos"] as Vector3).length() < 0.25,
			"El canell de '%s' ha de ser a tocar de l'empunyadura" % id)
		var def := ItemDB.by_id(id)
		if def.magazine_size > 0:
			assert_true(grip.has("left") and (grip.has("mag") or grip.has("load")),
				"'%s' es recarrega: cal mà esquerra i punt de càrrega" % id)


func test_hands_follow_the_weapon() -> void:
	var arms := _make(&"ak47")
	var grip: Dictionary = Arms.grips()[&"ak47"]
	for pose in [Transform3D(Basis.IDENTITY, Vector3(0.2, -0.24, -0.42)),
			Transform3D(Basis.from_euler(Vector3(0.2, 0.3, -0.4)), Vector3(0.0, -0.13, -0.29))]:
		arms.follow(pose, 0.0)
		assert_true(_hand(arms, "r").distance_to(pose * (grip["right"]["pos"] as Vector3)) < TOLERANCE,
			"La mà dreta ha de seguir l'arma")
		assert_true(_hand(arms, "l").distance_to(pose * (grip["left"]["pos"] as Vector3)) < TOLERANCE,
			"La mà esquerra ha de seguir el guardamà")
	arms.free()


func _posture(id: StringName, aiming: bool) -> Transform3D:
	if not aiming:
		if HeroWeaponLibrary.is_melee(id):
			return Transform3D(Basis.from_euler(Viewmodel.MELEE_REST_ROT), Viewmodel.MELEE_REST_POS)
		return Transform3D(Basis.from_euler(Viewmodel.RANGED_REST_ROT), Viewmodel.RANGED_REST_POS)
	var stock: Vector3 = Viewmodel.AIM_POS_STOCK if Viewmodel.STOCKED_IDS.has(id) else Viewmodel.AIM_POS
	return Transform3D(Basis.from_euler(Viewmodel.AIM_ROT), Viewmodel.AIM_POS_OVERRIDES.get(id, stock))


func test_wrists_never_look_broken() -> void:
	for id in HeroWeaponLibrary.model_ids():
		var arms := _make(id)
		for aiming in [false, true]:
			if aiming and HeroWeaponLibrary.is_melee(id):
				continue
			arms.follow(_posture(id, aiming), 0.0)
			var what := "%s (%s)" % [id, "apuntant" if aiming else "en repòs"]
			assert_true(arms.wrist_bend("r") < MAX_RIGHT_BEND,
				"Canell dret massa doblegat: %s, %d graus" % [what, arms.wrist_bend("r")])
			if arms._active["l"]:
				assert_true(arms.wrist_bend("l") < MAX_LEFT_BEND,
					"Canell esquerre massa doblegat: %s, %d graus" % [what, arms.wrist_bend("l")])
		arms.free()


func test_wrists_hold_while_reloading() -> void:
	for id in HeroWeaponLibrary.model_ids():
		var grip: Dictionary = Arms.grips()[id]
		if not grip.has("mag") and not grip.has("load"):
			continue
		var arms := _make(id)
		var offset: Vector3 = Viewmodel.RELOAD_COMPACT_POS if Viewmodel.COMPACT_IDS.has(id) else Viewmodel.RELOAD_DOWN_POS
		var pose := Transform3D(Basis.from_euler(Viewmodel.RANGED_REST_ROT + Viewmodel.RELOAD_DOWN_ROT),
			Viewmodel.RANGED_REST_POS + offset)
		arms.play_reload(3.0, true)
		var worst := 0.0
		for _step in 58:
			arms.follow(pose, 0.05)
			var wrist := _hand(arms, "l")
			if -wrist.y < -wrist.z * tan(deg_to_rad(37.5)):   # només quan es veu
				worst = maxf(worst, arms.wrist_bend("l"))
		assert_true(worst < MAX_RELOAD_BEND, "Canell doblegat %d graus recarregant '%s'" % [worst, id])
		arms.free()


func test_forearm_twist_does_not_pinch_the_elbow() -> void:
	var arms := _make(&"remington_870")
	arms.follow(_posture(&"remington_870", false), 0.0)
	var turns := {}
	for bone in ["upperarm_l", "lowerarm_l"]:
		turns[bone] = (arms._skeleton.get_bone_global_pose(arms._bones[bone]).basis
			* arms._rest(bone).basis.inverse()).get_rotation_quaternion()
	var angle: float = turns["upperarm_l"].angle_to(turns["lowerarm_l"])
	assert_true(rad_to_deg(angle) < 60.0, "El gir de la mà no s'ha de concentrar al colze: %d graus" % rad_to_deg(angle))
	arms.free()


func test_reload_moves_the_left_hand_and_returns() -> void:
	var arms := _make(&"m4a1")
	var pose := Transform3D(Basis.IDENTITY, Vector3(0.2, -0.24, -0.42))
	arms.follow(pose, 0.0)
	var start := _hand(arms, "l")
	arms.play_reload(2.0)
	arms.follow(pose, 0.85)
	assert_true(_hand(arms, "l").distance_to(start) > 0.2, "La mà ha d'anar a buscar el carregador")
	arms.follow(pose, 1.3)
	arms.follow(pose, 0.0)
	assert_false(arms.is_reloading(), "La recàrrega s'ha d'acabar sola")
	assert_true(_hand(arms, "l").distance_to(start) < TOLERANCE, "La mà ha de tornar al guardamà")
	arms.play_reload(2.0)
	arms.cancel_reload()
	arms.follow(pose, 0.0)
	assert_true(_hand(arms, "l").distance_to(start) < TOLERANCE, "Cancel·lar ha de tornar la mà")
	arms.free()


func test_trigger_finger_moves_only_when_firing() -> void:
	var arms := _make(&"glock_17")
	var bone: int = arms._bones["index_03_r"]
	var relaxed := arms._skeleton.get_bone_pose_rotation(arms._bones["index_02_r"])
	arms.fire(0.4, false)
	arms.follow(Transform3D.IDENTITY, 0.01)
	assert_true(relaxed.angle_to(arms._skeleton.get_bone_pose_rotation(arms._bones["index_02_r"])) > 0.03,
		"L'índex ha de prémer el gallet")
	arms.follow(Transform3D.IDENTITY, 1.0)
	assert_true(relaxed.angle_to(arms._skeleton.get_bone_pose_rotation(arms._bones["index_02_r"])) < 0.01,
		"L'índex ha de tornar a la postura")
	assert_true(bone >= 0, "Falta l'os de la punta de l'índex")
	arms.free()


func test_sleeves_and_skin_match_the_player() -> void:
	GameState._equipped[GameState.SLOT_TOP] = &""
	var arms := _make(&"ak47")
	assert_true(arms._sleeve.mesh == null, "Sense peça de dalt els braços van nus")
	GameState._equipped[GameState.SLOT_TOP] = &"camisa_blava"
	GameState.character_skin_tone = 4
	arms.refresh_look()
	assert_true(arms._sleeve.mesh != null, "La camisa ha de portar mànigues")
	assert_eq(arms._body.material_override, CharacterMaterialLibrary.skin(
		4, arms._gender, GameState.character_age), "La pell ha de ser la del personatge")
	arms.free()


## Peces sense mànigues: els braços hi van nus.
const SLEEVELESS := ["top_tank", "top_vest"]


func test_every_top_can_be_cut_for_both_genders() -> void:
	for gender in [&"male", &"female"]:
		for key in ModularCharacter.GARMENT_PATHS:
			if String(key).begins_with("top_"):
				var data: Dictionary = Arms._sleeves_for(gender, key)
				assert_eq(data.is_empty(), SLEEVELESS.has(String(key)), "Mànigues de %s (%s)" % [key, gender])


func test_viewmodel_owns_the_arms() -> void:
	var text := FileAccess.get_file_as_string("res://scripts/weapon_viewmodel.gd")
	assert_contains(text, "_arms.follow(", "El viewmodel ha de moure els braços")
	assert_contains(text, "_arms.play_reload(", "La recàrrega ha de moure la mà")
	assert_contains(text, "_apply_layer_recursive(_arms)", "Els braços van a la capa del viewmodel")
