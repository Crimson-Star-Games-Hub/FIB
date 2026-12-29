@tool
extends McpTestSuite
## Els vius recorden les ferides (i els gossos, el lloc) entre visites.

const DogSpawner := preload("res://scripts/mutant_dog_spawner.gd")
const CampSpawner := preload("res://scripts/camp_spawner.gd")


func suite_name() -> String:
	return "actor_memory"


func setup() -> void:
	GameState.start_new_character("Prova", &"ella")
	DialogueManager.flags.clear()


func teardown() -> void:
	DialogueManager.flags.clear()
	GameState.start_new_character("Prova", &"ella")


func _spawner(script: Script) -> Node3D:
	var node := Node3D.new()
	node.set_script(script)
	track(node)
	(Engine.get_main_loop() as SceneTree).root.add_child(node)
	return node


func test_dogs_keep_wounds_and_place() -> void:
	var first := _spawner(DogSpawner)
	var dog := first.get_node("GosMutant0") as Enemy
	dog.health.set_current_hp(20.0)
	dog.global_position = Vector3(3.2, 0.28, 9.0)
	first.free()
	dog = _spawner(DogSpawner).get_node("GosMutant0") as Enemy
	assert_true(absf(dog.health.current_hp() - 20.0) < 1.0, "En tornar segueix ferit")
	assert_true(dog.global_position.distance_to(Vector3(3.2, 0.28, 9.0)) < 0.1,
		"I on era")


func test_wounds_heal_with_time() -> void:
	var first := _spawner(DogSpawner)
	(first.get_node("GosMutant0") as Enemy).health.set_current_hp(10.0)
	first.free()
	DayNight.advance_hours(ActorMemory.HEAL_HOURS + 1.0)
	var dog := _spawner(DogSpawner).get_node("GosMutant0") as Enemy
	assert_eq(dog.health.current_hp(), dog.health.max_hp(), "Un dia després ja s'ha curat")


func test_saving_includes_who_is_in_the_scene_now() -> void:
	var dog := _spawner(DogSpawner).get_node("GosMutant1") as Enemy
	dog.health.set_current_hp(15.0)
	var data: Dictionary = JSON.parse_string(
		JSON.stringify(SaveGame._sanitize_for_json(SaveGame.build_save_data())))
	GameState.restore_from_save_data(data["game"])
	var state: Dictionary = GameState.actor_states.get("gos_clavegueram_1", {})
	assert_true(absf(float(state.get("hp", 0.0)) - 15.0) < 0.1, "La ferida es guarda")
	dog.health.set_current_hp(1.0)
	dog.get_parent().free()
	assert_true(absf(float(GameState.actor_states["gos_clavegueram_1"]["hp"]) - 15.0) < 0.1,
		"L'escena d'abans de carregar no pot tocar la partida carregada")


func test_fallen_camp_companions_do_not_come_back() -> void:
	DialogueManager.set_flag(String(CampSpawner.ASSAULT_IN_PROGRESS_FLAG), true)
	var first := _spawner(CampSpawner)
	(first.get_node("GuardaRasoA") as NPC).die(false)
	(first.get_node("GuardaRasoB") as NPC).health.set_current_hp(40.0)
	first.free()
	var second := _spawner(CampSpawner)
	assert_true((second.get_node("GuardaRasoA") as NPC).is_dead(), "Qui ha caigut, ha caigut")
	var wounded := second.get_node("GuardaRasoB") as NPC
	assert_true(wounded.is_companion, "Els vius segueixen amb tu")
	assert_true(absf(wounded.health.current_hp() - 40.0) < 1.0, "I amb les ferides")
