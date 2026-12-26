@tool
extends McpTestSuite
## Proves de la fase 3 de mapa i missions: registre de waypoints, objectius
## descoberts (show_if/progrés), distància i fletxa d'adreça, marcadors al
## plànol i waypoint visible al HUD.

const QUEST_MANAGER_PATH := "res://scripts/quest_manager.gd"


func suite_name() -> String:
	return "phase3_waypoints"


func setup() -> void:
	GameState.clear_modals()
	GameState.start_new_character("Prova waypoints", GameState.GENDER_MALE, {})
	GameSettings.reset_defaults()


func teardown() -> void:
	GameState.clear_modals()
	QuestManager.reset_quests()
	QuestManager.load_quests()


func _make_local_manager() -> Dictionary:
	var qm: QuestManager = load(QUEST_MANAGER_PATH).new()
	var gs: GameState = load("res://scripts/game_state.gd").new()
	gs.stats = CharacterStats.new()
	gs.health = Health.new()
	gs.health.setup(gs.stats)
	gs.inventory = Inventory.new()
	gs.inventory.max_weight = gs.carry_capacity()
	gs.relations = FactionRelations.new()
	var dm: DialogueManager = load("res://scripts/dialogue_manager.gd").new()
	dm.game_state = gs
	qm.game_state = gs
	qm.dialogue_manager = dm
	qm._connect_events()
	track(qm)
	track(gs)
	track(dm)
	return {"qm": qm, "gs": gs, "dm": dm}


func test_every_waypoint_is_inside_its_map() -> void:
	var count := 0
	for quest_key in QuestWaypoints.WAYPOINTS.keys():
		var objectives: Dictionary = QuestWaypoints.WAYPOINTS[quest_key]
		for objective_id in objectives.keys():
			var wp := QuestWaypoints.for_objective(StringName(String(quest_key)), String(objective_id))
			assert_false(wp.is_empty(), "Waypoint inexistent: %s/%s" % [quest_key, objective_id])
			assert_true(QuestWaypoints.is_inside_map_bounds(wp),
				"El waypoint %s/%s ha de ser dins dels límits del seu mapa" % [quest_key, objective_id])
			assert_ne(String(wp.get("label", "")), "",
				"El waypoint %s/%s ha de tenir etiqueta" % [quest_key, objective_id])
			count += 1
	assert_gt(count, 5, "Hi ha d'haver waypoints per a les missions principals")


func test_pending_waypoints_respect_visibility_and_progress() -> void:
	var rig := _make_local_manager()
	var qm: QuestManager = rig["qm"]
	var dm: DialogueManager = rig["dm"]
	assert_true(qm.load_quest_file("res://quests/motel/rescat_motel.json"))
	assert_true(qm.start_quest(&"rescat_motel"))
	var pending := QuestWaypoints.pending_for(&"rescat_motel", qm)
	assert_eq(pending.size(), 1, "Només el primer objectiu visible ha de tenir waypoint")
	if pending.size() > 0:
		assert_eq(String(pending[0].get("objective_id", "")), "parlar_elias")
		assert_true(bool(pending[0].get("primary", false)), "El primer pendent és el principal")
		assert_eq(String(pending[0].get("label", "")), "Recepció")
	dm.set_flag("motel_encarrec_acceptat", true)
	pending = QuestWaypoints.pending_for(&"rescat_motel", qm)
	assert_eq(pending.size(), 1, "En completar-se el primer objectiu, només queda el segon")
	if pending.size() > 0:
		assert_eq(String(pending[0].get("objective_id", "")), "resoldre")
		assert_eq(String(pending[0].get("label", "")), "Habitació 3")
	dm.set_flag("motel_resolt", true)
	assert_true(qm.is_completed(&"rescat_motel"))
	assert_true(QuestWaypoints.pending_for(&"rescat_motel", qm).is_empty(),
		"Una missió completada no ha de deixar waypoints")


func test_markers_for_map_filter_map_floor_and_discovery() -> void:
	var rig := _make_local_manager()
	var qm: QuestManager = rig["qm"]
	var dm: DialogueManager = rig["dm"]
	assert_true(qm.load_quest_file("res://quests/despertar.json"))
	assert_true(qm.start_quest(&"despertar"))
	var markers := QuestWaypoints.markers_for_map(&"despertar", "ajuntament", 3, qm)
	assert_eq(markers.size(), 1, "El waypoint de l'Alcalde és dins l'Ajuntament, a la planta tercera")
	if markers.size() > 0:
		assert_eq(String(markers[0].get("label", "")), "Alcalde")
		assert_true(absf(float(markers[0].get("x", 0.0)) - 2.0) < 0.01)
	assert_true(QuestWaypoints.markers_for_map(&"despertar", "raso", 0, qm).is_empty(),
		"L'objectiu interior no s'ha de dibuixar com a marcador exterior d'El Raso")
	assert_true(QuestWaypoints.markers_for_map(&"despertar", "ajuntament", 0, qm).is_empty(),
		"No s'ha de dibuixar un marcador d'una altra planta")
	assert_true(QuestWaypoints.markers_for_map(&"despertar", "hospital", 0, qm).is_empty(),
		"No s'ha de dibuixar un marcador de l'Ajuntament al mapa de l'hospital")
	dm.set_flag("parlar_amb_alcalde", true)
	assert_true(QuestWaypoints.markers_for_map(&"despertar", "ajuntament", 3, qm).is_empty(),
		"El waypoint de l'Alcalde ja està resolt")
	var bunker := QuestWaypoints.markers_for_map(&"despertar", "bunker", 0, qm)
	assert_eq(bunker.size(), 1, "En revelar-se l'Inhibidor apareix el waypoint del búnker")
	if bunker.size() > 0:
		assert_eq(String(bunker[0].get("label", "")), "Sala de control")


func test_relative_direction_and_distance() -> void:
	var ahead := QuestWaypoints.relative_direction(0.0, 0.0, 0.0, 0.0, -10.0)
	assert_eq(String(ahead.get("arrow", "")), "↑")
	assert_true(absf(float(ahead.get("distance", 0.0)) - 10.0) < 0.01)
	assert_eq(QuestWaypoints.format_distance(10.0), "10 m")
	var right := QuestWaypoints.relative_direction(0.0, 0.0, 0.0, 10.0, 0.0)
	assert_eq(String(right.get("arrow", "")), "→")
	var behind := QuestWaypoints.relative_direction(0.0, 0.0, 0.0, 0.0, 10.0)
	assert_eq(String(behind.get("arrow", "")), "↓")
	var left := QuestWaypoints.relative_direction(0.0, 0.0, 0.0, -10.0, 0.0)
	assert_eq(String(left.get("arrow", "")), "←")
	var ahead_right := QuestWaypoints.relative_direction(0.0, 0.0, 0.0, 7.0, -7.0)
	assert_eq(String(ahead_right.get("arrow", "")), "↗")
	var turned := QuestWaypoints.relative_direction(0.0, 0.0, PI * 0.5, 0.0, -10.0)
	assert_eq(String(turned.get("arrow", "")), "→",
		"Girar-se cap a l'oest ha de canviar la fletxa del waypoint del nord")
	assert_eq(QuestWaypoints.format_distance(1500.0), "1.5 km")


func test_map_canvas_markers_fall_inside_view() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var canvas := MapScreen.MapCanvas.new()
	tree.root.add_child(canvas)
	track(canvas)
	canvas.size = Vector2(680, 430)
	canvas.set_bounds(MapScreen.bounds_for_map("raso"))
	canvas.rooms = MapScreen.rooms_for_map("raso", 0)
	canvas.floor = 0
	canvas.has_player = false
	canvas.markers = [{
		"x": 19.0, "z": -43.0, "label": "Ajuntament", "primary": true,
	}]
	canvas.reset_view()
	var positions := canvas.marker_positions(Vector2(680, 430), 1.0)
	assert_eq(positions.size(), 1, "El marcador s'ha de poder situar al plànol")
	if positions.size() > 0:
		assert_eq(String(positions[0].get("label", "")), "Ajuntament")
		assert_true(bool(positions[0].get("visible", false)),
			"Amb la vista completa el marcador del Raso ha de ser dins la vista")
	# El zoom inicial del plànol és més gran que 1; el marcador també hi ha de ser.
	canvas.has_player = true
	canvas.player_xz = Vector2(19.0, -43.0)
	canvas.focus_xz = Vector2(19.0, -43.0)
	var zoomed := canvas.marker_positions(
		Vector2(680, 430), canvas._default_zoom(Vector2(680, 430), canvas._fit_scale(Vector2(680, 430)))
	)
	if zoomed.size() > 0:
		assert_true(bool(zoomed[0].get("visible", false)),
			"Centrat al jugador, el seu waypoint ha de continuar dins la vista")
	var map_text := FileAccess.get_file_as_string("res://scripts/map_screen.gd")
	assert_contains(map_text, "QuestWaypoints.markers_for_map",
		"El mapa ha de consultar els marcadors de la missió seguida")
	assert_contains(map_text, "◆ = objectiu", "La llegenda ha de mostrar el símbol d'objectiu")
	assert_contains(map_text, "_draw_markers", "El plànol ha de dibuixar els marcadors")


func test_deadline_hints_are_contextual_without_exact_hour() -> void:
	var qm := _make_local_manager()["qm"] as QuestManager
	var clock: Node = load("res://scripts/day_night.gd").new()
	clock.day = 1
	clock.time_of_day = 8.0
	qm.clock = clock
	track(clock)
	qm.register_quest({
		"id": "prova_termini",
		"name": "Prova termini",
		"description": "",
		"deadline_days": 7,
		"objectives": [{"id": "o", "description": "X", "type": "flag", "target": "fet"}],
	})
	qm.start_quest(&"prova_termini")
	var hint := qm.deadline_hint(&"prova_termini")
	assert_contains(hint, "setmana", "Amb set dies ha de donar una pista contextual")
	for ch in "0123456789":
		assert_false(hint.contains(ch),
			"La pista de termini no ha d'ensenyar cap hora ni xifra exacta")
	clock.day = 7
	clock.time_of_day = 18.0
	hint = qm.deadline_hint(&"prova_termini")
	assert_contains(hint, "menys d'un dia", "Amb poques hores ha de parlar de menys d'un dia")
	assert_eq(qm.deadline_hint(&"inexistent"), "", "Una missió sense termini no té pista")
	var text := FileAccess.get_file_as_string("res://scripts/quest_screen.gd")
	assert_contains(text, "deadline_hint", "El diari ha de mostrar les pistes de termini")


func test_hud_shows_waypoint_of_followed_mission() -> void:
	QuestManager.reset_quests()
	assert_true(QuestManager.load_quest_file("res://quests/motel/rescat_motel.json"))
	assert_true(QuestManager.start_quest(&"rescat_motel"))
	var tree := Engine.get_main_loop() as SceneTree
	var hud: CanvasLayer = load("res://scripts/hud.gd").new()
	tree.root.add_child(hud)
	track(hud)
	hud._refresh_waypoint()
	assert_contains(hud._waypoint_label.text, "Recepció",
		"El HUD ha de mostrar el waypoint de la missió seguida")
	assert_contains(hud._waypoint_label.text, "◆")
	DialogueManager.set_flag("motel_encarrec_acceptat", true)
	hud._refresh_waypoint()
	assert_contains(hud._waypoint_label.text, "Habitació 3",
		"En completar un objectiu, el waypoint ha d'avançar al següent")
	hud.visible = false
	QuestManager.reset_quests()
	QuestManager.load_quests()


func test_quest_screen_lets_follow_mission() -> void:
	var text := FileAccess.get_file_as_string("res://scripts/quest_screen.gd")
	assert_contains(text, "SEGUIR MISSIÓ", "El diari ha de permetre seguir una missió")
	assert_contains(text, "start_quest(quest_id)", "Seguir del diari ha d'activar la missió")
	assert_contains(text, "[SEGUINT]", "El diari ha d'assenyalar la missió seguida")
