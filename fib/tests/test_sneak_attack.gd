extends McpTestSuite
## Ajupir-se fa el cos més baix i atacar qui no se t'espera fa més mal.

const PlayerScene := preload("res://scenes/player.tscn")
const STEP := 1.0 / 60.0

var _player: CharacterBody3D
var _toggle_before := false


func suite_name() -> String:
	return "sneak_attack"


func setup() -> void:
	GameState.start_new_character("Prova", &"ella")
	GameState.clear_modals()
	_toggle_before = GameSettings.crouch_toggle
	GameSettings.crouch_toggle = true
	_box(Vector3(40, 0.4, 40), Vector3(0, -0.2, 0))
	_player = PlayerScene.instantiate()
	track(_player)
	_root().add_child(_player)


func teardown() -> void:
	GameSettings.crouch_toggle = _toggle_before
	GameState.start_new_character("Prova", &"ella")


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func _box(size: Vector3, at: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	body.position = at
	track(body)
	_root().add_child(body)
	return body


func _crouch(on: bool) -> void:
	_player._crouch_toggled = on
	_player._update_stance(STEP)


func _height() -> float:
	return (_player.get_node("CollisionShape3D").shape as CapsuleShape3D).height


## Gos davant del jugador (que mira cap a -Z), d'esquena a ell.
func _dog() -> MutantDog:
	var dog := MutantDog.new()
	dog.setup("Gos de prova", 1000.0, 0.0, Attribute.VIOLENCIA, 0, 0)
	dog.chase_speed = 6.2
	dog.aggro_range = 12.0
	dog.position = Vector3(0, 0, -2.0)
	track(dog)
	_root().add_child(dog)
	return dog


func test_crouching_lowers_the_body() -> void:
	var standing := _height()
	_crouch(true)
	assert_true(_height() < standing * 0.75, "La càpsula s'ha d'abaixar (%.2f)" % _height())
	assert_true(absf(_player.get_node("CollisionShape3D").position.y - _height() * 0.5) < 0.001,
		"Els peus es queden a terra")
	_crouch(false)
	assert_eq(_height(), standing, "Dret, torna a la seva alçada")


func test_cannot_stand_up_under_a_low_ceiling() -> void:
	_crouch(true)
	var table := _box(Vector3(3, 0.1, 3), Vector3(0, 1.35, 0))
	_crouch(false)
	assert_true(_player.is_crouching(), "Sota una taula no et pots aixecar")
	_root().remove_child(table)
	_crouch(false)
	assert_false(_player.is_crouching(), "Fora de sota, sí")


func test_surprise_multiplier_grows_with_astucia() -> void:
	var stats := CharacterStats.new()
	var base := Combat.sneak_multiplier(null, stats)
	stats.set_attribute(Attribute.ASTUCIA, 50)
	assert_gt(Combat.sneak_multiplier(null, stats), base, "L'Astúcia hi ha de comptar")
	assert_gt(base, Combat.sneak_multiplier(ItemDB.pistola_plom(), CharacterStats.new()),
		"El cop silenciós val més que el tret")


func test_only_a_crouched_attack_on_someone_unaware_counts() -> void:
	var dog := _dog()
	assert_false(PlayerAttack.is_sneak_attack(_player, dog), "Dret no és per sorpresa")
	_crouch(true)
	assert_true(PlayerAttack.is_sneak_attack(_player, dog), "Ajupit i sense que et vegi, sí")
	dog._perception.enter_combat(_player.global_position)
	assert_false(PlayerAttack.is_sneak_attack(_player, dog), "Si ja et persegueix, no")


func test_surprise_attack_reaches_the_target_and_hurts_more() -> void:
	var dog := _dog()
	var hits: Array = []
	var note := func(_t: Node, applied: float, critical: bool, sneak: bool) -> void:
		hits.append([applied / (Combat.UNARMED_CRIT_MULTIPLIER if critical else 1.0), sneak])
	GameState.combat_hit.connect(note)
	_player.head.rotation.x = deg_to_rad(-25.0)
	_crouch(true)
	_player._attack.perform(null)
	_player._attack.perform(null)
	GameState.combat_hit.disconnect(note)
	assert_eq(hits.size(), 2, "Els dos cops han de tocar el gos")
	assert_true(hits[0][1], "El primer és per sorpresa")
	assert_false(hits[1][1], "El segon ja no")
	assert_true(absf(hits[0][0] / hits[1][0] - Combat.sneak_multiplier(null, GameState.stats)) < 0.05)


func test_npc_looking_at_you_is_not_surprised() -> void:
	var npc := NPC.new()
	npc.position = Vector3(0, 0, -5)
	npc.rotation.y = PI  # de cara al jugador
	track(npc)
	_root().add_child(npc)
	_crouch(true)
	assert_false(npc.is_unaware(), "Si et mira, no hi ha sorpresa")
	npc.rotation.y = 0.0
	assert_true(npc.is_unaware(), "D'esquena, sí")
