@tool
extends McpTestSuite
## Sentinella elèctrica: carrega a la vista, descarrega de lluny i es pot
## esquivar amb una paret o tallar amb un cop fort.

const SPAWNER := preload("res://scripts/sentinel_spawner.gd")

var _root: Node3D
var _player: Node3D
var _sentinel: Sentinel


func suite_name() -> String:
	return "sentinel"


func setup() -> void:
	GameState.start_new_character("Prova", GameState.GENDER_MALE)
	GameState.clear_modals()
	_root = Node3D.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(_root)
	_player = Node3D.new()
	_player.add_to_group("player")
	_root.add_child(_player)
	_player.global_position = Vector3(0.0, 0.0, -8.0)
	_sentinel = Sentinel.new()
	_root.add_child(_sentinel)
	_sentinel._player = _player


func teardown() -> void:
	_root.get_parent().remove_child(_root)
	_root.free()
	GameState.start_new_character("Prova", GameState.GENDER_MALE)


func _tick(seconds: float) -> void:
	for i in range(int(seconds * 60.0)):
		_sentinel._physics_process(1.0 / 60.0)


func test_it_charges_before_hurting_you() -> void:
	var full := GameState.health.current_hp()
	_tick(0.5)
	assert_true(_sentinel.is_charging(), "En veure't, carrega")
	assert_eq(GameState.health.current_hp(), full, "La càrrega encara no fa mal")
	_tick(Sentinel.CHARGE_TIME)
	assert_true(GameState.health.current_hp() < full, "Després descarrega de lluny")
	assert_false(_sentinel.is_charging(), "I descansa")


func test_getting_out_of_reach_wastes_the_shot() -> void:
	var full := GameState.health.current_hp()
	_tick(0.5)
	assert_true(_sentinel.is_charging())
	_player.global_position = Vector3(0.0, 0.0, -40.0)
	_tick(Sentinel.CHARGE_TIME)
	assert_eq(GameState.health.current_hp(), full)


func test_a_strong_hit_cuts_the_charge() -> void:
	_tick(0.5)
	_sentinel.take_damage(Attribute.ROVELL, 5.0)
	assert_true(_sentinel.is_charging(), "Una esgarrapada no l'atura")
	_sentinel.take_damage(Attribute.ROVELL, 30.0)
	assert_false(_sentinel.is_charging(), "Un cop fort, sí")


func test_it_is_a_machine() -> void:
	# El blindatge explícit del sentinella (PLATING) continua reduint el mal
	# amb la corba def/(def+50), tot i que els atributs ja no protegeixen.
	assert_true(is_equal_approx(_sentinel.health.resistance(Attribute.PLOM), 12.0 / 62.0),
		"El blindatge de Plom del sentinella ha de seguir vigent")
	assert_true(is_equal_approx(_sentinel.health.resistance(Attribute.VOLTAGE), 40.0 / 90.0),
		"El blindatge de Voltage del sentinella ha de seguir vigent")
	assert_eq(_sentinel.health.resistance(Attribute.ROVELL), 0.0,
		"Contra Rovell el sentinella no té blindatge")
	assert_eq(String(_sentinel.attack_type), String(Attribute.VOLTAGE))
	assert_false(_sentinel.can_be_intimidated())
	assert_true(_sentinel.chase_speed < 5.0, "Se'n pot fugir caminant")
	assert_eq(StringName(_sentinel.corpse_sure_loot()[0]["id"]), &"bateria")
	for id in _sentinel.corpse_loot_table():
		assert_true(ItemDB.by_id(id) != null, "No existeix %s" % id)


func test_dead_sentinels_stay_dead() -> void:
	var ids := SPAWNER.persistent_ids(&"fabrica_hierros")
	assert_eq(ids.size(), 3)
	GameState.mark_enemy_dead(ids[0], Vector3(1, 0, 1), 0.0, "")
	var spawner := SPAWNER.new()
	spawner.zone = &"fabrica_hierros"
	_root.add_child(spawner)
	assert_eq(spawner.get_child_count(), 3)
	assert_true((spawner.get_child(0) as Enemy).is_dead())
	assert_false((spawner.get_child(1) as Enemy).is_dead())


func test_scenes_use_them() -> void:
	for scene in ["fabrica_hierros"]:
		var text := FileAccess.get_file_as_string(SceneTransitions.scene_path(scene))
		assert_contains(text, "sentinel_spawner.gd")
		assert_contains(text, 'zone = &"%s"' % scene)
	# L'Almacén de Ciudad Caos no en té cap: la vigila un guarda de la Horda.
	var almacen := FileAccess.get_file_as_string(SceneTransitions.scene_path("caos_almacen"))
	assert_false(almacen.contains("sentinel_spawner.gd"),
		"La Horda no té màquines: cap sentinella a l'Almacén")
