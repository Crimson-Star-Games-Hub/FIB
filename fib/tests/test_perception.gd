extends McpTestSuite
## Percepció compartida de gossos i NPCs: con de visió, sospita, cerca de
## l'últim lloc conegut i rendició.

const STEP := 1.0 / 60.0


class FakePlayer extends CharacterBody3D:
	var crouched := false

	func is_crouching() -> bool:
		return crouched


class BareNpc extends NPC:
	func _build_visuals() -> void:
		pass

	func _build_prompt() -> void:
		pass

	func _build_detection_area() -> void:
		pass


var _player: FakePlayer


func suite_name() -> String:
	return "perception"


func setup() -> void:
	GameState.clear_modals()
	FactionAlert.reset()
	_box(Vector3(120, 0.4, 120), Vector3(0, -0.2, 0))
	_player = FakePlayer.new()
	_player.add_to_group("player")
	_player.collision_layer = 1
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.8
	shape.shape = capsule
	shape.position.y = 0.92
	_player.add_child(shape)
	_player.position = Vector3(0, 0, -6)
	track(_player)
	_root().add_child(_player)


func teardown() -> void:
	FactionAlert.reset()


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


## Dins d'un mateix tic, un cos cinemàtic no es mou per als raigs fins al pas
## següent: traient-lo i tornant-lo a posar, sí.
func _teleport(where: Vector3) -> void:
	_root().remove_child(_player)
	_player.position = where
	_root().add_child(_player)


func _box(size: Vector3, at: Vector3) -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	body.position = at
	track(body)
	_root().add_child(body)


func _dog() -> MutantDog:
	var dog := MutantDog.new()
	dog.setup("Gos de prova", 50.0, 0.0, Attribute.VIOLENCIA, 0, 0)
	dog.chase_speed = 6.2
	dog.aggro_range = 12.0
	dog.attack_range = 1.8
	track(dog)
	_root().add_child(dog)
	return dog


func _npc() -> BareNpc:
	var npc := BareNpc.new()
	npc.display_name = "Persona de prova"
	npc.attack_damage = 0.0
	npc.use_default_weapon = false
	track(npc)
	_root().add_child(npc)
	return npc


func _run(body: Node, seconds: float) -> void:
	for i in range(roundi(seconds / STEP)):
		body._physics_process(STEP)


func test_states_go_from_suspicion_to_search_and_back_to_calm() -> void:
	var p := Perception.new()
	p.hear(Vector3(3, 0, 0))
	assert_eq(p.state, Perception.State.SUSPICIOUS, "Un soroll desperta sospita")
	p.update(Perception.SUSPICION_TIME, false, false, Vector3.ZERO)
	assert_eq(p.state, Perception.State.SEARCHING, "Després hi va")
	assert_eq(p.last_known, Vector3(3, 0, 0), "Va al lloc del soroll, no on ets ara")
	p.arrive()
	p.update(Perception.SEARCH_LOOK_TIME, false, false, Vector3.ZERO)
	assert_eq(p.state, Perception.State.CALM, "Si no troba res, es calma")
	p.update(STEP, true, false, Vector3.ONE)
	assert_true(p.in_combat(), "Si et veu, combat")
	p.update(Perception.COMBAT_MEMORY, false, false, Vector3.ONE)
	assert_eq(p.state, Perception.State.SEARCHING, "Si et perd, et busca")


func test_dog_only_sees_what_is_in_front() -> void:
	var dog := _dog()
	dog.rotation.y = PI  # d'esquena al jugador
	_run(dog, 0.5)
	assert_false(dog.is_in_combat(), "D'esquena no et pot veure")
	dog.rotation.y = 0.0
	_run(dog, 0.1)
	assert_true(dog.is_in_combat(), "De cara, sí")


func test_dog_notices_you_when_you_touch_it() -> void:
	var dog := _dog()
	dog.rotation.y = PI
	_teleport(Vector3(0, 0, -1.3))
	_player.crouched = true
	dog._physics_process(STEP)
	assert_false(dog.is_in_combat(), "Ajupit et pots acostar per darrere")
	_player.crouched = false
	dog._physics_process(STEP)
	assert_true(dog.is_in_combat(), "Dret i tan a prop, et nota")


func test_dog_gives_up_and_goes_home_when_it_loses_you() -> void:
	var dog := _dog()
	_run(dog, 0.3)
	assert_true(dog.is_in_combat())
	# El jugador desapareix darrere d'una paret llarga.
	_box(Vector3(60, 4, 0.5), Vector3(0, 2, -20))
	_teleport(Vector3(0, 0, -40))
	_run(dog, Perception.COMBAT_MEMORY + 0.2)
	assert_true(dog.is_alerted(), "Quan et perd de vista, et busca")
	_run(dog, Perception.SEARCH_TRAVEL_TIME + Perception.SEARCH_LOOK_TIME + 0.5)
	assert_false(dog.is_alerted(), "Al cap d'una estona es rendeix")
	assert_false(dog.is_in_combat())
	_run(dog, 20.0)
	assert_true(dog.global_position.length() < 1.0, "I torna on vivia (%s)" % dog.global_position)


func test_hostile_npc_loses_you_and_finds_you_again() -> void:
	var npc := _npc()
	npc.make_hostile()
	_run(npc, 0.3)
	assert_true(npc.is_in_combat(), "Si et veu, et persegueix")
	_box(Vector3(60, 4, 0.5), Vector3(0, 2, -12))
	_teleport(Vector3(0, 0, -30))
	_run(npc, Perception.COMBAT_MEMORY + 0.3)
	assert_true(npc.is_alerted(), "Quan et perd, et busca")
	_run(npc, 40.0)
	assert_false(npc.is_alerted(), "Es rendeix")
	assert_false(npc.is_in_combat())
	assert_true(npc.is_hostile(), "Però no t'ha perdonat")
	_teleport(npc.global_position - npc.global_transform.basis.z * 5.0)
	_run(npc, 0.2)
	assert_true(npc.is_in_combat(), "Si et torna a veure, hi torna")


func test_relentless_npc_never_gives_up() -> void:
	var npc := _npc()
	npc.relentless = true
	npc.make_hostile()
	_box(Vector3(60, 4, 0.5), Vector3(0, 2, -12))
	_teleport(Vector3(0, 0, -30))
	_run(npc, 6.0)
	assert_true(npc.is_in_combat(), "En una batalla de missió no es rendeix ningú")


func test_neighbours_do_not_see_behind_their_back() -> void:
	var npc := _npc()
	assert_true(npc.sees_player(), "De cara et veu")
	npc.rotation.y = PI
	assert_false(npc.sees_player(), "D'esquena no")


# --- Soroll dels trets ---------------------------------------------------------

func test_each_weapon_has_its_noise() -> void:
	assert_gt(NoiseEvents.radius_for(ItemDB.escopeta_rovell()),
		NoiseEvents.radius_for(ItemDB.pistola_plom()), "L'escopeta se sent més lluny")
	assert_gt(NoiseEvents.radius_for(ItemDB.pistola_plom()),
		NoiseEvents.radius_for(ItemDB.barra_ferro()), "Un cop se sent molt menys que un tret")
	assert_eq(NoiseEvents.radius_for(ItemDB.quitapenas()), 0.0, "Llançar una Quitapenas és silenciós")


func test_a_shot_brings_dogs_and_guards_but_not_neighbours() -> void:
	var dog := _dog()
	dog.rotation.y = PI
	dog.position = Vector3(0, 0, 14)
	var guard := _npc()
	guard.faction_guard = true
	guard.position = Vector3(4, 0, 14)
	guard.rotation.y = PI
	var neighbour := _npc()
	neighbour.position = Vector3(-4, 0, 14)
	NoiseEvents.emit_from(_player, NoiseEvents.radius_for(ItemDB.barra_ferro()))
	assert_false(dog.is_alerted(), "Un cop de barra no se sent a 20 m")
	NoiseEvents.emit_from(_player, NoiseEvents.radius_for(ItemDB.pistola_plom()))
	assert_true(dog.is_alerted(), "El gos ha sentit el tret")
	assert_true(guard.is_alerted(), "El guàrdia, també")
	assert_false(neighbour.is_alerted(), "Un veí no va cap als trets")
	_run(guard, 4.0)
	assert_true(guard.global_position.z < 11.0, "El guàrdia hi acudeix (z %.1f)" % guard.global_position.z)
	assert_false(guard.is_hostile(), "Mirar què passa no és atacar")


func test_walls_muffle_the_shot() -> void:
	var dog := _dog()
	dog.position = Vector3(0, 0, 14)
	dog.rotation.y = PI
	_box(Vector3(40, 4, 0.5), Vector3(0, 2, 5))
	NoiseEvents.emit_from(_player, NoiseEvents.radius_for(ItemDB.pistola_plom()))
	assert_false(dog.is_alerted(), "La paret apaga el tret")
