@tool
extends McpTestSuite
## Mecanismes en primera persona: corredores, forrellats, palanca, bomba i canons.

const Mechanism := preload("res://scripts/weapon_mechanism.gd")
const Arms := preload("res://scripts/first_person_arms.gd")
const POSE := Transform3D(Basis.IDENTITY, Vector3(0.2, -0.24, -0.42))
const STEP := 0.01

var _model: Node3D


func suite_name() -> String:
	return "weapon_mechanism"


func _make(id: StringName) -> FirstPersonArms:
	var arms := Arms.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(arms)
	_model = HeroWeaponLibrary.make(id)
	arms.add_child(_model)
	arms.refresh_look()
	arms.set_weapon(id, _model)
	arms.follow(POSE, 0.0)
	return arms


func _part(part: String) -> Node3D:
	return _model.find_child(part, true, false) as Node3D


func _hand(arms: FirstPersonArms, side: String) -> Vector3:
	return arms._skeleton.get_bone_global_pose(arms._bones["hand_" + side]).origin


## Avança a passos petits i retorna quant s'ha arribat a obrir.
func _run(arms: FirstPersonArms, seconds: float) -> float:
	var widest := 0.0
	for i in range(int(seconds / STEP)):
		arms.follow(POSE, STEP)
		widest = maxf(widest, arms._mechanism.open_amount())
	return widest


func test_every_listed_part_exists_in_the_model() -> void:
	for id in Mechanism.PARTS:
		var model := HeroWeaponLibrary.make(id)
		for part in Mechanism.PARTS[id]:
			assert_true(model.find_child(part, true, false) != null, "'%s' no té la peça %s" % [id, part])
		model.free()


func test_every_magazine_firearm_has_a_mechanism() -> void:
	for id in HeroWeaponLibrary.model_ids():
		if ItemDB.by_id(id).magazine_size > 0 and not id in [&"taser_x26", &"arc_voltage"]:
			assert_true(Mechanism.PARTS.has(id), "'%s' no mou cap peça" % id)


func test_shot_cycles_and_everything_returns() -> void:
	for id in Mechanism.PARTS:
		if id == &"escopeta_rovell":
			continue
		var arms := _make(id)
		var rest := {}
		for part in Mechanism.PARTS[id]:
			rest[part] = _part(part).transform
		arms.fire(Combat.attack_cooldown(ItemDB.by_id(id)), false)
		assert_gt(_run(arms, 1.6), 0.6, "'%s' ha d'obrir en disparar" % id)
		for part in rest:
			assert_true(_part(part).transform.is_equal_approx(rest[part]),
				"%s de '%s' ha de tornar al lloc" % [part, id])
		arms.free()


## El cicle a mà ha d'acabar abans que es pugui tornar a disparar.
func test_manual_cycle_fits_the_fire_rate() -> void:
	for id in Mechanism.MANUAL:
		var arms := _make(id)
		var cooldown := Combat.attack_cooldown(ItemDB.by_id(id)) * 0.8
		arms.fire(cooldown, false)
		_run(arms, cooldown + STEP)
		assert_true(arms._mechanism.open_amount() < 0.01 and arms._mechanism.right_reach() < 0.05,
			"'%s' ha d'estar tancada quan toca el tret següent" % id)
		arms.free()


func test_slide_locks_open_on_the_last_round_and_closes_after_reload() -> void:
	for id in Mechanism.LOCKS_OPEN:
		var arms := _make(id)
		var part: String = Mechanism.PARTS[id].keys()[0]
		var rest := _part(part).transform
		arms.fire(0.4, true)
		_run(arms, 0.5)
		assert_false(_part(part).transform.is_equal_approx(rest), "'%s' buida s'ha de quedar oberta" % id)
		arms.play_reload(1.0, true)
		_run(arms, 1.2)
		assert_true(_part(part).transform.is_equal_approx(rest), "'%s' plena s'ha de tancar" % id)
		arms.free()


func test_hands_work_the_action() -> void:
	for spec in [[&"mauser_m43", "r"], [&"winchester_94", "r"], [&"remington_870", "l"]]:
		var arms := _make(spec[0])
		var start := _hand(arms, spec[1])
		var farthest := 0.0
		arms.fire(1.5, false)
		for i in range(160):
			arms.follow(POSE, STEP)
			farthest = maxf(farthest, _hand(arms, spec[1]).distance_to(start))
		assert_gt(farthest, 0.03, "La mà ha d'accionar '%s'" % spec[0])
		assert_true(_hand(arms, spec[1]).distance_to(start) < 0.002, "I tornar al lloc (%s)" % spec[0])
		arms.free()


## Amb bales encara a la recambra no cal armar; amb el carregador buit, sí.
func test_handle_is_racked_only_when_empty() -> void:
	for id in [&"ak47", &"dragunov_svd", &"mp5", &"cetme_c", &"uzi"]:
		for empty in [false, true]:
			var arms := _make(id)
			arms.play_reload(1.0, empty)
			var opened := _run(arms, 1.2) > 0.8
			assert_eq(opened, empty, "Armar '%s' amb buit=%s" % [id, empty])
			arms.free()


func test_shotgun_breaks_open_and_takes_two_shells() -> void:
	var arms := _make(&"escopeta_rovell")
	var barrels := _part("Barrels")
	var rest := barrels.transform
	arms.play_reload(1.0)
	_run(arms, 0.20)
	assert_gt(barrels.transform.basis.get_rotation_quaternion().angle_to(
		rest.basis.get_rotation_quaternion()), 0.5, "Els canons han de bascular")
	_run(arms, 0.66)
	for shell in arms._reload._shells:
		assert_true(shell.visible, "Hi ha d'haver un cartutx a cada canó")
	_run(arms, 0.3)
	assert_true(barrels.transform.is_equal_approx(rest), "Els canons s'han de tancar")
	for shell in arms._reload._shells:
		assert_false(shell.visible, "Tancada, els cartutxos no es dibuixen")
	arms.free()


func test_cancelled_reload_closes_the_action() -> void:
	for id in [&"escopeta_rovell", &"mauser_m43"]:
		var arms := _make(id)
		arms.play_reload(1.0)
		_run(arms, 0.4)
		assert_gt(arms._mechanism.open_amount(), 0.9, "'%s' ha d'estar oberta" % id)
		arms.cancel_reload()
		assert_true(arms._mechanism.open_amount() < 0.01, "Cancel·lar ha de tancar '%s'" % id)
		arms.free()
