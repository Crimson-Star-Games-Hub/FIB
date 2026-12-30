@tool
extends McpTestSuite
## Tests de la Fase 4 del mapa local: zones explorades persistents a
## `GameState`, siluetes amb «?» a les zones per visitar, filtres de la llista
## lateral i seguiment de la zona on camina el jugador.

const VIEW := Vector2(680, 430)
const MapDataScript := preload("res://scripts/map_data.gd")


func suite_name() -> String:
	return "mapa_exploracio"


func _make_canvas(map_id: String, view: Vector2 = VIEW) -> MapScreen.MapCanvas:
	var canvas := MapScreen.MapCanvas.new()
	Engine.get_main_loop().root.add_child(canvas)
	track(canvas)
	canvas.size = view
	canvas.set_bounds(MapScreen.bounds_for_map(map_id))
	canvas.rooms = MapScreen.rooms_for_map(map_id, 0)
	canvas.stairs = MapScreen.stairs_for_map(map_id, 0)
	canvas.void_rect = MapScreen.void_for_map(map_id, 0)
	canvas.floor = 0
	canvas.zoom = 1.0
	return canvas


func test_game_state_discovery_persists_and_resets() -> void:
	GameState._reset_character_state()
	GameState._connect_signals()
	assert_false(GameState.is_map_room_discovered("raso", "Plaça Major"),
		"Una partida nova no ha de tenir cap zona explorada")
	assert_true(GameState.mark_map_room_discovered("raso", "Plaça Major"),
		"Marcar una zona nova ha de retornar cert")
	assert_false(GameState.mark_map_room_discovered("raso", "Plaça Major"),
		"Tornar a marcar la mateixa zona no ha de retornar cert")
	assert_true(GameState.is_map_room_discovered("raso", "Plaça Major"))
	assert_true(GameState.discovered_rooms_for_map("raso").has("Plaça Major"))
	# La còpia retornada no ha d'alterar l'estat intern.
	var copy: Dictionary = GameState.discovered_rooms_for_map("raso")
	copy["Inventada"] = true
	assert_false(GameState.is_map_room_discovered("raso", "Inventada"))
	# Descobrir per posició: el mig de la plaça i l'edifici de l'ajuntament.
	assert_eq(GameState.discover_map_room_at("raso", 0, 0.0, -4.0), "Plaça Major")
	assert_eq(GameState.discover_map_room_at("raso", 0, 19.0, -43.0), "Ajuntament")
	assert_true(GameState.is_map_room_discovered("raso", "Ajuntament"),
		"Passar per l'ajuntament l'ha de marcar com a explorat")
	# Es desa amb la partida i es restaura.
	var data: Dictionary = GameState.to_save_data()
	assert_true(data.get("world", {}).has("discovered_map_rooms"),
		"El guardat ha d'incloure les zones explorades")
	GameState._reset_character_state()
	GameState._connect_signals()
	assert_false(GameState.is_map_room_discovered("raso", "Plaça Major"),
		"Reiniciar el personatge ha d'esborrar les zones explorades")
	assert_true(GameState.restore_from_save_data(data), "S'ha de poder restaurar el guardat")
	assert_true(GameState.is_map_room_discovered("raso", "Plaça Major"),
		"En carregar s'han de recuperar les zones explorades")
	assert_true(GameState.is_map_room_discovered("raso", "Ajuntament"),
		"En carregar s'ha de recuperar tota la llista de zones explorades")
	GameState._reset_character_state()
	GameState._connect_signals()


func test_canvas_hides_undiscovered_rooms_with_question_mark() -> void:
	var canvas := _make_canvas("raso")
	canvas.exploration_active = true
	canvas.discovered_rooms = {"Església": true}
	var layouts := canvas.label_layouts(VIEW, 1.0)
	var texts: Array = []
	for layout in layouts:
		texts.append(String(layout.get("text", "")))
	assert_true(texts.has("Església"), "La zona explorada ha de conservar el seu nom")
	assert_true(texts.has("?"), "Les zones per explorar han de sortir amb «?»")
	assert_false(texts.has("Plaça Major"), "Una zona no explorada no ha de revelar el nom")
	assert_false(texts.has("Motel"), "Una zona no explorada no ha de revelar el nom")
	for layout in layouts:
		var text := String(layout.get("text", ""))
		assert_true(text == "Església" or text == "?",
			"Només les explorades porten nom; la resta són «?» (trobat '%s')" % text)
		if text == "Església":
			assert_eq(String(layout.get("icon", "")), "church",
				"L'etiqueta explorada conserva la seva icona")
		else:
			assert_eq(String(layout.get("icon", "")), "",
				"Les zones per explorar no ensenyen la icona del lloc")
	# El rètol d'una zona per explorar no en revela el nom ni la descripció.
	var plaza_center := canvas.screen_point(0.0, -4.0, VIEW, 1.0)
	canvas.hover_at_screen(plaza_center)
	assert_eq(String(canvas.hovered_room.get("name", "")), "Plaça Major")
	var info: Dictionary = canvas.hover_info()
	assert_eq(String(info.get("title", "")), "Zona per explorar",
		"El rètol d'una zona no explorada ha de dir «Zona per explorar»")
	assert_contains(String(info.get("desc", "")), "Encara no has visitat",
		"El rètol ha d'explicar que encara no s'ha visitat")
	assert_false(String(info.get("title", "")).contains("Plaça Major"),
		"El rètol no ha de filtrar el nom de la zona per explorar")
	# En explorar-la, el rètol ja en mostra el nom i la descripció.
	canvas.discovered_rooms["Plaça Major"] = true
	canvas.hover_at_screen(plaza_center)
	var known: Dictionary = canvas.hover_info()
	assert_eq(String(known.get("title", "")), "Plaça Major",
		"En explorar la zona el rètol en mostra el nom")
	assert_contains(String(known.get("desc", "")), "Plaça Major",
		"En explorar la zona el rètol en mostra la descripció")


func test_map_screen_filters_sidebar_and_shows_exploration_progress() -> void:
	GameState._reset_character_state()
	GameState._connect_signals()
	GameState.mark_map_room_discovered("mansion", "Vestíbul")
	var mapa := MapScreen.new()
	Engine.get_main_loop().root.add_child(mapa)
	track(mapa)
	var total := MapScreen.rooms_for_map("mansion", 0).size()
	assert_true(mapa._canvas.exploration_active,
		"Amb GameState el plànol local ha d'activar l'exploració")
	assert_true(mapa._canvas.discovered_rooms.has("Vestíbul"))
	var names: Array = []
	for b in mapa._poi_buttons:
		names.append(b.text)
	assert_eq(names, ["Vestíbul"], "La llista lateral només ha de mostrar les zones explorades")
	assert_contains(mapa._exploration_label.text, "1 / %d" % total,
		"El progrés d'exploració ha de comptar les zones de la planta")
	# En explorar-ne una altra i refrescar, entra a la llista.
	GameState.mark_map_room_discovered("mansion", "Cuina")
	mapa._refresh()
	names.clear()
	var texts: Array = []
	for b in mapa._poi_buttons:
		names.append(b.text)
	for r in MapScreen.rooms_for_map("mansion", 0):
		if MapScreen.room_label(r) != "":
			texts.append(MapScreen.room_label(r))
	for b in mapa._poi_buttons:
		assert_true(b.text == "Vestíbul" or b.text == "Cuina",
			"Només les zones explorades han de sortir a la llista")
	assert_true(names.has("Cuina"), "La Cuina explorada ha d'entrar a la llista lateral")
	assert_contains(mapa._exploration_label.text, "2 / %d" % total,
		"El progrés d'exploració ha de pujar amb la nova zona")
	# Obrir el mapa amb el jugador dins una zona també la marca com a explorada.
	GameState._reset_character_state()
	GameState._connect_signals()
	var player := Node3D.new()
	player.add_to_group("player")
	player.position = Vector3(0.0, 0.0, 5.0)
	Engine.get_main_loop().root.add_child(player)
	track(player)
	var mapa2 := MapScreen.new()
	Engine.get_main_loop().root.add_child(mapa2)
	track(mapa2)
	assert_true(GameState.is_map_room_discovered("mansion", "Vestíbul"),
		"Obrir el mapa dins una zona l'ha de marcar com a explorada")
	assert_true(mapa2._canvas.discovered_rooms.has("Vestíbul"))
	GameState._reset_character_state()
	GameState._connect_signals()


func test_visiting_interiors_discovers_exterior_buildings() -> void:
	GameState._reset_character_state()
	GameState._connect_signals()
	# L'Hospital Central és l'Hospital General d'El Raso: aparèixer-hi o
	# entrar-hi ha de revelar l'edifici del plànol exterior.
	assert_eq(GameState.discover_map_room_at("hospital", 0, -18.0, 7.2),
		"Sala de recuperació", "El despertar de l'hospital cau a la sala de recuperació")
	assert_true(GameState.is_map_room_discovered("hospital", "Sala de recuperació"))
	assert_true(GameState.is_map_room_discovered("raso", "Hospital General"),
		"Visitar l'Hospital Central ha d'explorar l'Hospital General d'El Raso")
	# L'Ajuntament: entrar-hi i arribar al despatx de l'Alcalde.
	assert_eq(GameState.discover_map_room_at("ajuntament", 0, 0.0, 7.2), "Vestíbul")
	assert_true(GameState.is_map_room_discovered("raso", "Ajuntament"),
		"Entrar a l'Ajuntament ha d'explorar l'edifici al mapa d'El Raso")
	var top_floor := MapScreen.floor_for_map_y("ajuntament", 11.6)
	assert_eq(top_floor, 3, "El despatx de l'Alcalde és a la quarta planta (índex 3)")
	assert_eq(GameState.discover_map_room_at("ajuntament", top_floor, 2.0, -8.35),
		"Despatx de l'Alcalde")
	assert_true(GameState.is_map_room_discovered("ajuntament", "Despatx de l'Alcalde"))
	# Estar en un mapa també aplica els enllaços encara que el punt caigui fora
	# de totes les sales.
	GameState._reset_character_state()
	GameState._connect_signals()
	GameState.discover_map_room_at("caos_coso", 0, 999.0, 999.0)
	assert_true(GameState.is_map_room_discovered("caos_casco", "El Coso"),
		"Estar en un mapa explora els seus enllaços fins i tot fora de les sales")
	GameState._reset_character_state()
	GameState._connect_signals()


func test_visit_zone_links_point_to_real_rooms() -> void:
	for source in MapDataScript.MAP_VISIT_ZONES.keys():
		var source_map := String(source)
		assert_true(MapDataScript.MAPS.has(source_map),
			"El mapa d'origen '%s' ha d'existir" % source_map)
		for link in MapDataScript.visit_zones_for_map(source_map):
			assert_true(link is Dictionary, "Cada enllaç de visita ha de ser un diccionari")
			var target_map := String(link.get("map", ""))
			var target_room := String(link.get("room", ""))
			assert_true(MapDataScript.MAPS.has(target_map),
				"El mapa destí '%s' ha d'existir" % target_map)
			var found := false
			for r in MapDataScript.rooms_in_map(target_map):
				if r is Dictionary and String(r.get("name", "")) == target_room:
					found = true
					break
			assert_true(found, "La zona '%s' ha d'existir al mapa '%s'" % [
				target_room, target_map])
	for expected in [
		["hospital", "raso", "Hospital General"],
		["ajuntament", "raso", "Ajuntament"],
		["esglesia", "raso", "Església"],
		["motel", "raso", "Motel"],
		["fabrica_conserves", "raso", "Fàbrica Conserves del Mar"],
		["fabrica_hierros", "raso", "Fàbrica Hierros del Mar"],
		["fabrica_textiles", "raso", "Fàbrica Textiles Ruiz"],
	]:
		var matched := false
		for link in MapDataScript.visit_zones_for_map(String(expected[0])):
			if String(link.get("map", "")) == String(expected[1]) \
					and String(link.get("room", "")) == String(expected[2]):
				matched = true
		assert_true(matched, "Falta l'enllaç de visita %s → %s / %s" % expected)


func test_old_save_backfills_linked_exterior_zones() -> void:
	GameState._reset_character_state()
	GameState._connect_signals()
	var data: Dictionary = GameState.to_save_data()
	data["world"]["discovered_map_rooms"] = {
		"hospital": {"Sala de recuperació": true},
		"ajuntament": {"Despatx de l'Alcalde": true},
		"raso": {"Plaça Major": true},
	}
	assert_true(GameState.restore_from_save_data(data), "S'ha de poder restaurar el guardat antic")
	assert_true(GameState.is_map_room_discovered("raso", "Hospital General"),
		"En carregar una partida antiga s'ha de completar l'Hospital General")
	assert_true(GameState.is_map_room_discovered("raso", "Ajuntament"),
		"En carregar una partida antiga s'ha de completar l'Ajuntament")
	assert_true(GameState.is_map_room_discovered("raso", "Plaça Major"),
		"Les zones ja explorades es conserven")
	GameState._reset_character_state()
	GameState._connect_signals()


func test_hud_and_loading_tip_cover_map_exploration() -> void:
	var hud_text := FileAccess.get_file_as_string("res://scripts/hud.gd")
	assert_contains(hud_text, "_update_map_discovery",
		"El HUD ha de comprovar periòdicament la zona on camina el jugador")
	assert_contains(hud_text, "discover_map_room_at",
		"El HUD ha de descobrir la zona del jugador a GameState")
	var loading_script = load("res://scripts/loading_screen.gd")
	assert_true(loading_script != null, "Ha de carregar el script de la pantalla de càrrega")
	if loading_script != null:
		var constants: Dictionary = loading_script.get_script_constant_map()
		var tips: Array = constants.get("MECHANIC_TIPS", [])
		var found := false
		for tip in tips:
			if String(tip).contains("siluetes") and String(tip).contains("?"):
				found = true
		assert_true(found,
			"Els consells de càrrega han d'explicar que les zones no visitades surten amb «?»")
