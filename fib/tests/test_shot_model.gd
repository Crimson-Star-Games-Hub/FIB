extends McpTestSuite
## Trets: dispersió, perdigons, caiguda amb la distància i retrocés.

const PlayerScene := preload("res://scenes/player.tscn")


class Target extends StaticBody3D:
	var hits: Array[float] = []

	func take_damage(_dtype: StringName, amount: float) -> float:
		hits.append(amount)
		return amount


var _player: CharacterBody3D


func suite_name() -> String:
	return "shot_model"


func setup() -> void:
	GameState.start_new_character("Prova", &"ella")
	GameState.clear_modals()
	_player = PlayerScene.instantiate()
	track(_player)
	_root().add_child(_player)


func teardown() -> void:
	GameState.start_new_character("Prova", &"ella")


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


## Blanc de la mida d'una persona a `distance` metres davant del jugador.
func _target(distance: float) -> Target:
	var body := Target.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.7, 1.8, 0.5)
	shape.shape = box
	body.add_child(shape)
	body.position = Vector3(0, 1.5, -distance)
	track(body)
	_root().add_child(body)
	return body


## Mal mitjà per tret sense crítics.
func _average(weapon: ItemDef, distance: float, aiming: bool, shots: int = 400) -> float:
	weapon.crit_chance = 0.0
	var target := _target(distance)
	_player._aiming = aiming
	var total := 0.0
	for i in range(shots):
		_player.head.rotation.x = 0.0
		_player._attack.perform(weapon)
	for hit in target.hits:
		total += hit
	_root().remove_child(target)
	return total / float(shots)


func test_aiming_and_standing_still_is_more_precise() -> void:
	var pistol := ItemDB.pistola_plom()
	var still := ShotModel.spread(pistol, 0.0, false, false)
	assert_gt(still, ShotModel.spread(pistol, 0.0, true, false), "Apuntar tanca el tret")
	assert_gt(still, ShotModel.spread(pistol, 0.0, false, true), "Ajupit, també")
	assert_gt(ShotModel.spread(pistol, 5.0, false, false), still, "Caminant s'obre")
	assert_gt(ShotModel.spread(pistol, 8.5, false, false),
		ShotModel.spread(pistol, 5.0, false, false), "Corrent, encara més")
	assert_eq(ShotModel.spread(ItemDB.barra_ferro(), 8.5, false, false), 0.0, "Un cop no es dispersa")


func test_sight_mod_tightens_the_shot() -> void:
	var plain := ItemDB.pistola_plom()
	var scoped := plain.clone_with_id(&"prova_mira")
	scoped.mods = [&"mira_pistola"]
	assert_gt(ShotModel.spread(plain, 0.0, false, false), ShotModel.spread(scoped, 0.0, false, false))


func test_damage_drops_with_distance() -> void:
	var pistol := ItemDB.pistola_plom()
	assert_eq(ShotModel.falloff(pistol, 10.0), 1.0, "De prop fa tot el mal")
	assert_gt(1.0, ShotModel.falloff(pistol, 35.0), "De lluny en perd")
	assert_true(absf(ShotModel.falloff(pistol, 80.0) - 0.4) < 0.001, "Però no arriba a zero")
	assert_gt(ShotModel.falloff(pistol, 15.0), ShotModel.falloff(ItemDB.escopeta_rovell(), 15.0))


func test_shotgun_rules_up_close_and_pistol_from_afar() -> void:
	var shotgun_near := _average(ItemDB.escopeta_rovell(), 3.0, false)
	var pistol_near := _average(ItemDB.pistola_plom(), 3.0, false)
	assert_gt(shotgun_near, pistol_near * 1.8, "De prop mana l'escopeta (%.1f / %.1f)" % [shotgun_near, pistol_near])
	var shotgun_far := _average(ItemDB.escopeta_rovell(), 25.0, true)
	var pistol_far := _average(ItemDB.pistola_plom(), 25.0, true)
	assert_gt(pistol_far, shotgun_far * 3.0, "De lluny, la pistola (%.1f / %.1f)" % [pistol_far, shotgun_far])
	assert_gt(pistol_far, _average(ItemDB.pistola_plom(), 25.0, false) * 1.3, "I apuntant encertes més")


func test_pellets_count_as_one_hit() -> void:
	var target := _target(2.0)
	_player._attack.perform(ItemDB.escopeta_rovell())
	assert_eq(target.hits.size(), 1, "Tots els perdigons fan un sol cop")


func test_recoil_lifts_the_view_and_partly_returns() -> void:
	_player.head.rotation.x = 0.0
	_player._attack.perform(ItemDB.escopeta_rovell())
	var kicked: float = _player.head.rotation.x
	assert_gt(kicked, deg_to_rad(2.0), "L'escopeta puja la vista")
	for i in range(120):
		_player._attack.update(1.0 / 60.0)
	assert_true(_player.head.rotation.x < kicked * 0.6, "La vista torna cap al lloc")
	assert_gt(_player.head.rotation.x, 0.0, "Però no del tot: cal corregir-la")
