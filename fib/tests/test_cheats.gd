@tool
extends McpTestSuite
## Tests del menú de trampes (F1): estat persistent a `GameState`,
## invencibilitat, super velocitat, invisibilitat, curació, XP, Vaines i
## obtenció d'objectes sense límit de pes.

const GAME_STATE_SCRIPT := "res://scripts/game_state.gd"
const PLAYER_SCRIPT := "res://scripts/player.gd"
const ENEMY_SCRIPT := "res://scripts/enemy.gd"
const NPC_SCRIPT := "res://scripts/npc.gd"
const HUD_SCRIPT := "res://scripts/hud.gd"
const CHEAT_MENU_SCRIPT := "res://scripts/cheat_menu.gd"
const PDATA := preload("res://scripts/provincial_map_data.gd")


func suite_name() -> String:
	return "cheats"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


## Estat mínim de GameState per provar les trampes sense muntar l'escena.
func _make_state() -> GameState:
	var gs: GameState = load(GAME_STATE_SCRIPT).new()
	gs.stats = CharacterStats.new()
	gs.health = Health.new()
	gs.health.setup(gs.stats)
	gs.inventory = Inventory.new()
	gs.inventory.max_weight = gs.carry_capacity()
	track(gs)
	return gs


## Les tres trampes viuen a GameState i una partida nova les desactiva.
func test_cheat_flags_live_in_game_state_and_reset() -> void:
	var text := _read_text(GAME_STATE_SCRIPT)
	assert_contains(text, "var cheat_invincible", "Falta l'estat d'invencibilitat")
	assert_contains(text, "var cheat_super_speed", "Falta l'estat de super velocitat")
	assert_contains(text, "var cheat_invisible", "Falta l'estat d'invisibilitat")
	assert_contains(text, "var cheat_noclip", "Falta l'estat del no clip")
	assert_contains(text, "var cheat_pass_speech_checks",
		"Falta l'estat dels speech checks")
	assert_contains(text, "var cheat_free_build", "Falta l'estat de la construcció gratuïta")
	assert_contains(text, "var cheat_free_travel", "Falta l'estat del viatge lliure")

	var gs := _make_state()
	gs.cheat_invincible = true
	gs.cheat_super_speed = true
	gs.cheat_invisible = true
	gs.cheat_noclip = true
	gs.cheat_pass_speech_checks = true
	gs.cheat_free_build = true
	gs.cheat_free_travel = true
	gs._reset_character_state()
	assert_false(gs.cheat_invincible, "Un personatge nou no pot ser invencible")
	assert_false(gs.cheat_super_speed, "Un personatge nou no pot córrer amb trampes")
	assert_false(gs.cheat_invisible, "Un personatge nou no pot ser invisible")
	assert_false(gs.cheat_noclip, "Un personatge nou no pot volar amb no clip")
	assert_false(gs.cheat_pass_speech_checks,
		"Un personatge nou no pot superar tots els speech checks")
	assert_false(gs.cheat_free_build, "Un personatge nou no pot construir gratis")
	assert_false(gs.cheat_free_travel, "Un personatge nou no pot viatjar gratis")


## La invencibilitat descarta completament el mal; en desactivar-la, el mal
## torna a aplicar-se normalment.
func test_invincibility_blocks_all_damage() -> void:
	var gs := _make_state()
	gs.health.revive(1.0)
	gs.cheat_invincible = true
	var hp_before := gs.health.current_hp()

	var lead := gs.take_damage(Attribute.PLOM, 500.0)
	var melee := gs.take_damage(Attribute.VIOLENCIA, 500.0)
	assert_eq(lead, 0.0, "Invencible: el mal de Plom ha de ser 0")
	assert_eq(melee, 0.0, "Invencible: el mal cos a cos ha de ser 0")
	assert_true(absf(gs.health.current_hp() - hp_before) < 0.001,
		"Invencible: els PV no poden baixar")

	gs.cheat_invincible = false
	var applied := gs.take_damage(Attribute.PLOM, 50.0)
	assert_gt(applied, 0.0, "Sense invencibilitat el mal ha de tornar")
	assert_true(gs.health.current_hp() < hp_before, "Els PV han de baixar")


## El jugador fa servir la super velocitat i la invisibilitat des dels sistemes
## existents (moviment, enemics i NPCs), sense duplicar estat per escena.
func test_speed_and_invisibility_hooks() -> void:
	var player_text := _read_text(PLAYER_SCRIPT)
	assert_contains(player_text, "CHEAT_SUPER_SPEED",
		"La super velocitat ha de ser una constant de balanç")
	assert_contains(player_text, "GameState.cheat_super_speed",
		"El jugador ha de consultar la trampa de velocitat")
	assert_contains(player_text, "CHEAT_NOCLIP_SPEED",
		"El no clip ha de tenir una velocitat constant de vol")
	assert_contains(player_text, "GameState.cheat_noclip",
		"El jugador ha de consultar la trampa de no clip")

	var enemy_text := _read_text(ENEMY_SCRIPT)
	assert_contains(enemy_text, "cheat_invisible",
		"Els enemics han d'ignorar el jugador invisible")
	var npc_text := _read_text("res://scripts/npc_hostility.gd")
	assert_contains(npc_text, "cheat_invisible",
		"Els NPCs han de perdre el contacte visual amb el jugador invisible")


## No clip en viu: treu la col·lisió per travessar parets, permet pujar volant
## sense gravetat i restaura la màscara en desactivar-lo.
func test_noclip_disables_collisions_and_allows_flying() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var scene := load("res://scenes/player.tscn") as PackedScene
	if scene == null:
		skip("No hi ha l'escena del jugador")
		return
	var saved_noclip := GameState.cheat_noclip
	GameState.cheat_noclip = false
	GameState.clear_modals()
	var player: CharacterBody3D = scene.instantiate() as CharacterBody3D
	tree.root.add_child(player)
	track(player)
	var default_mask := player.collision_mask
	var default_layer := player.collision_layer
	assert_true(default_mask != 0, "El jugador normal ha de col·lidir amb el món")

	GameState.cheat_noclip = true
	player._physics_process(0.1)
	assert_eq(player.collision_mask, 0, "El no clip ha de desactivar les col·lisions")
	assert_eq(player.collision_layer, default_layer,
		"El no clip ha de conservar la capa perquè les àrees el detectin")
	var y_before := player.global_position.y
	Input.action_press("jump")
	player._physics_process(0.5)
	Input.action_release("jump")
	assert_true(player.global_position.y > y_before + 1.0,
		"Amb salt el no clip ha de pujar volant")
	var y_float := player.global_position.y
	player._physics_process(0.5)
	assert_true(absf(player.global_position.y - y_float) < 0.001,
		"Sense gravetat el jugador no ha de caure mentre està quiet")

	GameState.cheat_noclip = false
	player._physics_process(0.016)
	assert_eq(player.collision_mask, default_mask,
		"En desactivar el no clip s'ha de restaurar la màscara de col·lisions")
	GameState.cheat_noclip = saved_noclip


## Agafar el botí de la zona: buida contenidors i cadàvers de l'escena del
## jugador, ignora el límit de pes i no toca els d'una altra zona.
func test_take_zone_loot_empties_only_the_current_zone() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var saved_inventory := GameState.inventory.to_save_data()
	var saved_looted: Dictionary = GameState.looted_items.duplicate(true)
	var saved_first_mission := GameState.first_mission
	var saved_noclip := GameState.cheat_noclip
	GameState.inventory.clear(true)
	GameState.inventory.max_weight = 0.0
	GameState.first_mission = false
	GameState.cheat_noclip = saved_noclip
	GameState.clear_modals()
	GameState.looted_items.erase("cheat_zone_test_a")
	GameState.looted_items.erase("cheat_zone_test_corpse")

	var zone := Node3D.new()
	zone.name = "ZonaProvaBoti"
	tree.root.add_child(zone)
	track(zone)
	var player := Node3D.new()
	player.add_to_group("player")
	zone.add_child(player)
	track(player)

	var container := LootContainer.new()
	container.kind = LootContainer.Kind.CAIXA
	container.hide_visual = true
	container.empty_chance = 0.0
	container.persist_state = true
	container.persistent_id = &"cheat_zone_test_a"
	container.initial_entries = [{"id": &"banda_medicinal", "count": 2}]
	zone.add_child(container)
	track(container)

	var unrolled := LootContainer.new()
	unrolled.kind = LootContainer.Kind.PAPERERA
	unrolled.hide_visual = true
	unrolled.persist_state = false
	unrolled.empty_chance = 0.0
	unrolled.min_items = 1
	unrolled.max_items = 1
	unrolled.count_min = 1
	unrolled.count_max = 1
	unrolled.loot_table = [&"cargols"]
	zone.add_child(unrolled)
	track(unrolled)

	var corpse := CorpseLoot.new()
	corpse.configure("Vianant de prova", [{"id": &"plastic", "count": 4}],
		&"cheat_zone_test_corpse", true)
	zone.add_child(corpse)
	track(corpse)

	var other_zone := Node3D.new()
	other_zone.name = "AltraZona"
	tree.root.add_child(other_zone)
	track(other_zone)
	var other_container := LootContainer.new()
	other_container.kind = LootContainer.Kind.CAIXA
	other_container.hide_visual = true
	other_container.persist_state = false
	other_container.empty_chance = 0.0
	other_container.initial_entries = [{"id": &"plastic", "count": 1}]
	other_zone.add_child(other_container)
	track(other_container)

	var menu = load(CHEAT_MENU_SCRIPT).new()
	tree.root.add_child(menu)
	track(menu)
	menu._on_take_zone_loot()

	assert_true(container.loot_entries().is_empty(), "El contenidor de la zona ha de quedar buit")
	assert_true(container.is_opened(), "El contenidor buidat ha de constar com a obert")
	assert_true(unrolled.loot_entries().is_empty(),
		"Els contenidors sense botí tirat també s'han de buidar")
	assert_true(corpse.loot_entries().is_empty(), "El cadàver de la zona ha de quedar buit")
	assert_eq(other_container.loot_entries().size(), 1,
		"El contenidor d'una altra zona no s'ha de tocar")
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"), 2,
		"Ha d'afegir el botí tot i no tenir pes lliure")
	assert_eq(GameState.inventory.count_of(&"cargols"), 1,
		"Ha d'incloure el botí aleatori dels contenidors nous")
	assert_eq(GameState.inventory.count_of(&"plastic"), 4,
		"Ha d'incloure el botí dels cadàvers")
	assert_contains(menu._status.text, "Botí de la zona",
		"El menú ha d'informar del botí recollit")
	menu._on_take_zone_loot()
	assert_eq(other_container.loot_entries().size(), 1,
		"Repetir l'acció no ha de tocar l'altra zona")

	GameState.inventory.restore_from_save_data(saved_inventory)
	GameState.looted_items.clear()
	for key in saved_looted.keys():
		GameState.looted_items[key] = saved_looted[key]
	GameState.first_mission = saved_first_mission
	GameState.cheat_noclip = saved_noclip


## Comprovació en viu: els enemics i els NPCs consulten el flag de GameState.
func test_invisibility_is_read_by_enemy_and_npc() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var gs := tree.root.get_node_or_null("GameState") as GameState
	if gs == null:
		skip("No hi ha GameState disponible")
		return

	var enemy := Enemy.new()
	tree.root.add_child(enemy)
	track(enemy)
	var npc := NPC.new()
	tree.root.add_child(npc)
	track(npc)

	var previous := gs.cheat_invisible
	gs.cheat_invisible = false
	assert_false(enemy._player_is_invisible(), "Sense trampa l'enemic ha de veure el jugador")
	assert_false(npc._hostility._player_is_invisible(), "Sense trampa l'NPC ha de veure el jugador")
	gs.cheat_invisible = true
	assert_true(enemy._player_is_invisible(), "Amb trampa l'enemic no ha de veure el jugador")
	assert_true(npc._hostility._player_is_invisible(), "Amb trampa l'NPC no ha de veure el jugador")
	gs.cheat_invisible = previous


## La trampa de speech checks supera els requisits d'atribut (als checks i a
## les opcions que només apareixen amb un mínim), però no bypassa flags.
func test_speech_check_cheat_overrides_only_attribute_requirements() -> void:
	var gs := _make_state()
	var dm: DialogueManager = load("res://scripts/dialogue_manager.gd").new()
	dm.game_state = gs
	track(dm)
	dm.current_dialogue = {
		"start_node": "start",
		"nodes": {
			"start": {
				"text": "Prova de persuasió",
				"choices": [
					{
						"label": "Convencer",
						"check": {"attr": "autoritat", "min": 999},
						"next": "ok",
						"next_fail": "fail",
					},
					{
						"label": "Opció d'autoritat",
						"condition": {"attr": "autoritat", "min": 999},
						"next": "ok",
					},
					{
						"label": "Opció de flag",
						"condition": {"flag": "flag_inexistent", "value": true},
						"next": "ok",
					},
				],
			},
			"ok": {"text": "Superat"},
			"fail": {"text": "Fallat"},
		},
	}

	gs.cheat_pass_speech_checks = false
	dm._load_node("start")
	var base_choices := dm.get_available_choices()
	assert_eq(base_choices.size(), 1,
		"Sense la trampa només ha de sortir l'opció sense requisit")
	assert_false(dm.will_pass_check({"attr": "autoritat", "min": 999}),
		"Sense la trampa el check d'atribut no pot passar")
	dm.select_choice(0)
	assert_eq(dm.current_node_id, "fail",
		"Sense la trampa el check d'atribut ha de fallar")

	gs.cheat_pass_speech_checks = true
	assert_true(dm.will_pass_check({"attr": "autoritat", "min": 999}),
		"Amb la trampa el check d'atribut ha de constar com a superat")
	assert_false(dm.will_pass_check({"flag": "flag_inexistent", "value": true}),
		"La trampa no ha de fer passar condicions de flag")
	dm._load_node("start")
	var cheat_choices := dm.get_available_choices()
	assert_eq(cheat_choices.size(), 2,
		"Amb la trampa també ha de sortir l'opció d'atribut")
	var labels: Array = []
	for choice in cheat_choices:
		labels.append(String((choice as Dictionary).get("label", "")))
	assert_false(labels.has("Opció de flag"),
		"La trampa no ha de desbloquejar opcions de flag")
	dm.select_choice(0)
	assert_eq(dm.current_node_id, "ok",
		"Amb la trampa el check d'atribut ha de sortir bé")


## El menú existeix, es construeix amb l'estil compartit i ofereix totes les
## accions demanades, incloent-hi tots els objectes de la base de dades.
func test_cheat_menu_actions_and_item_catalog() -> void:
	var script = load(CHEAT_MENU_SCRIPT)
	assert_true(script != null, "Ha d'existir scripts/cheat_menu.gd")
	# El menú va per pestanyes i cada una pot viure al seu fitxer.
	var text := _read_text(CHEAT_MENU_SCRIPT) + _read_text("res://scripts/cheats/cheat_items.gd") \
		+ _read_text("res://scripts/cheats/cheat_clock.gd")
	assert_contains(text, "MenuStyle", "El menú ha de fer servir l'estil art decó compartit")
	assert_contains(text, "ItemDB.all()", "El menú ha de llistar tots els objectes del joc")
	assert_contains(text, "force_add_item", "Els objectes s'han de poder obtenir sense límit de pes")
	assert_contains(text, "cheat_full_heal", "Cal poder curar-se al màxim")
	assert_contains(text, "gain_xp", "Cal poder obtenir experiència")
	assert_contains(text, "add_vaines", "Cal poder obtenir Vaines")
	assert_contains(text, "advance_hours", "Cal poder avançar el rellotge del món")
	assert_contains(text, "TEMPS DEL MÓN", "El menú ha de tenir un panell de temps")
	assert_contains(text, "+30 MIN", "Cal poder avançar 30 minuts")
	assert_contains(text, "+1 HORA", "Cal poder avançar 1 hora")
	assert_contains(text, "+12 HORES", "Cal poder avançar 12 hores")
	assert_contains(text, "+24 HORES", "Cal poder avançar 24 hores")
	assert_contains(text, "AVANÇAR", "Cal poder avançar una quantitat d'hores a mida")
	assert_contains(text, "Minuts:", "El salt a mida ha de permetre afinar els minuts")
	assert_contains(text, "LineEdit", "Cal poder escriure per cercar objectes")
	assert_contains(text, "OptionButton", "Cal poder filtrar els objectes per categoria")
	assert_contains(text, "_rebuild_item_buttons", "El filtre ha de reconstruir la llista")
	assert_contains(text, "cheat_pass_speech_checks",
		"Cal poder superar tots els speech checks")
	assert_contains(text, "Superar tots els speech checks",
		"El menú ha de mostrar l'interruptor dels speech checks")
	assert_contains(text, "Construcció gratuïta",
		"El menú ha de mostrar l'interruptor de la construcció gratuïta")
	assert_contains(text, "No clip (volar i travessar parets)",
		"El menú ha de mostrar l'interruptor del no clip")
	assert_contains(text, "AGAFAR TOT EL BOTÍ DE LA ZONA",
		"El menú ha de poder buidar el botí de la zona actual")
	assert_contains(text, "_on_take_zone_loot",
		"Cal una acció que agafi el botí de la zona")
	assert_contains(text, "LootTransfer.take_all", "Ha de reutilitzar la transferència de botí")
	assert_contains(text, "set_pressed_no_signal", "Els interruptors s'han de sincronitzar amb l'estat")

	var hud_text := _read_text(HUD_SCRIPT)
	assert_contains(hud_text, "CheatMenuScript.new()", "El HUD ha de crear el menú de trampes")
	assert_contains(hud_text, "KEY_F1", "El menú s'ha d'obrir amb F1")
	assert_contains(hud_text, "F1: trampes", "El recordatori de tecles ha de mencionar F1")


## L'interruptor de construcció gratuïta escriu a `GameState`, se sincronitza en
## obrir el menú i «desactivar totes les trampes» també l'apaga.
func test_free_build_toggle_and_reset() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var before := GameState.cheat_free_build
	var menu: Control = load(CHEAT_MENU_SCRIPT).new()
	tree.root.add_child(menu)
	track(menu)
	menu._on_toggle_free_build(true)
	assert_true(GameState.cheat_free_build, "L'interruptor ha d'activar la construcció gratuïta")
	menu._sync_from_state()
	assert_true(menu._free_build.button_pressed, "L'interruptor ha de reflectir l'estat")
	menu._on_reset_cheats()
	assert_false(GameState.cheat_free_build, "Desactivar les trampes també ha d'apagar la construcció gratuïta")
	assert_false(menu._free_build.button_pressed, "L'interruptor s'ha d'apagar amb la resta")
	GameState.cheat_free_build = before


## F1 és un commutador: obre en prémer-lo, es manté obert en deixar anar la
## tecla i només es tanca en tornar a prémer F1 o amb Esc.
func test_f1_toggles_cheat_menu_and_release_does_not_close_it() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var hud: CanvasLayer = load(HUD_SCRIPT).new()
	tree.root.add_child(hud)
	track(hud)
	var press := InputEventKey.new()
	press.keycode = KEY_F1
	press.pressed = true
	var release := InputEventKey.new()
	release.keycode = KEY_F1
	release.pressed = false

	hud._unhandled_input(press)
	assert_true(hud._cheats.visible, "Prémer F1 ha d'obrir el menú de trampes")
	assert_true(GameState.modal_open, "El menú de trampes obert ha de ser modal")

	hud._unhandled_input(release)
	assert_true(hud._cheats.visible, "Deixar anar F1 no ha de tancar el menú")
	assert_true(GameState.modal_open, "El menú ha de continuar sent modal")

	hud._unhandled_input(press)
	assert_false(hud._cheats.visible, "Tornar a prémer F1 ha de tancar el menú")
	assert_false(GameState.modal_open, "En tancar el menú s'ha d'alliberar el modal")

	hud._unhandled_input(press)
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	hud._cheats._unhandled_input(esc)
	assert_false(hud._cheats.visible, "Esc ha de tancar el menú de trampes")
	assert_false(GameState.modal_open, "Esc no ha de deixar cap modal obert")


## El panell de temps del menú mou de debò el rellotge global de `DayNight`.
func test_cheat_menu_advances_the_clock() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	var clock := tree.root.get_node_or_null("DayNight")
	if clock == null:
		skip("No hi ha l'autoload DayNight")
		return
	var menu = load(CHEAT_MENU_SCRIPT).new()
	tree.root.add_child(menu)
	track(menu)
	clock.day = 1
	clock.set_time(8.0)
	menu._clock._on_advance_time(12.0)
	assert_true(absf(clock.time_of_day - 20.0) < 0.01,
		"El menú ha d'avançar 12 hores del joc")
	assert_eq(clock.day, 1, "Mig dia no ha de canviar de data")
	menu._clock._on_advance_time(24.0)
	assert_eq(clock.day, 2, "24 hores han de passar al dia següent")
	assert_true(absf(clock.time_of_day - 20.0) < 0.01,
		"24 hores han de mantenir l'hora del dia")
	menu._clock._time_hours.value = 0
	menu._clock._time_minutes.value = 45
	menu._clock._on_advance_custom_time()
	assert_true(absf(clock.time_of_day - 20.75) < 0.01,
		"El salt a mida ha de combinar hores i minuts")
	clock.set_time(12.0)


## El cercador i el filtre de categories retallen la llista d'objectes; la
## cerca és tolerant a accents i majúscules i es pot combinar amb la categoria.
func test_cheat_menu_filters_items_by_text_and_category() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	var menu = load(CHEAT_MENU_SCRIPT).new()
	tree.root.add_child(menu)
	track(menu)

	menu._items._search.text = "municio"
	menu._items._on_item_search_changed("municio")
	assert_true(menu._items._filtered_defs.size() > 0,
		"La cerca sense accents ha de trobar «Munició»")
	for def in menu._items._filtered_defs:
		assert_true(menu._items._matches_query(def, "municio"),
			"%s no hauria de passar el filtre" % def.display_name)

	menu._items._search.text = ""
	menu._items._on_item_search_changed("")
	assert_eq(menu._items._filtered_defs.size(), ItemDB.all().size(),
		"Sense filtre han de sortir tots els objectes")

	var ammo_index := 0
	for i in range(menu._items._category_filter.item_count):
		if menu._items._category_filter.get_item_id(i) == int(ItemDef.Category.AMMO):
			ammo_index = i
	menu._items._category_filter.select(ammo_index)
	menu._items._on_item_category_selected(ammo_index)
	assert_true(menu._items._filtered_defs.size() > 0, "Hi ha d'haver municions")
	for def in menu._items._filtered_defs:
		assert_eq(int(def.category), int(ItemDef.Category.AMMO),
			"%s no és de la categoria municions" % def.display_name)

	menu._items._search.text = "plom"
	menu._items._on_item_search_changed("plom")
	assert_true(menu._items._filtered_defs.size() > 0,
		"La munició de Plom ha de passar els dos filtres")
	for def in menu._items._filtered_defs:
		assert_eq(int(def.category), int(ItemDef.Category.AMMO),
			"%s ha de ser munició" % def.display_name)
		assert_true(menu._items._matches_query(def, "plom"),
			"%s ha de coincidir amb «plom»" % def.display_name)


## Qualsevol objecte de `ItemDB` es pot obtenir amb l'inventari ple o amb una
## capacitat de càrrega ridícula.
func test_any_item_can_be_obtained_ignoring_weight() -> void:
	var gs := _make_state()
	gs.inventory.max_weight = 0.0
	for def in ItemDB.all():
		assert_false(gs.add_item(def, 1),
			"%s no hauria de cabre amb pes 0" % def.display_name)
		assert_true(gs.force_add_item(def, 1),
			"%s s'ha de poder obtenir amb trampes" % def.display_name)
		assert_true(gs.has_item(def.id),
			"%s ha d'acabar a l'inventari" % def.display_name)


## La curació de trampes omple la salut i retorna els PV recuperats.
func test_cheat_full_heal() -> void:
	var gs := _make_state()
	gs.health.revive(1.0)
	var max_hp := gs.health.max_hp()
	gs.health.take_damage(Attribute.PLOM, 40.0)
	var missing := max_hp - gs.health.current_hp()
	assert_gt(missing, 0.0, "Cal tenir salut per curar")
	var healed := gs.cheat_full_heal()
	assert_true(absf(healed - missing) < 0.001, "Ha de retornar els PV recuperats")
	assert_true(absf(gs.health.current_hp() - max_hp) < 0.001, "La salut ha de quedar al màxim")


# --- Llocs i viatges ------------------------------------------------------------

func _fresh_game() -> void:
	GameState.start_new_character("Prova trampes", GameState.GENDER_MALE, {})
	GameState.first_mission = false


func test_free_travel_goes_anywhere_and_costs_nothing() -> void:
	_fresh_game()
	assert_false(bool(TravelInfo.describe(&"raso", &"barcelona")["can_go"]), "Sense trampa no s'hi va")
	GameState.cheat_free_travel = true
	var hours := DayNight.total_hours()
	var hp := GameState.health.current_hp()
	for from_id: StringName in [&"", &"raso", &"granada"]:
		for to_id: StringName in PDATA.ORDER:
			if to_id == from_id:
				continue
			assert_true(bool(TravelInfo.describe(from_id, to_id)["can_go"]), "%s > %s" % [from_id, to_id])
			var trip := TravelInfo.trip(from_id, to_id)
			assert_true(bool(trip["ok"]) and ResourceLoader.exists(trip["scene_path"]), "%s > %s" % [from_id, to_id])
			assert_false(SceneTransitions.arrival(GameState.take_pending_arrival()).is_empty(), String(to_id))
	assert_eq(DayNight.total_hours(), hours)
	assert_eq(GameState.health.current_hp(), hp)
	_fresh_game()


func test_every_place_can_be_unlocked_at_once() -> void:
	_fresh_game()
	assert_gt(FreeTravel.discover_all(), 0)
	for id: StringName in PDATA.ORDER:
		assert_true(GameState.is_provincial_location_discovered(id), String(id))
	assert_eq(FreeTravel.discover_all(), 0, "La segona vegada ja hi són tots")
	_fresh_game()


func test_the_menu_can_jump_to_any_scene_but_the_intro() -> void:
	_fresh_game()
	assert_gt(FreeTravel.scenes().size(), 35)
	for def in FreeTravel.scenes():
		assert_ne(FreeTravel.scene_name(def), "", "%s no té nom" % def.id)
		var trip := FreeTravel.to_scene(def.id)
		assert_true(bool(trip["ok"]) and ResourceLoader.exists(trip["scene_path"]), def.id)
		var arrival := GameState.take_pending_arrival()
		assert_true(def.arrivals.is_empty() or not SceneTransitions.arrival(arrival).is_empty(), "%s: arribada" % def.id)
	assert_false(bool(FreeTravel.to_scene("mansion")["ok"]))
	GameState.first_mission = true
	assert_false(bool(FreeTravel.to_scene("raso")["ok"]), "Durant la introducció, no")
	_fresh_game()


func test_travel_block_changes_the_state() -> void:
	_fresh_game()
	var block := CheatTravel.new()
	Engine.get_main_loop().root.add_child(block)
	track(block)
	block._free.button_pressed = true
	assert_true(GameState.cheat_free_travel)
	GameState.cheat_free_travel = false
	block.sync()
	assert_false(block._free.button_pressed)
	assert_eq(block._places.item_count, FreeTravel.scenes().size())
	_fresh_game()
