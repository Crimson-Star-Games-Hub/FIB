@tool
extends McpTestSuite
## El Preso del Almacén: en alliberar-lo surt de la gàbia i té on anar.

const WorldScript := preload("res://scripts/caos_almacen_world.gd")
const SpawnerScript := preload("res://scripts/caos_almacen_spawner.gd")
const CascoSpawner := preload("res://scripts/caos_casco_spawner.gd")
const Cage := preload("res://scripts/caos_almacen_cage.gd")
const TICK := 1.0 / 60.0


func suite_name() -> String:
	return "prisoner"


func setup() -> void:
	GameState.start_new_character("Prova", &"ella")
	GameState.modal_open = false
	DialogueManager.flags.clear()


func teardown() -> void:
	DialogueManager.flags.clear()
	GameState.start_new_character("Prova", &"ella")


func _add(script: Script) -> Node3D:
	var node := Node3D.new()
	node.set_script(script)
	track(node)
	(Engine.get_main_loop() as SceneTree).root.add_child(node)
	return node


func _is_inside_cage(where: Vector3) -> bool:
	return where.x > Cage.X0 and where.z > Cage.Z0


func test_the_freed_prisoner_walks_out() -> void:
	var world := _add(WorldScript)
	var spawner := _add(SpawnerScript)
	var cage := world.get_node("JaulaAlmacen")
	var npc := spawner.get_node("PresoDelAlmacen") as NPC
	assert_false(cage.is_open(), "La gàbia comença tancada")
	for i in 120:
		npc._physics_process(TICK)
	assert_true(_is_inside_cage(npc.global_position), "Tancat, no en surt")
	DialogueManager.set_flag(Cage.FREED_FLAG, true)
	assert_true(cage.is_open(), "En alliberar-lo s'obre la porta")
	# La col·lisió de la porta desapareix al final del fotograma.
	for body in cage.get_children():
		if body.name == "ColisioJaulaPorta":
			body.free()
			break
	for i in 60 * 25:
		npc._physics_process(TICK)
		if not npc.is_returning_to_post():
			break
	assert_false(_is_inside_cage(npc.global_position), "Alliberat, surt de la gàbia")
	assert_true(npc.global_position.distance_to(SpawnerScript.FREE_SPOT) < 0.8,
		"I espera a fora")


func test_later_he_lives_at_the_tanneries() -> void:
	DialogueManager.set_flag(Cage.FREED_FLAG, true)
	assert_true(_add(SpawnerScript).get_node_or_null("PresoDelAlmacen") == null,
		"A la visita següent ja no és al magatzem")
	assert_true(_add(CascoSpawner).get_node_or_null("PresoDelAlmacen") != null,
		"Viu a les Adoberies")


func test_captive_he_is_not_at_the_tanneries() -> void:
	assert_true(_add(CascoSpawner).get_node_or_null("PresoDelAlmacen") == null,
		"Mentre és pres no pot ser enlloc més")
