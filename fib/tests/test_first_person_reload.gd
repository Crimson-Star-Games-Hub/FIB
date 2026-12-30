@tool
extends McpTestSuite
## Recàrrega en primera persona: carregadors separats, munició solta i tambor.

const Arms := preload("res://scripts/first_person_arms.gd")
const Reload := preload("res://scripts/first_person_reload.gd")
const POSE := Transform3D(Basis.IDENTITY, Vector3(0.2, -0.24, -0.42))
const MAGAZINE_IDS: Array[StringName] = [
	&"pistola_plom", &"glock_17", &"colt_1911", &"uzi", &"mp5", &"ak47", &"m4a1",
	&"cetme_c", &"dragunov_svd", &"taser_x26",
]
const TOLERANCE := 0.001

var _model: Node3D


func suite_name() -> String:
	return "first_person_reload"


func _make(id: StringName) -> FirstPersonArms:
	var arms := Arms.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(arms)
	_model = HeroWeaponLibrary.make(id)
	arms.add_child(_model)
	arms.refresh_look()
	arms.set_weapon(id, _model)
	return arms


func _hand(arms: FirstPersonArms) -> Vector3:
	return arms._skeleton.get_bone_global_pose(arms._bones["hand_l"]).origin


func test_every_firearm_has_something_to_load() -> void:
	for id in HeroWeaponLibrary.model_ids():
		# L'Arc Voltage canvia la bateria sense cap postura pròpia (pendent al TO DO).
		if ItemDB.by_id(id).magazine_size <= 0 or id == &"arc_voltage":
			continue
		var grip: Dictionary = Arms.grips()[id]
		var model := HeroWeaponLibrary.make(id)
		var magazine := model.find_child("Magazine", true, false)
		assert_eq(magazine != null, MAGAZINE_IDS.has(id), "Carregador separat de '%s'" % id)
		assert_eq(grip.has("mag"), MAGAZINE_IDS.has(id), "Postura al carregador de '%s'" % id)
		assert_eq(grip.has("load"), not MAGAZINE_IDS.has(id), "Munició solta de '%s'" % id)
		model.free()


func test_magazine_shares_the_baked_material() -> void:
	for id in MAGAZINE_IDS:
		var model := HeroWeaponLibrary.make(id)
		var used := {}
		for mesh in model.find_children("*", "MeshInstance3D", true, false):
			used[(mesh as MeshInstance3D).get_surface_override_material(0)] = true
		assert_eq(used.size(), 1, "'%s' ha de tenir un sol material" % id)
		assert_false(used.has(null), "'%s' ha de fer servir les textures cuites" % id)
		model.free()


func test_magazine_travels_with_the_hand_and_returns() -> void:
	for id in MAGAZINE_IDS:
		var arms := _make(id)
		var magazine := _model.find_child("Magazine", true, false) as Node3D
		var rest := magazine.transform
		arms.play_reload(1.0)
		arms.follow(POSE, 0.10)
		assert_true(magazine.transform.is_equal_approx(rest), "Fins que la mà no hi és, no es mou (%s)" % id)
		arms.follow(POSE, Reload.GRAB + 0.02 - 0.10)
		var from := magazine.transform.origin
		var hand := POSE.affine_inverse() * _hand(arms)
		arms.follow(POSE, Reload.PULLED - Reload.GRAB - 0.02)
		assert_gt(magazine.transform.origin.distance_to(from), 0.03, "El carregador de '%s' ha de sortir" % id)
		assert_gt((POSE.affine_inverse() * _hand(arms)).distance_to(hand), 0.03, "La mà el porta (%s)" % id)
		arms.follow(POSE, Reload.INSERTED - Reload.PULLED + 0.01)
		assert_true(magazine.transform.is_equal_approx(rest), "El carregador de '%s' ha de quedar posat" % id)
		arms.free()


## Agafar i deixar anar la peça no pot fer cap salt: es compara fotograma a fotograma.
func test_magazine_never_jumps() -> void:
	for id in MAGAZINE_IDS:
		var arms := _make(id)
		var magazine := _model.find_child("Magazine", true, false) as Node3D
		var last := magazine.transform.origin
		var worst := 0.0
		arms.play_reload(1.0)
		for i in range(400):
			arms.follow(POSE, 0.0025)
			worst = maxf(worst, magazine.transform.origin.distance_to(last))
			last = magazine.transform.origin
		assert_true(worst < 0.03, "El carregador de '%s' salta %.3f m" % [id, worst])
		arms.free()


func test_cancel_puts_everything_back() -> void:
	var arms := _make(&"ak47")
	var magazine := _model.find_child("Magazine", true, false) as Node3D
	var rest := magazine.transform
	arms.play_reload(1.0)
	arms.follow(POSE, 0.4)
	assert_false(magazine.transform.is_equal_approx(rest), "A mitja recàrrega el carregador és fora")
	arms.cancel_reload()
	assert_true(magazine.transform.is_equal_approx(rest), "Cancel·lar ha de tornar el carregador")
	arms.free()


func test_loose_ammo_is_carried_once_per_trip() -> void:
	for id in HeroWeaponLibrary.model_ids():
		if not (Arms.grips()[id] as Dictionary).has("load"):
			continue
		var arms := _make(id)
		var ammo := arms._reload._ammo
		assert_true(ammo != null, "Falta la munició de '%s'" % id)
		if ammo == null:
			arms.free()
			continue
		assert_false(ammo.visible, "La munició de '%s' no es veu en repòs" % id)
		var shown := 0
		var before := false
		arms.play_reload(1.0)
		for i in range(210):
			arms.follow(POSE, 0.005)
			if ammo.visible and not before:
				shown += 1
			before = ammo.visible
		assert_eq(shown, int(Reload.TRIPS.get(id, 1)), "Viatges de '%s'" % id)
		assert_false(ammo.visible, "La munició de '%s' desapareix en acabar" % id)
		arms.free()


func test_revolver_opens_and_closes_the_cylinder() -> void:
	var arms := _make(&"colt_python")
	var cylinder := _model.find_child("Cylinder", true, false) as Node3D
	assert_true(cylinder != null, "El tambor ha de ser una peça a part")
	var rest := cylinder.transform
	arms.play_reload(1.0)
	arms.follow(POSE, 0.5)
	assert_gt(cylinder.transform.basis.get_rotation_quaternion().angle_to(
		rest.basis.get_rotation_quaternion()), 1.0, "El tambor s'ha d'obrir")
	arms.follow(POSE, 0.6)
	assert_true(cylinder.transform.is_equal_approx(rest), "El tambor s'ha de tancar")
	arms.free()
