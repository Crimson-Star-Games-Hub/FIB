@tool
extends McpTestSuite
## Proves del **mapa provincial** i del viatge ràpid: les llocs i les
## províncies del mapa global, les rutes, el
## cost en racions, l'estat persistent a `GameState`, les fites físiques i la
## integració a `MapScreen`.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const ProvincialMapDataScript := preload("res://scripts/provincial_map_data.gd")
const ProvincialMapScript := preload("res://scripts/provincial_map.gd")
const PLATJA_SHELL := "res://scripts/platja_shell.gd"
const CAMP_WORLD := "res://scripts/camp_vandals_world.gd"
const LANDMARK_SCRIPT := "res://scripts/travel_landmark.gd"


func suite_name() -> String:
	return "mapa_provincial"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _new_character() -> void:
	GameState.start_new_character("Prova provincial", GameState.GENDER_MALE, {})


func _instantiate_map() -> MapScreen:
	var mapa := MapScreen.new()
	Engine.get_main_loop().root.add_child(mapa)
	track(mapa)
	return mapa


func test_locations_and_names() -> void:
	assert_eq(ProvincialMapDataScript.LOCATIONS.size(), 9, "Hi ha d'haver 9 ubicacions")
	assert_eq(ProvincialMapDataScript.ORDER.size(), 9, "L'ordre del mapa ha de llistar les 9 ubicacions")
	var names: Array = []
	for location_id in ProvincialMapDataScript.ORDER:
		var data := ProvincialMapDataScript.location(location_id)
		assert_false(data.is_empty(), "Fala la definició de '%s'" % location_id)
		names.append(ProvincialMapDataScript.display_name(location_id))
		assert_true(ProvincialMapDataScript.has_location(location_id), "Ubicació vàlida")
		var scene_path := SceneTransitionsScript.scene_path(String(data.get("scene_id", "")))
		assert_true(ResourceLoader.exists(scene_path), "L'escena de '%s' ha d'existir" % location_id)
		assert_eq(ProvincialMapDataScript.location_for_map_id(String(data.get("map_id", ""))), location_id,
			"El mapa local ha de correspondre a la ubicació provincial")
		assert_eq(ProvincialMapDataScript.location_for_scene_path(scene_path), location_id,
			"L'escena ha de correspondre a la ubicació provincial")
	for expected in ["Naufragi", "El Raso", "Campament Vándalo", "Ciudad Caos", "Granada", "Zaragoza", "Puerto Hundido", "M-Zero", "Barcelona"]:
		assert_true(names.has(expected), "El mapa provincial ha de mostrar '%s'" % expected)


func test_routes_costs_and_arrivals() -> void:
	assert_eq(ProvincialMapDataScript.ROUTES.size(), 10, "Hi ha d'haver deu rutes")
	assert_eq(ProvincialMapDataScript.route_cost(&"raso_naufragi"), 1)
	assert_eq(ProvincialMapDataScript.route_cost(&"raso_camp_vandals"), 1)
	assert_eq(ProvincialMapDataScript.route_cost(&"naufragi_camp_vandals"), 2)
	assert_eq(ProvincialMapDataScript.route_cost(&"raso_ciudad_caos"), 2)
	var no_routes: Dictionary = {}
	assert_eq(ProvincialMapDataScript.travel_cost(&"raso", &"naufragi", no_routes), -1,
		"Sense rutes obertes no es pot viatjar")
	var all_routes := {
		"raso_naufragi": true,
		"raso_camp_vandals": true,
		"naufragi_camp_vandals": true,
		"raso_ciudad_caos": true,
		"ciudad_caos_granada": true,
		"ciudad_caos_zaragoza": true,
	}
	assert_eq(ProvincialMapDataScript.travel_cost(&"raso", &"naufragi", all_routes), 1)
	assert_eq(ProvincialMapDataScript.travel_cost(&"raso", &"camp_vandals", all_routes), 1)
	assert_eq(ProvincialMapDataScript.travel_cost(&"naufragi", &"camp_vandals", all_routes), 2)
	assert_eq(ProvincialMapDataScript.travel_cost(&"raso", &"ciudad_caos", all_routes), 2)
	assert_eq(ProvincialMapDataScript.travel_cost(&"naufragi", &"ciudad_caos", all_routes), 3,
		"Des del Naufragi fins a Ciudad Caos es travessa El Raso (1 + 2 racions)")
	assert_eq(ProvincialMapDataScript.travel_cost(&"ciudad_caos", &"granada", all_routes), 3)
	assert_eq(ProvincialMapDataScript.travel_cost(&"raso", &"granada", all_routes), 5,
		"D'El Raso a Granada es passa per Ciudad Caos (2 + 3 racions)")
	assert_eq(ProvincialMapDataScript.travel_cost(&"raso", &"raso", all_routes), 0)
	# Cada combinació origen > destí ha de tenir una arribada declarada.
	for from_id in ProvincialMapDataScript.ORDER:
		for to_id in ProvincialMapDataScript.ORDER:
			if from_id == to_id:
				continue
			var arrival := ProvincialMapDataScript.travel_arrival(from_id, to_id)
			assert_true(SceneTransitionsScript.ARRIVALS.has(arrival),
				"Falta l'arribada '%s' (%s > %s)" % [arrival, from_id, to_id])
			if SceneTransitionsScript.ARRIVALS.has(arrival):
				var arr_data: Dictionary = SceneTransitionsScript.ARRIVALS[arrival]
				var target_data := ProvincialMapDataScript.location(to_id)
				assert_eq(String(arr_data.get("scene", "")), String(target_data.get("scene_id", "")),
					"L'arribada ha d'apuntar a l'escena de la destinació")
	assert_true(SceneTransitionsScript.ARRIVALS.has(&"fast_travel_naufragi"),
		"El viatge ràpid al Naufragi ha de tenir arribada pròpia vora la fita")


func test_state_resets_discovers_and_unlocks_routes() -> void:
	_new_character()
	assert_true(GameState.is_provincial_location_discovered(&"raso"),
		"El Raso ha d'estar descobert des del principi")
	assert_false(GameState.is_provincial_location_discovered(&"naufragi"))
	assert_false(GameState.is_provincial_location_discovered(&"camp_vandals"))
	assert_false(GameState.has_provincial_route(&"raso_naufragi"))
	assert_true(GameState.discover_provincial_location(&"naufragi"),
		"Descobrir el Naufragi ha de retornar cert el primer cop")
	assert_false(GameState.discover_provincial_location(&"naufragi"),
		"Descobrir una ubicació ja coneguda no ha de canviar res")
	assert_true(GameState.has_provincial_route(&"raso_naufragi"),
		"La fita del Naufragi ha d'obrir la ruta amb El Raso")
	assert_false(GameState.has_provincial_route(&"naufragi_camp_vandals"),
		"La ruta directa encara no pot estar oberta sense el campament")
	assert_true(GameState.discover_provincial_location(&"camp_vandals"))
	assert_true(GameState.has_provincial_route(&"raso_camp_vandals"))
	assert_true(GameState.has_provincial_route(&"naufragi_camp_vandals"),
		"Amb totes dues ubicacions descobertes s'obre la ruta directa")
	assert_false(GameState.discover_provincial_location(&"inventat"))
	# Un personatge nou ho reinicia tot.
	_new_character()
	assert_true(GameState.is_provincial_location_discovered(&"raso"))
	assert_false(GameState.is_provincial_location_discovered(&"naufragi"))
	assert_false(GameState.is_provincial_location_discovered(&"camp_vandals"))
	assert_false(GameState.has_provincial_route(&"raso_naufragi"))
	assert_false(GameState.has_provincial_route(&"naufragi_camp_vandals"))


func test_fast_travel_checks_rations_and_sets_pending_arrival() -> void:
	_new_character()
	var denied := GameState.try_fast_travel(&"naufragi", &"raso")
	assert_false(bool(denied.get("ok", false)), "No es pot viatjar a un lloc no descobert")
	assert_eq(GameState.pending_arrival, &"", "Un viatge denegat no ha de deixar arribada pendent")
	GameState.discover_provincial_location(&"naufragi")
	denied = GameState.try_fast_travel(&"naufragi", &"raso")
	assert_false(bool(denied.get("ok", false)), "Sense racions no es pot viatjar")
	assert_contains(String(denied.get("reason", "")), "ració", "Ha de dir que falten racions")
	GameState.force_add_item(ItemDB.racio(), 1)
	var ok := GameState.try_fast_travel(&"naufragi", &"raso")
	assert_true(bool(ok.get("ok", false)), "Amb una ració s'ha de poder viatjar")
	assert_eq(int(ok.get("cost", 0)), 1, "El viatge Raso > Naufragi costa 1 ració")
	assert_eq(GameState.inventory.count_of(&"racio"), 0, "S'ha de consumir la ració")
	assert_eq(GameState.pending_arrival, &"fast_travel_naufragi",
		"S'ha de desar l'arribada del viatge ràpid")
	assert_eq(String(ok.get("scene_path", "")),
		SceneTransitionsScript.scene_path("platja_naufragi"), "Ha d'apuntar a la platja")
	GameState.take_pending_arrival()
	# La ruta directa Naufragi <-> Campament costa 2 racions.
	GameState.discover_provincial_location(&"camp_vandals")
	denied = GameState.try_fast_travel(&"camp_vandals", &"naufragi")
	assert_false(bool(denied.get("ok", false)), "Amb 0 racions no es pot fer la ruta de 2")
	GameState.force_add_item(ItemDB.racio(), 1)
	denied = GameState.try_fast_travel(&"camp_vandals", &"naufragi")
	assert_false(bool(denied.get("ok", false)), "Amb 1 ració no n'hi ha prou per a la ruta de 2")
	assert_eq(GameState.inventory.count_of(&"racio"), 1, "Si el viatge falla no s'ha de gastar res")
	GameState.force_add_item(ItemDB.racio(), 1)
	ok = GameState.try_fast_travel(&"camp_vandals", &"naufragi")
	assert_true(bool(ok.get("ok", false)), "Amb 2 racions s'ha de poder fer la ruta directa")
	assert_eq(int(ok.get("cost", 0)), 2)
	assert_eq(GameState.inventory.count_of(&"racio"), 0)
	assert_eq(GameState.pending_arrival, &"camp_vandals_from_raso")
	GameState.take_pending_arrival()
	GameState.force_add_item(ItemDB.racio(), 2)
	ok = GameState.try_fast_travel(&"naufragi", &"camp_vandals")
	assert_true(bool(ok.get("ok", false)), "La ruta directa també ha de funcionar en sentit invers")
	assert_eq(GameState.pending_arrival, &"fast_travel_naufragi")
	assert_eq(GameState.inventory.count_of(&"racio"), 0)
	GameState.take_pending_arrival()
	denied = GameState.try_fast_travel(&"raso", &"raso")
	assert_false(bool(denied.get("ok", false)), "No es pot viatjar a la mateixa ubicació")


func test_save_roundtrip_keeps_discoveries_and_routes() -> void:
	_new_character()
	GameState.discover_provincial_location(&"naufragi")
	GameState.discover_provincial_location(&"camp_vandals")
	var data := GameState.to_save_data()
	_new_character()
	assert_false(GameState.is_provincial_location_discovered(&"naufragi"))
	assert_true(GameState.restore_from_save_data(data),
		"S'ha de poder restaurar el guardat amb l'estat provincial")
	assert_true(GameState.is_provincial_location_discovered(&"naufragi"))
	assert_true(GameState.is_provincial_location_discovered(&"camp_vandals"))
	assert_true(GameState.has_provincial_route(&"raso_naufragi"))
	assert_true(GameState.has_provincial_route(&"raso_camp_vandals"))
	assert_true(GameState.has_provincial_route(&"naufragi_camp_vandals"))


func test_canvas_nodes_are_clickable() -> void:
	var view := Vector2(680, 430)
	var panel = ProvincialMapScript.new()
	Engine.get_main_loop().root.add_child(panel)
	track(panel)
	panel.size = view
	for province_id: StringName in ProvincialMapDataScript.PROVINCES:
		var capital := ProvincialMapDataScript.capital_of(province_id)
		panel.set_state(&"raso", {"raso": true, "naufragi": true}, {"raso_naufragi": true}, capital)
		assert_eq(panel.shown_province(), province_id)
		_check_nodes(panel, view)
	panel.set_state(&"raso", {"raso": true}, {}, &"ciudad_caos", true)
	assert_eq(panel.shown_locations().size(), ProvincialMapDataScript.PROVINCES.size(), "Un node per província")
	_check_nodes(panel, view)


func _check_nodes(panel: Control, view: Vector2) -> void:
	var positions: Array = []
	for location_id: StringName in panel.shown_locations():
		var p: Vector2 = panel.location_screen_pos(location_id)
		assert_true(Rect2(Vector2.ZERO, view).has_point(p), "El node '%s' ha de quedar dins del plànol" % location_id)
		assert_eq(panel.location_at(p), location_id, "El clic sobre '%s' ha de seleccionar-lo" % location_id)
		for other: Vector2 in positions:
			assert_true(p.distance_to(other) > 60.0, "Els nodes no poden quedar encavalcats")
		positions.append(p)


func test_every_city_is_the_centre_of_its_province() -> void:
	for province_id: StringName in ProvincialMapDataScript.PROVINCES:
		var capital := ProvincialMapDataScript.capital_of(province_id)
		assert_eq(ProvincialMapDataScript.province_of(capital), province_id, "La capital ha de ser de la seva província")
	assert_eq(ProvincialMapDataScript.locations_in(&"ciudad_caos").size(), 4)
	assert_false(ProvincialMapDataScript.locations_in(&"ciudad_caos").has(&"granada"), "Granada no és de la província de Ciudad Caos")
	for location_id in ProvincialMapDataScript.ORDER:
		assert_true(ProvincialMapDataScript.PROVINCES.has(ProvincialMapDataScript.province_of(location_id)), "'%s' no té província" % location_id)
	# Entre províncies només es va de capital a capital.
	for route: Dictionary in ProvincialMapDataScript.ROUTES:
		if ProvincialMapDataScript.is_global_route(route):
			assert_true(ProvincialMapDataScript.capitals().has(route["a"]) and ProvincialMapDataScript.capitals().has(route["b"]), String(route["id"]))


func test_map_screen_global_tab() -> void:
	_new_character()
	var mapa := _instantiate_map()
	mapa._set_view_mode("global")
	assert_true(mapa._provincial_map.visible)
	assert_eq(mapa._map_label.text, "· MAPA GLOBAL")
	assert_contains(mapa._prov_title.text, "CIUDAD CAOS", "Es comença a la capital de la província on ets")
	mapa._on_provincial_location_selected(&"granada")
	assert_contains(mapa._prov_status.text, "Per descobrir")
	assert_true(mapa._prov_travel_button.disabled)
	mapa._set_view_mode("provincial")
	assert_eq(mapa._provincial_map.shown_province(), &"granada", "Del global es passa a la província triada")
	mapa._set_view_mode("local")
	assert_true(mapa._canvas.visible)


func test_map_screen_provincial_tab_shows_info() -> void:
	_new_character()
	var mapa := _instantiate_map()
	assert_false(mapa._btn_provincial.disabled, "PROVINCIAL ha d'estar habilitat")
	mapa._set_view_mode("provincial")
	assert_true(mapa._provincial_map.visible, "S'ha de veure el plànol provincial")
	assert_false(mapa._canvas.visible, "El plànol local s'ha d'amagar")
	assert_false(mapa._floor_row.visible, "Sense selector de planta al provincial")
	assert_eq(mapa._map_label.text, "· MAPA PROVINCIAL")
	assert_contains(mapa._prov_title.text, "EL RASO")
	assert_false(mapa._prov_status.text.is_empty(), "El plànol provincial ha de mostrar informació del lloc")
	# Un destí encara per descobrir ha de mostrar el motiu i el botó tancat.
	mapa._on_provincial_location_selected(&"naufragi")
	assert_contains(mapa._prov_title.text, "NAUFRAGI")
	assert_contains(mapa._prov_status.text, "Per descobrir")
	assert_true(mapa._prov_travel_button.disabled, "No es pot viatjar a un lloc per descobrir")
	mapa._set_view_mode("local")
	assert_true(mapa._canvas.visible, "En tornar a LOCAL s'ha de recuperar el plànol")


func test_physical_landmarks_are_wired() -> void:
	var beach := _read_text(PLATJA_SHELL)
	for expected in ["travel_landmark.gd", "FitaDeLaPlatja", "location_id = &\"naufragi\"",
			"FitaViatgeNaufragi"]:
		assert_contains(beach, expected, "La platja ha d'enllaçar la fita amb el mapa provincial")
	var camp := _read_text(CAMP_WORLD)
	for expected in ["travel_landmark.gd", "location_id = &\"camp_vandals\"", "FitaViatgeCamp"]:
		assert_contains(camp, expected, "El campament ha d'enllaçar la porta amb el mapa provincial")
	var caos := _read_text("res://scripts/caos_arrabal_gate.gd")
	for expected in ["travel_landmark.gd", "location_id = &\"ciudad_caos\"", "FitaViatgeCiutat"]:
		assert_contains(caos, expected, "El Arrabal ha d'enllaçar la fita amb el mapa provincial")
	var landmark := _read_text(LANDMARK_SCRIPT)
	for expected in ["extends Area3D", "body_entered", "discover_provincial_location", "\"player\""]:
		assert_contains(landmark, expected, "La fita física ha de detectar el jugador i descobrir la ubicació")
