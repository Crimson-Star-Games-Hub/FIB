@tool
extends McpTestSuite
## Tests de l'interior del Motel de El Raso: escena, mapa, món, NPCs, diàlegs
## de la missió del rescat i recompenses.

const MOTEL_SCENE := "res://scenes/motel.tscn"
const MOTEL_WORLD := "res://scripts/motel_world.gd"
const MOTEL_LAYOUT := "res://scripts/motel_layout.gd"
const MOTEL_BUILDER := "res://scripts/motel_builder.gd"
const MOTEL_PROPS := "res://scripts/motel_props.gd"
const MOTEL_ROOM_PROPS := "res://scripts/motel_room_props.gd"
const MOTEL_SCENE_SCRIPT := "res://scripts/motel_scene.gd"
const MOTEL_SPAWNER := "res://scripts/motel_spawner.gd"
const ELIAS_DIALOGUE := "res://dialogues/elias.json"
const JONATAN_DIALOGUE := "res://dialogues/jonatan.json"
const MARIA_DIALOGUE := "res://dialogues/maria_motel.json"
const MOTEL_QUEST := "res://quests/motel/rescat_motel.json"


func suite_name() -> String:
	return "motel"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _parse_json(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(_read_text(path))
	return parsed as Dictionary if parsed is Dictionary else {}


func _validate_dialogue(path: String) -> void:
	var dlg := _parse_json(path)
	assert_false(dlg.is_empty(), "El diàleg %s ha de ser JSON vàlid" % path)
	if dlg.is_empty():
		return
	var nodes: Dictionary = dlg.get("nodes", {})
	assert_true(nodes is Dictionary and not nodes.is_empty(), "El diàleg ha de tenir nodes")
	var start := String(dlg.get("start_node", ""))
	assert_true(nodes.has(start), "El start_node ha d'existir")
	for node_id in nodes:
		var node: Dictionary = nodes[node_id] as Dictionary
		assert_true(node.has("text"), "El node %s ha de tenir text" % node_id)
		for choice in node.get("choices", []):
			if not (choice is Dictionary):
				continue
			for key in ["next", "next_fail", "next_success", "next_failure", "fail_next"]:
				if not choice.has(key) or choice[key] == null:
					continue
				var target := String(choice[key])
				assert_true(nodes.has(target),
					"El node %s apunta a un node inexistent: %s" % [node_id, target])


func test_motel_scene_and_scripts_exist() -> void:
	assert_true(ResourceLoader.exists(MOTEL_SCENE), "motel.tscn ha d'existir")
	var text := _read_text(MOTEL_SCENE)
	assert_contains(text, "res://scripts/motel_scene.gd", "Falta el director de l'escena")
	assert_contains(text, "res://scripts/motel_world.gd", "Falta el món del motel")
	assert_contains(text, "res://scripts/motel_spawner.gd", "Falten els NPCs del motel")
	assert_contains(text, "res://scripts/hud.gd", "Falta el HUD")
	assert_contains(text, "res://scenes/player.tscn", "Falta el jugador")
	assert_contains(text, "res://scenes/post_process.tscn", "Falta el post-processat")
	assert_contains(text, "[node name=\"World\"", "Falta el node World")
	assert_contains(text, "[node name=\"NPCs\"", "Falta el node NPCs")
	assert_contains(text, "[node name=\"Player\"", "Falta el node Player")
	assert_true(ResourceLoader.exists(MOTEL_WORLD), "motel_world.gd ha d'existir")
	assert_true(ResourceLoader.exists(MOTEL_LAYOUT), "motel_layout.gd ha d'existir")
	assert_true(ResourceLoader.exists(MOTEL_BUILDER), "motel_builder.gd ha d'existir")
	assert_true(ResourceLoader.exists(MOTEL_PROPS), "motel_props.gd ha d'existir")
	assert_true(ResourceLoader.exists(MOTEL_ROOM_PROPS), "motel_room_props.gd ha d'existir")
	assert_true(ResourceLoader.exists(MOTEL_SCENE_SCRIPT), "motel_scene.gd ha d'existir")
	assert_true(ResourceLoader.exists(MOTEL_SPAWNER), "motel_spawner.gd ha d'existir")


func test_motel_map_matches_the_scene() -> void:
	assert_eq(MapScreen.map_id_for_scene("res://scenes/motel.tscn"), "motel")
	var rooms := MapScreen.rooms_in_map("motel")
	assert_eq(rooms.size(), 16, "El motel ha de tenir vuit sales per planta")
	assert_eq(MapScreen.rooms_for_map("motel", 0).size(), 8,
		"La planta baixa ha de tenir recepció, passadís i sis habitacions")
	assert_eq(MapScreen.rooms_for_map("motel", 1).size(), 8,
		"La planta alta ha de tenir replà, passadís i sis habitacions")
	var names: Array = []
	for r in rooms:
		names.append(String(r.name))
	for expected in [
		"Recepció", "Passadís", "Habitació 1", "Habitació 2",
		"Habitació 3 (Jonatan)", "Habitació 4", "Habitació 5", "Habitació 6",
		"Replà de l'escala", "Passadís (planta alta)", "Habitació 7",
		"Habitació 8", "Habitació 9", "Habitació 10", "Habitació 11",
		"Habitació 12",
	]:
		assert_true(names.has(expected), "Falta la sala '%s' al mapa del motel" % expected)
	var floors := MapScreen.floor_names_for_map("motel")
	assert_eq(floors.size(), 2, "El motel ha de tenir dues plantes al mapa")
	assert_eq(MapScreen.stairs_for_map("motel", 0).size(), 1, "Falta l'escala de baix")
	assert_eq(MapScreen.stairs_for_map("motel", 1).size(), 1, "Falta l'escala de dalt")
	assert_eq(MapScreen.floor_for_map_y("motel", 4.6), 1,
		"Els 4,6 m de la planta alta han de correspondre a la planta 1")
	var bounds := MapScreen.bounds_for_map("motel")
	assert_eq(float(bounds.x0), -18.0)
	assert_eq(float(bounds.x1), 15.0)
	assert_eq(float(bounds.z0), -14.0)
	assert_eq(float(bounds.z1), 14.0)


func test_motel_world_has_reception_corridor_and_six_rooms() -> void:
	var layout = load(MOTEL_LAYOUT)
	assert_true(layout != null, "El plànol del motel s'ha de poder carregar")
	var constants: Dictionary = layout.get_script_constant_map()
	var rooms: Array = constants.get("ROOMS", [])
	assert_eq(rooms.size(), 6, "Hi ha d'haver sis habitacions a la planta baixa")
	for raw in rooms:
		var room: Dictionary = raw as Dictionary
		assert_true(room.has("num") and room.has("x0") and room.has("x1") and room.has("side"))
		assert_true(int(room["num"]) >= 1 and int(room["num"]) <= 6)
		assert_true(float(room["x0"]) < float(room["x1"]))
	var upper_rooms: Array = constants.get("UPPER_ROOMS", [])
	assert_eq(upper_rooms.size(), 6, "Hi ha d'haver sis habitacions a la planta alta")
	for raw in upper_rooms:
		var room: Dictionary = raw as Dictionary
		assert_true(room.has("num") and room.has("x0") and room.has("x1") and room.has("side"))
		assert_true(int(room["num"]) >= 7 and int(room["num"]) <= 12)
	assert_true(absf(float(constants.get("UPPER_FLOOR_Y", 0.0)) - 4.4) < 0.01,
		"La planta alta ha d'arrencar a 4,4 m")
	assert_true(int(constants.get("STAIR_STEPS", 0)) >= 10,
		"L'escala interior ha de tenir graons suficients")
	var world_text := _read_text(MOTEL_WORLD)
	assert_contains(world_text, "_build_shell", "Falten les parets i l'estructura")
	assert_contains(world_text, "MotelProps", "El món ha d'orquestrar el mòdul de mobiliari")
	assert_contains(world_text, "MotelRoomProps", "El món ha d'orquestrar el mòdul de les habitacions")
	assert_contains(world_text, "MotelUpperFloor", "El món ha d'orquestrar la planta alta")
	assert_contains(world_text, "UPPER_ROOMS", "El món ha de construir les habitacions de dalt")
	var props_text := _read_text(MOTEL_PROPS)
	assert_contains(props_text, "build_reception", "Falta la construcció de la recepció")
	assert_contains(props_text, "build_corridor", "Falta el passadís")
	assert_contains(props_text, "build_upper_landing", "Falta el replà de la planta alta")
	assert_contains(props_text, "RECEPCIÓN", "Falta el rètol de la recepció")
	assert_contains(props_text, "lock_flag = &\"motel_encarrec_acceptat\"",
		"L'habitació 3 ha d'estar tancada fins a acceptar l'encàrrec")
	assert_contains(props_text, "res://scenes/raso.tscn", "La porta ha de tornar a El Raso")
	assert_contains(props_text, "raso_entry_from_motel", "Falta el flag de tornada a El Raso")
	assert_contains(props_text, "raso_from_motel_upper", "Falta la porta del balcó de la planta alta")
	var room_text := _read_text(MOTEL_ROOM_PROPS)
	assert_contains(room_text, "build_room", "Falten les habitacions")
	assert_contains(room_text, "HabitacioJonatanDetalls", "Falten els detalls de l'habitació d'en Jonatan")
	var upper_text := _read_text("res://scripts/motel_upper_floor.gd")
	assert_contains(upper_text, "EscalaPlantaAlta", "Falta l'escala interior cap a la planta alta")
	assert_contains(upper_text, "_build_west_windows", "Falten les finestres interiors de la façana oest")


func test_motel_spawner_creates_elias_jonatan_and_maria() -> void:
	var script = load(MOTEL_SPAWNER)
	assert_true(script != null, "El spawner del motel s'ha de poder carregar")
	var text := _read_text(MOTEL_SPAWNER)
	assert_contains(text, "Elías", "Falta l'Elías")
	assert_contains(text, "Jonatan", "Falta en Jonatan")
	assert_contains(text, "María", "Falta la María")
	assert_contains(text, "prepare_knife", "Falta el canvi al ganivet de la traïció")
	assert_contains(text, "elias.panic_immune = true",
		"L'Elías no ha de fugir al pànic: és qui paga la recompensa")
	assert_contains(text, "MARIA_HOSTAGE_LINE", "Falta la frase d'ostatge de la María")
	assert_contains(text, "MARIA_FREED_LINE", "Falta la frase de lliure de la María")
	for model_id in ["elias", "jonatan", "maria"]:
		assert_true(NPC.MODELS.has(model_id), "Falta el model '%s' a NPC.MODELS" % model_id)
		var path := String(NPC.MODELS[model_id])
		assert_true(ResourceLoader.exists(path), "El model %s no es pot carregar" % path)


func test_motel_dialogues_are_valid_and_offer_four_solutions() -> void:
	for path in [ELIAS_DIALOGUE, JONATAN_DIALOGUE, MARIA_DIALOGUE]:
		assert_true(FileAccess.file_exists(path), "Falta el diàleg %s" % path)
		_validate_dialogue(path)

	var elias := _parse_json(ELIAS_DIALOGUE)
	assert_eq(String(elias.get("npc_id", "")), "elias")
	var elias_text := _read_text(ELIAS_DIALOGUE)
	assert_contains(elias_text, "motel_encarrec_acceptat", "L'Elías ha de donar l'encàrrec")
	assert_contains(elias_text, "\"start_quest\": \"rescat_motel\"", "L'Elías ha d'iniciar la missió")
	assert_contains(elias_text, "motel_pagat", "L'Elías ha de criticar el pagament")
	assert_contains(elias_text, "motel_executat", "L'Elías ha d'elogiar la traïció")
	assert_contains(elias_text, "covard", "L'Elías ha de dir que pagar és de covards")

	var jonatan := _parse_json(JONATAN_DIALOGUE)
	assert_eq(String(jonatan.get("npc_id", "")), "jonatan")
	var jonatan_text := _read_text(JONATAN_DIALOGUE)
	assert_contains(jonatan_text, "\"action\": \"combat\"", "Hi ha d'haver l'opció de matar-lo")
	assert_contains(jonatan_text, "\"spend_vaines\": 120", "S'ha de poder pagar el rescat")
	assert_contains(jonatan_text, "\"vaines\": 120", "El pagament ha de comprovar els diners")
	assert_contains(jonatan_text, "motel_traicio_fallida", "Falta la traïció fallida del ganivet")
	assert_contains(jonatan_text, "motel_executat", "Falta la traïció bona (desarmar i matar)")
	assert_contains(jonatan_text, "AH! AH! AH!", "El to d'en Jonatan ha de ser erràtic")


func test_motel_quest_rewards_thirty_vaines_and_tiza() -> void:
	assert_true(FileAccess.file_exists(MOTEL_QUEST), "Falta la missió del motel")
	var quest := _parse_json(MOTEL_QUEST)
	assert_eq(String(quest.get("id", "")), "rescat_motel")
	assert_false(bool(quest.get("auto_start", true)), "La missió no s'ha d'auto-iniciar")
	var objectives: Array = quest.get("objectives", [])
	assert_true(objectives.size() >= 2, "La missió ha de tenir objectius")
	var rewards: Dictionary = quest.get("rewards", {})
	assert_eq(int(rewards.get("vaines", 0)), 30, "La recompensa ha de ser de 30 vaines")
	assert_eq(String(quest.get("reward_giver", "")), "elias",
		"La recompensa l'ha de pagar l'Elías en el diàleg")
	assert_eq(String(quest.get("reward_giver_name", "")), "Elías")
	var items: Array = rewards.get("items", [])
	assert_true(items.size() == 1, "Hi ha d'haver una recompensa d'objecte")
	if items.size() == 1:
		assert_eq(String(items[0].get("id", "")), "tiza")
		assert_eq(int(items[0].get("count", 0)), 1)
	var tiza := ItemDB.by_id(&"tiza")
	assert_true(tiza != null, "L'objecte Tiza ha d'existir a ItemDB")
	if tiza != null:
		assert_eq(tiza.display_name, "Dosi de Tiza")
		assert_true(tiza.icon != null, "La Tiza ha de tenir icona")


func test_dialogue_supports_vaines_condition_and_spend() -> void:
	var gs: GameState = load("res://scripts/game_state.gd").new()
	gs.stats = CharacterStats.new()
	gs.health = Health.new()
	gs.health.setup(gs.stats)
	gs.inventory = Inventory.new()
	gs.inventory.max_weight = gs.carry_capacity()
	gs.add_vaines(130)
	track(gs)
	var dm: DialogueManager = load("res://scripts/dialogue_manager.gd").new()
	dm.game_state = gs
	track(dm)
	assert_true(dm._eval_condition({"vaines": 120}), "Amb 130 vaines s'ha de poder pagar 120")
	assert_false(dm._eval_condition({"vaines": 200}), "Amb 130 vaines no se'n poden pagar 200")
	dm._apply_effects([{"spend_vaines": 120}])
	assert_eq(gs.inventory.vaines, 10, "L'efecte spend_vaines ha de descomptar el saldo")


func _make_dialogue_rig() -> Dictionary:
	var gs: GameState = load("res://scripts/game_state.gd").new()
	gs.stats = CharacterStats.new()
	gs.health = Health.new()
	gs.health.setup(gs.stats)
	gs.inventory = Inventory.new()
	gs.inventory.max_weight = gs.carry_capacity()
	track(gs)
	var dm: DialogueManager = load("res://scripts/dialogue_manager.gd").new()
	dm.game_state = gs
	track(dm)
	var qm: QuestManager = load("res://scripts/quest_manager.gd").new()
	qm.game_state = gs
	qm.dialogue_manager = dm
	dm.quest_manager = qm
	qm.register_quest(_parse_json(MOTEL_QUEST))
	qm._connect_events()
	track(qm)
	return {"gs": gs, "dm": dm, "qm": qm}


func _advance_to_choices(dm: DialogueManager) -> void:
	var guard := 0
	while dm.has_pending_paragraphs() and guard < 20:
		dm.advance()
		guard += 1


func _find_choice(dm: DialogueManager, label: String) -> Dictionary:
	_advance_to_choices(dm)
	for choice in dm.get_available_choices():
		if choice is Dictionary and String(choice.get("label", "")) == label:
			return choice as Dictionary
	return {}


func _choose(dm: DialogueManager, label: String) -> bool:
	var choices := dm.get_available_choices()
	_advance_to_choices(dm)
	choices = dm.get_available_choices()
	for i in range(choices.size()):
		if String((choices[i] as Dictionary).get("label", "")) == label:
			dm.select_choice(i)
			return true
	return false


func _prepare_accepted_quest(rig: Dictionary) -> void:
	var dm: DialogueManager = rig["dm"]
	var qm: QuestManager = rig["qm"]
	dm.set_flag("motel_encarrec_acceptat", true)
	qm.start_quest(&"rescat_motel")
	assert_true(qm.is_active(&"rescat_motel"))


func test_jonatan_payment_branch_spends_and_completes_quest() -> void:
	var rig := _make_dialogue_rig()
	var gs: GameState = rig["gs"]
	var dm: DialogueManager = rig["dm"]
	var qm: QuestManager = rig["qm"]
	gs.add_vaines(130)
	_prepare_accepted_quest(rig)
	assert_true(dm.start_dialogue(&"jonatan", "Jonatan"))
	assert_true(_choose(dm, "Quant vols pel rescat?"), "Hi ha d'haver l'opció de preguntar el preu")
	assert_true(_choose(dm, "Té, aquí tens les cent vint vaines."), "S'ha de poder pagar el rescat")
	assert_eq(dm.current_node_id, "paga_acceptada")
	assert_eq(gs.inventory.vaines, 10, "Paga 120; la recompensa encara no s'ha cobrat")
	assert_true(bool(dm.get_flag("motel_pagat", false)))
	assert_true(bool(dm.get_flag("motel_resolt", false)))
	assert_true(qm.is_completed(&"rescat_motel"), "Pagant el rescat la missió es completa")
	assert_true(qm.has_pending_reward(&"rescat_motel"),
		"La recompensa ha de quedar pendent fins que la doni l'Elías")
	assert_false(gs.has_item(&"tiza", 1), "La Tiza no pot aparèixer a l'inventari en completar")

	# En Jonatan ja no paga res: cal anar a la recepció i parlar amb l'Elías.
	assert_true(dm.start_dialogue(&"elias", "Elías"))
	assert_eq(dm.current_node_id, "critica_pagat")
	assert_eq(gs.inventory.vaines, 40, "L'Elías dona les 30 vaines en el diàleg")
	assert_true(gs.has_item(&"tiza", 1), "L'Elías dona la Tiza en el diàleg")
	assert_false(qm.has_pending_reward(&"rescat_motel"), "La recompensa ja s'ha cobrat")

	# Tornar-hi no ha de tornar a pagar.
	assert_true(dm.start_dialogue(&"elias", "Elías"))
	assert_eq(dm.current_node_id, "recompensa_rebuda")
	assert_eq(gs.inventory.vaines, 40, "La recompensa no es pot cobrar dues vegades")


func test_jonatan_disarm_and_betray_branch_is_the_praised_one() -> void:
	var rig := _make_dialogue_rig()
	var gs: GameState = rig["gs"]
	var dm: DialogueManager = rig["dm"]
	var qm: QuestManager = rig["qm"]
	_prepare_accepted_quest(rig)
	assert_true(dm.start_dialogue(&"jonatan", "Jonatan"))
	assert_true(_choose(dm, "Dona'm l'arma."), "Hi ha d'haver l'opció de demanar l'arma")
	assert_eq(dm.current_node_id, "arma")
	assert_true(_choose(dm, "Agafar-la i disparar-li."), "S'ha de poder trair en Jonatan")
	assert_eq(dm.current_node_id, "execucio")
	assert_true(bool(dm.get_flag("motel_executat", false)))
	assert_true(bool(dm.get_flag("motel_resolt", false)))
	assert_true(qm.is_completed(&"rescat_motel"))
	assert_eq(gs.inventory.vaines, 0, "La recompensa encara no s'ha cobrat")
	assert_true(qm.has_pending_reward(&"rescat_motel"))

	assert_true(dm.start_dialogue(&"elias", "Elías"))
	assert_eq(dm.current_node_id, "lloanca_traicio")
	assert_eq(gs.inventory.vaines, 30, "La recompensa és de 30 vaines, donades per l'Elías")
	assert_true(gs.has_item(&"tiza", 1))
	assert_false(qm.has_pending_reward(&"rescat_motel"))


func test_player_attack_can_hit_neutral_npcs_to_provoke_them() -> void:
	# El raycast del jugador ha d'encertar també la capa 1 (NPCs neutrals); si
	# només mira la capa 2, atacar en Jonatan no li fa res i es queda quiet.
	var text := _read_text("res://scripts/player.gd")
	assert_contains(text, "PhysicsRayQueryParameters3D.create(from, to, 1 | 2)",
		"L'atac ha d'encertar NPCs neutrals i enemics")


## Atacar en Jonatan no ha de fer amagar l'Elías darrere el taulell (quedaria
## sense prompt ni diàleg i no es podria cobrar la recompensa). La María, que
## sí que pot entrar al pànic durant el combat, ha de quedar disponible en
## alliberar-la.
func test_attacking_jonatan_does_not_hide_elias() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	NpcPanic.reset()
	var ps := load(MOTEL_SCENE) as PackedScene
	assert_true(ps != null, "No es pot carregar %s" % MOTEL_SCENE)
	if ps == null:
		return
	var inst := ps.instantiate()
	tree.root.add_child(inst)
	track(inst)
	var spawner := inst.get_node_or_null("NPCs")
	assert_true(spawner != null, "Falta el node NPCs")
	if spawner == null:
		return
	var elias := spawner.get("elias") as NPC
	var jonatan := spawner.get("jonatan") as NPC
	var maria := spawner.get("maria") as NPC
	assert_true(elias != null and jonatan != null and maria != null,
		"Han d'existir l'Elías, en Jonatan i la María")
	if elias == null or jonatan == null or maria == null:
		return
	var player := tree.get_first_node_in_group("player") as Node3D
	if player != null:
		player.global_position = jonatan.global_position + Vector3(0, 0, 1.5)

	jonatan.take_damage(Attribute.VIOLENCIA, 10.0)

	assert_false(elias.is_fleeing(),
		"L'Elías no ha de fugir quan s'ataca en Jonatan: ha de poder cobrar")
	assert_true(maria.is_fleeing(),
		"La María sí que pot espantar-se durant el combat")
	inst.call("_free_maria")
	assert_false(maria.is_fleeing(),
		"La María alliberada ha de sortir del pànic per poder-hi parlar")
	assert_false(maria.is_hiding(),
		"La María alliberada no ha de quedar amagada")
	assert_eq(maria.proximity_line, "Gràcies... Ja puc tornar a la barra.",
		"La María alliberada no pot demanar que no es provoqui en Jonatan")
	NpcPanic.reset()


## En tornar a entrar al Motel amb la María ja alliberada (i en Jonatan mort o
## marxat), la seva frase de proximitat ha de ser la de lliure, no la d'ostatge.
func test_reentering_motel_with_freed_maria_uses_freed_line() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var dm: DialogueManager = tree.root.get_node_or_null("DialogueManager") as DialogueManager
	if dm == null:
		skip("No hi ha DialogueManager")
		return
	var prev_alliberada: Variant = dm.get_flag("motel_maria_alliberada", false)
	var prev_jonatan: Variant = dm.get_flag("motel_jonatan_mort", false)
	dm.set_flag("motel_maria_alliberada", true)
	dm.set_flag("motel_jonatan_mort", true)
	NpcPanic.reset()
	var ps := load(MOTEL_SCENE) as PackedScene
	assert_true(ps != null, "No es pot carregar %s" % MOTEL_SCENE)
	if ps == null:
		dm.set_flag("motel_maria_alliberada", prev_alliberada)
		dm.set_flag("motel_jonatan_mort", prev_jonatan)
		return
	var inst := ps.instantiate()
	tree.root.add_child(inst)
	track(inst)
	var spawner := inst.get_node_or_null("NPCs")
	var maria: NPC = null
	var jonatan: NPC = null
	if spawner != null:
		maria = spawner.get("maria") as NPC
		jonatan = spawner.get("jonatan") as NPC
	assert_true(maria != null, "La María ha d'existir en tornar al Motel")
	assert_true(jonatan == null, "En Jonatan mort no ha de tornar a aparèixer")
	if maria != null:
		assert_eq(maria.proximity_line, "Gràcies... Ja puc tornar a la barra.",
			"En reentrar amb la María alliberada ha de dir la frase de lliure")
		assert_false(maria.proximity_line.contains("provoquis"),
			"No ha de repetir la frase d'ostatge quan en Jonatan ja no hi és")
	dm.set_flag("motel_maria_alliberada", prev_alliberada)
	dm.set_flag("motel_jonatan_mort", prev_jonatan)
	NpcPanic.reset()


func test_motel_trim_skips_the_door_openings() -> void:
	# L'arrambador i les motllures van dins del model de cada planta: es mira que
	# cap triangle no tapi el pas de les portes, ni al model ni a les col·lisions.
	var gaps: Array = MotelShell.door_gaps()
	assert_eq(gaps.size(), 3, "El passadís té tres portes per banda")
	for alias in ["motel_inside_a", "motel_inside_b"]:
		var model := RasoAssets.make(alias)
		var blocked := 0
		for raw in model.find_children("*", "MeshInstance3D", true, false):
			var faces := (raw as MeshInstance3D).mesh.get_faces()
			for i in range(0, faces.size(), 3):
				var c := (faces[i] + faces[i + 1] + faces[i + 2]) / 3.0
				if absf(absf(c.z) - MotelLayout.CORRIDOR_Z) > 0.12 or c.y < 0.03 or c.y > 2.0:
					continue
				for gap: Vector2 in gaps:
					if c.x > gap.x + 0.06 and c.x < gap.y - 0.06:
						blocked += 1
		assert_eq(blocked, 0, "%s no pot tapar cap porta del passadís" % alias)
		model.free()
	for seg in MeshFactory.segments_outside(MotelLayout.CORRIDOR_X0, MotelLayout.CORRIDOR_X1, gaps):
		for gap: Vector2 in gaps:
			assert_false(seg.x < gap.y and seg.y > gap.x, "Cap tram de paret pot trepitjar una porta")


func test_motel_corridor_lights_do_not_overlap_signs() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var ps := load(MOTEL_SCENE) as PackedScene
	assert_true(ps != null, "No es pot carregar %s" % MOTEL_SCENE)
	if ps == null:
		return
	var inst := ps.instantiate()
	tree.root.add_child(inst)
	track(inst)
	var signs: Array = []
	var sconces: Array = []
	for node in _descendants(inst):
		if node is MeshInstance3D and node.has_meta(&"sign_text"):
			var face := node as MeshInstance3D
			var ft := String(face.get_meta(&"sign_text"))
			if ft.begins_with("HABITACIÓN"):
				signs.append([_node_aabb(face.get_parent() as Node3D), ft])
		elif node is Label3D:
			var label := node as Label3D
			if label.billboard == BaseMaterial3D.BILLBOARD_DISABLED \
					and label.text.begins_with("HABITACIÓN"):
				var parent := label.get_parent() as Node3D
				signs.append([_node_aabb(parent), label.text])
		elif node is Node3D and String(node.name).begins_with("Hero_RB_MotelWallSconce"):
			sconces.append([_node_aabb(node), String(node.get_path())])
	assert_gt(signs.size(), 10, "Hi ha d'haver rètols d'habitacions a les dues plantes")
	assert_gt(sconces.size(), 8, "Hi ha d'haver aplics de paret als passadissos")
	for s in signs:
		for l in sconces:
			var inter: AABB = (s[0] as AABB).intersection(l[0] as AABB)
			if inter.size.x >= 0.01 and inter.size.y >= 0.01 and inter.size.z >= 0.01:
				assert_true(false, "L'aplic %s trepitja el rètol '%s'" % [l[1], s[1]])


func _descendants(node: Node) -> Array:
	var out: Array = [node]
	for child in node.get_children():
		out.append_array(_descendants(child))
	return out


func _node_aabb(node: Node3D) -> AABB:
	var out := AABB()
	var any := false
	for n in node.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		var box: AABB = mi.global_transform * mi.get_aabb()
		out = box if not any else out.merge(box)
		any = true
	return out


func test_jonatan_direct_attack_and_knife_trap_are_combat_actions() -> void:
	# Opció 1: atacar-lo directament.
	var rig := _make_dialogue_rig()
	var dm: DialogueManager = rig["dm"]
	_prepare_accepted_quest(rig)
	assert_true(dm.start_dialogue(&"jonatan", "Jonatan"))
	assert_true(_choose(dm, "N'hi ha prou. Et mataré."))
	var attack := _find_choice(dm, "Això s'ha acabat.")
	assert_false(attack.is_empty(), "Falta l'opció de començar el combat")
	assert_eq(String(attack.get("action", "")), "combat")

	# Opció 3: prometre diners per l'arma i caure a la trampa del ganivet.
	var rig3 := _make_dialogue_rig()
	var dm3: DialogueManager = rig3["dm"]
	_prepare_accepted_quest(rig3)
	assert_true(dm3.start_dialogue(&"jonatan", "Jonatan"))
	assert_true(_choose(dm3, "Et proposo un tracte."))
	assert_true(_choose(dm3, "Dona'm l'arma i jo li porto els diners a l'Elías."))
	var knife := _find_choice(dm3, "Agafar l'arma.")
	assert_false(knife.is_empty(), "Falta l'opció d'agafar l'arma de la trampa")
	assert_eq(String(knife.get("action", "")), "combat")
	var effects: Array = knife.get("effects", [])
	var sets_knife_flag := false
	for eff in effects:
		if eff is Dictionary and String(eff.get("flag", "")) == "motel_traicio_fallida":
			sets_knife_flag = true
	assert_true(sets_knife_flag, "La trampa ha de marcar el flag del ganivet")


func test_raso_motel_door_enters_the_interior() -> void:
	var text := _read_text("res://scripts/raso_world.gd")
	assert_contains(text, "res://scenes/motel.tscn", "La porta del motel ha de carregar l'interior")
	assert_contains(text, "motel_entry_from_raso", "Falta el flag d'entrada al motel")
	assert_contains(text, "\"Entrar al motel [E]\"", "Falta el prompt de la porta")
	assert_contains(text, "motel_upper_from_raso", "Falta l'accés ràpid a la planta alta")
	assert_contains(text, "PortaMotelPlantaAlta", "Falta la porta única de la planta alta")
	assert_contains(text, "MOTEL_BALCONY_TOP_Y", "El balcó ha de ser transitable fins a la porta")
	assert_true(SceneTransitions.arrival(&"motel_upper_from_raso").size() > 0,
		"L'arribada a la planta alta ha d'estar registrada")
	var upper_arrival := SceneTransitions.arrival(&"motel_upper_from_raso")
	assert_true(float(upper_arrival.get("position", Vector3.ZERO).y) > 4.0,
		"L'accés ràpid ha de deixar el jugador a la planta alta")
	var balcony_exit := SceneTransitions.arrival(&"raso_from_motel_upper")
	assert_true(float(balcony_exit.get("position", Vector3.ZERO).y) > 4.0,
		"La sortida al balcó ha de deixar el jugador sobre la llosa del balcó")
	assert_contains(_read_text("res://scripts/raso_scene.gd"), "raso_from_motel_upper",
		"raso_scene ha de no baixar al terra la tornada del balcó")
	assert_contains(_read_text("res://scripts/motel_scene.gd"), "SceneTransitions",
		"motel_scene ha d'aplicar l'arribada a la planta alta")
	assert_contains(_read_text("res://assets/models/raso_brutalist_source/pilot_buildings.py"),
		"door_x, up_x = 2.0, 9.0",
		"El bloc exterior ha de conservar una sola porta a la planta alta")


func test_motel_upper_floor_guidance_points_to_stairs() -> void:
	var waypoint := {"map": "motel", "floor": 0, "x": -12.0, "z": 0.0, "label": "Recepció"}
	var step := QuestWaypoints.guidance_for(waypoint, "motel", 1, -12.2, -12.5)
	assert_eq(String(step.get("kind", "")), "stairs",
		"Des de la planta alta cal baixar per l'escala interior")
	assert_eq(String(step.get("label", "")), "Escala ↓",
		"La guia ha d'assenyalar l'escala cap avall")
	var from_raso := QuestWaypoints.guidance_for(
		{"map": "motel", "floor": 1, "x": 11.5, "z": 8.5, "label": "Habitació 9"},
		"raso", 0, 45.0, 20.0)
	assert_eq(String(from_raso.get("map", "")), "raso",
		"Des de El Raso cal un portal del mateix mapa")
	assert_eq(String(from_raso.get("kind", "")), "portal",
		"Des de fora cal indicar un portal del motel")


func test_motel_scene_builds_the_upper_floor_and_balcony_door() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	for path in ["res://scenes/motel.tscn", "res://scenes/raso.tscn"]:
		var ps := load(path) as PackedScene
		assert_true(ps != null, "No es pot carregar %s" % path)
		if ps == null:
			continue
		var inst := ps.instantiate()
		tree.root.add_child(inst)
		track(inst)
		if path.contains("motel"):
			assert_true(inst.get_node_or_null("World/PlantaAlta") != null,
				"Falta la planta alta dins del món del motel")
			assert_true(inst.get_node_or_null("World/PlantaAlta/EscalaPlantaAlta") != null,
				"Falta l'escala interior de la planta alta")
			assert_gt(_count_named(inst, "Hero_RB_MotelRadiator"), 11,
				"Les dotze habitacions (baixa i alta) han de tenir radiador")
			assert_gt(_count_named(inst, "Hero_RB_MotelWindow"), 17,
				"Les habitacions i la facana oest han de mostrar finestres")
			var upper_door := _find_node_named(inst, "PortaBalcoPlantaAlta")
			assert_true(upper_door != null, "Falta la porta única del balcó a la planta alta")
		else:
			assert_true(_find_node_named(inst, "PortaMotelPlantaAlta") != null,
				"Falta la porta funcional de la planta alta a l'exterior")


func _count_named(node: Node, target: String) -> int:
	var total := 0
	if String(node.name) == target:
		var parent := node.get_parent()
		if parent == null or String(parent.name) != target:
			total += 1
	for child in node.get_children():
		total += _count_named(child, target)
	return total


func _find_node_named(node: Node, target: String) -> Node:
	if String(node.name) == target:
		return node
	for child in node.get_children():
		var found := _find_node_named(child, target)
		if found != null:
			return found
	return null
