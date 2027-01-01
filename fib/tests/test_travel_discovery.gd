@tool
extends McpTestSuite
## Com es descobreixen les capitals: diàlegs, converses de fons i papers. Cada una ha de tenir una font que
## no depengui de ningú que hagi pogut morir o marxar.

const Director := preload("res://scripts/npc_conversation_director.gd")
const RasoSpawner := "res://scenes/raso.tscn"


func suite_name() -> String:
	return "travel_discovery"


func setup() -> void:
	GameState.start_new_character("Prova fonts", GameState.GENDER_MALE, {})


func teardown() -> void:
	DialogueManager.end_dialogue()
	GameState.start_new_character("Prova fonts", GameState.GENDER_MALE, {})
	DialogueManager.flags.clear()
	QuestManager.load_quests()


func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))


## Fitxers de diàleg on algun node o resposta descobreix `city`.
func _speakers(city: StringName) -> Array[String]:
	var out: Array[String] = []
	for file in DirAccess.get_files_at("res://dialogues"):
		if file.ends_with(".json") and FileAccess.get_file_as_string("res://dialogues/" + file) \
				.contains("\"discover_location\": \"%s\"" % city):
			out.append(file.get_basename())
	return out


func test_someone_talks_about_each_capital() -> void:
	assert_true(_speakers(&"granada").has("alcalde"), "L'Alcalde diu que se'n va a Granada")
	assert_true(_speakers(&"zaragoza").has("ensanche_cambista"))
	assert_true(_speakers(&"puerto_hundido").has("raso_pescador"))
	assert_true(_speakers(&"ciudad_caos").has("caravana"), "Qui puja a la caravana sempre sap tornar")


func test_dialogue_effect_discovers_and_says_who_told_it() -> void:
	var heard: Array = []
	var listen := func(id: StringName, source: String) -> void: heard.append([id, source])
	GameState.provincial_location_discovered.connect(listen)
	DialogueManager.current_npc_name = "Pescador"
	DialogueManager._apply_effects([{"discover_location": "puerto_hundido"}])
	DialogueManager._apply_effects([{"discover_location": "puerto_hundido"}])
	GameState.provincial_location_discovered.disconnect(listen)
	DialogueManager.current_npc_name = ""
	assert_eq(heard, [[&"puerto_hundido", "Pescador"]], "Un sol avís, amb el nom de qui ho ha dit")
	assert_true(DialogueManager.check_condition({"knows": "puerto_hundido"}))
	assert_false(DialogueManager.check_condition({"knows": "puerto_hundido", "value": false}))
	assert_true(DialogueManager.check_condition({"knows": "m_zero", "value": false}))


func test_papers_count_when_read() -> void:
	for row: Array in [[&"itinerari_alcalde", &"granada"], [&"full_quadern_bord", &"barcelona"]]:
		var def := ItemDB.by_id(row[0])
		assert_true(def.readable, "%s s'ha de poder llegir" % row[0])
		GameState.force_add_item(def, 1)
		assert_false(GameState.is_provincial_location_discovered(row[1]), "Agafar-lo no és llegir-lo")
		TravelDiscovery.read_document(def)
		assert_true(GameState.is_provincial_location_discovered(row[1]))
		assert_true(ResourceLoader.exists("res://assets/Icons/Items/%s.png" % row[0]), "Falta la icona de %s" % row[0])
	var chest: LootContainer = load("res://scripts/platja_shell.gd").sailor_chest()
	assert_true(chest.initial_entries.any(func(e: Dictionary) -> bool: return e["id"] == &"full_quadern_bord"))
	chest.free()


func test_dead_mayor_still_carries_the_way_to_granada() -> void:
	assert_contains(FileAccess.get_file_as_string("res://scripts/ajuntament_spawner.gd"),
		"carried_items = [&\"itinerari_alcalde\"]")


func test_old_saves_remember_the_mayor_goodbye() -> void:
	TravelDiscovery.migrate({})
	assert_false(GameState.is_provincial_location_discovered(&"granada"))
	TravelDiscovery.migrate({"alcalde_marxat": true, "alcalde_mort": true})
	assert_false(GameState.is_provincial_location_discovered(&"granada"))
	TravelDiscovery.migrate({"alcalde_sortida_pendent": true})
	assert_true(GameState.is_provincial_location_discovered(&"granada"))


func test_each_scene_only_hears_its_own_conversations() -> void:
	var raso := 0
	for conv: Dictionary in _json("res://dialogues/converses_npc.json")["conversations"]:
		var id := String(conv["id"])
		if id.begins_with("successio_") or id.begins_with("raso_"):
			assert_eq(String(conv.get("place", "")), "raso", id)
			raso += 1
		elif id.begins_with("granada_"):
			assert_eq(String(conv.get("place", "")), "granada", id)
		else:
			assert_false(conv.has("place"), "%s és de la mansió" % id)
	assert_gt(raso, 6)
	assert_contains(FileAccess.get_file_as_string(RasoSpawner), "place = \"raso\"")


## Reprodueix la conversa de la Horda amb el jugador a `distance` metres.
func _overhear(distance: float) -> bool:
	setup()
	var tree := Engine.get_main_loop() as SceneTree
	var stage := Node3D.new()
	tree.root.add_child(stage)
	var pair: Array[NPC] = []
	for i in 2:
		var npc := NPC.new()
		npc.display_name = "Veí %d" % i
		stage.add_child(npc)
		npc.global_position = Vector3(i * 1.5, 0.0, 0.0)
		pair.append(npc)
	var player := Node3D.new()
	stage.add_child(player)
	player.add_to_group("player")
	player.global_position = Vector3(0.75, 0.0, distance)
	var director: Node = Director.new()
	director.place = "raso"
	stage.add_child(director)
	for conv: Dictionary in _json("res://dialogues/converses_npc.json")["conversations"]:
		if String(conv["id"]) == "raso_m_zero":
			director._begin_talk(pair[0], pair[1], conv)
	for i in 8:
		if director._active:
			director._tick_talk(60.0)
	var known := GameState.is_provincial_location_discovered(&"m_zero")
	tree.root.remove_child(stage)
	stage.free()
	return known


func test_overhearing_needs_to_be_close() -> void:
	assert_true(_overhear(3.0), "Sentir la conversa sencera descobreix M-Zero")
	assert_false(_overhear(200.0), "De lluny no se sent res")
