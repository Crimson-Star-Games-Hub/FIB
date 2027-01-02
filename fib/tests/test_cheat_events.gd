@tool
extends McpTestSuite
## Esdeveniments de prova del menú de trampes (`StoryEvents`): cadascun ha de deixar la història a punt, tants cops
## com calgui, i sense tocar mai la partida desada.

const CheatMenuScript := preload("res://scripts/cheat_menu.gd")
const Registry := preload("res://scripts/locations/location_registry.gd")

var _save_dir := ""


func suite_name() -> String:
	return "cheat_events"


func setup() -> void:
	_save_dir = SaveGame.save_dir
	SaveGame.save_dir = "user://test_cheat_events"
	_restart()


func teardown() -> void:
	_restart()
	for slot in SaveGame.ALL_SLOTS:
		SaveGame.delete_slot(slot)
	SaveGame.save_dir = _save_dir


func _restart() -> void:
	GameState.start_new_character("Prova", GameState.GENDER_MALE, {})
	GameState.first_mission = false
	GameState.woke_up = true
	DialogueManager.flags.clear()
	QuestManager.load_quests()


func test_every_event_is_ready_to_play() -> void:
	var ids := {}
	for event in StoryEvents.EVENTS:
		var id := String(event["id"])
		assert_false(ids.has(id), "Id repetit: " + id)
		ids[id] = true
		_restart()
		var trip := StoryEvents.start(id)
		assert_true(trip["ok"], id)
		assert_eq(trip["scene_path"], Registry.by_id(event["lloc"]).scene)
		assert_false(SceneTransitions.arrival(GameState.take_pending_arrival()).is_empty(), "%s no té arribada" % id)
		for quest: StringName in event["fetes"]:
			assert_eq(QuestManager.get_status(quest), QuestManager.Status.COMPLETED, "%s: %s" % [id, quest])
		if event.has("missio"):
			assert_eq(QuestManager.get_status(event["missio"]), QuestManager.Status.ACTIVE, "%s: %s" % [id, event["missio"]])
			assert_eq(QuestManager.get_active_quest(), event["missio"], id)
		for item: StringName in event.get("objectes", {}):
			assert_true(GameState.has_item(item, event["objectes"][item]), "%s: falta %s" % [id, item])
		assert_eq(GameState.equipped_id(GameState.SLOT_WEAPON), &"m4a1", id)


## Cap flag ni cap missió de la taula no pot estar mal escrit: tots els ha de fer servir alguna altra peça del joc.
func test_the_table_only_uses_things_that_exist() -> void:
	var text := ""
	for folder in ["res://dialogues", "res://quests", "res://scripts", "res://scripts/war"]:
		for file in DirAccess.get_files_at(folder):
			if file.get_extension() in ["gd", "json"]:
				text += FileAccess.get_file_as_string(folder.path_join(file))
	for post in PresaForces.POSTS:
		text += '"%s"' % (PresaBattle.FALLEN_FLAG % post)
	for event in StoryEvents.EVENTS:
		var flags: Array = event["flags"].keys() if event["flags"] is Dictionary else event["flags"]
		if event.has("suports"):
			flags = flags + StoryEvents.SUPPORTS[event["suports"]].keys()
		for flag: String in flags:
			assert_contains(text, '"%s"' % flag, "%s: flag desconegut" % event["id"])
		for item: StringName in event.get("objectes", {}):
			assert_true(ItemDB.by_id(item) != null, String(item))


func test_an_event_can_be_replayed_after_finishing_it() -> void:
	StoryEvents.start("presa_cde")
	GameState.take_pending_arrival()
	DialogueManager.set_flag("batalla_presa_resolta", true)
	DialogueManager.set_flag("batalla_presa_perduda", true)
	GameState.mark_enemy_dead(&"presa_atac_pont_0_1", Vector3.ZERO, 0.0, "res://scenes/zaragoza.tscn")
	StoryEvents.start("presa_horda")
	assert_false(bool(DialogueManager.get_flag("batalla_presa_resolta", false)))
	assert_false(bool(DialogueManager.get_flag("batalla_presa_perduda", false)))
	assert_false(bool(DialogueManager.get_flag("marxa_costat_cde", false)), "Queda un sol bàndol")
	assert_true(GameState.dead_enemies.is_empty(), "Els morts d'abans tornen a ser-hi")
	assert_eq(QuestManager.get_status(&"batalla_presa"), QuestManager.Status.ACTIVE)


func test_the_rest_of_the_game_is_left_alone() -> void:
	DialogueManager.set_flag("govern_raso", "garcia")
	DialogueManager.set_flag("granada_curro_queda", true)
	GameState.add_vaines(500)
	StoryEvents.start("arena")
	assert_eq(String(DialogueManager.get_flag("govern_raso", "")), "garcia", "La Successió no es toca si no hi va")
	assert_true(bool(DialogueManager.get_flag("granada_curro_queda", false)))
	assert_true(GameState.inventory.has_vaines(500))


func test_supports_are_optional() -> void:
	StoryEvents.start("presa_horda")
	assert_false(bool(DialogueManager.get_flag("audiencia_vicari", false)))
	StoryEvents.start("presa_horda", true)
	assert_true(bool(DialogueManager.get_flag("audiencia_vicari", false)))


## Saltar a un esdeveniment desa primer la partida de debò, i després res no la pot trepitjar.
func test_the_real_game_is_saved_and_then_protected() -> void:
	DialogueManager.set_flag("granada_curro_queda", true)
	assert_true(SaveGame.can_save())
	StoryEvents.start("presa_cde")
	assert_true(SaveGame.slot_exists(SaveGame.AUTO_SLOT), "S'ha de desar abans de saltar-hi")
	assert_false(SaveGame.can_save(), "Dins de l'esdeveniment no es desa")
	assert_false(SaveGame.save_to_slot(SaveGame.AUTO_SLOT, false))
	var flags: Dictionary = SaveGame.read_slot(SaveGame.AUTO_SLOT)["flags"]
	assert_false(flags.has("batalla_presa_armada"), "La partida desada és la d'abans")
	_restart()
	assert_true(SaveGame.can_save(), "Una altra partida es torna a desar")


func test_the_intro_cannot_jump() -> void:
	GameState.first_mission = true
	var before := DialogueManager.flags.duplicate()
	assert_false(StoryEvents.start("presa_cde")["ok"])
	assert_eq(DialogueManager.flags, before)
	assert_eq(GameState.cheat_event, &"")
	GameState.first_mission = false


func test_the_menu_has_one_page_per_tab() -> void:
	var menu: Control = CheatMenuScript.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(menu)
	track(menu)
	assert_eq(menu._pages.size(), CheatMenuScript.TABS.size())
	for i in menu._pages.size():
		menu._show_tab(i)
		for j in menu._pages.size():
			assert_eq(menu._pages[j].visible, i == j, "Només es veu la pestanya triada")
	assert_eq(menu._events._buttons.size(), StoryEvents.EVENTS.size())
	menu._show_tab(0)
	GameState.cheat_invincible = true
	menu.open()
	assert_contains(menu._active.text, "invencible", "S'ha de veure què hi ha encès des de qualsevol pestanya")
	menu._on_reset_cheats()
	assert_eq(menu._active.text, "")


## Una partida desada abans que existissin les missions de la guerra també les ha de poder fer.
func test_an_old_save_gets_the_new_quests() -> void:
	var data := QuestManager.to_save_data()
	for table: String in ["quests", "status", "progress"]:
		data[table].erase("batalla_presa")
	data["quests"]["despertar"]["name"] = "Títol d'una versió antiga"
	assert_true(QuestManager.restore_from_save_data(data))
	assert_ne(QuestManager.get_quest(&"despertar")["name"], "Títol d'una versió antiga")
	DialogueManager.set_flag("batalla_presa_armada", true)
	assert_eq(QuestManager.get_status(&"batalla_presa"), QuestManager.Status.ACTIVE)


## El que el menú promet s'ha de poder fer de debò: la resposta clau de cada conversa hi és des del primer moment.
func test_the_key_conversation_is_available() -> void:
	for row: Array in [
		["clau_salma", &"ensanche_tecnico", "Desmunta-la"], ["clau_salma", &"ensanche_cambista", "peça per a les illes"],
		["clau_tecnat", &"granada_registradora", "clau de designació"], ["clau_guarda", &"guardia_enviat", "clau"],
		["tron", &"gran_matador", "La presa"], ["tron", &"vicari_purgatorio", "M'heu fet venir"], ["president", &"asamblea_president", "Què necessiteu"],
		["decidir_cde", &"presa_quadre", "Fer-ne tres claus"], ["decidir_horda", &"presa_quadre", "Deixar el quadre al General"]]:
		_restart()
		StoryEvents.start(row[0], true)
		DialogueManager.end_dialogue()
		assert_true(DialogueManager.start_dialogue(row[1]), "%s: %s" % [row[0], row[1]])
		var choices: Array = DialogueManager.get_available_choices()
		while not choices.is_empty() and bool(choices[0].get("advance", false)):
			DialogueManager.select_choice(0)
			choices = DialogueManager.get_available_choices()
		var labels := choices.map(func(c: Dictionary) -> String: return c["label"])
		assert_true(labels.any(func(l: String) -> bool: return row[2] in l), "%s · %s: %s" % [row[0], row[1], labels])
		DialogueManager.end_dialogue()
