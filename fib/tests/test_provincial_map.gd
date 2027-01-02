@tool
extends McpTestSuite
## Proves dels **mapes provincial i global** i del viatge ràpid: els llocs, les
## províncies, el cost en racions segons la distància, la marxa forçada, les portes de camí, l'estat persistent a `GameState`, les fites físiques i la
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
	assert_eq(ProvincialMapDataScript.LOCATIONS.size(), 11, "Hi ha d'haver 11 ubicacions")
	assert_eq(ProvincialMapDataScript.ORDER.size(), 11, "L'ordre del mapa ha de llistar les 11 ubicacions")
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
	for expected in ["Naufragi", "El Raso", "Campament Vándalo", "Ciudad Caos", "Granada", "Zaragoza", "Puerto Hundido", "M-Zero", "Barcelona", "Hospital Universitari", "Venta del Contador"]:
		assert_true(names.has(expected), "El mapa provincial ha de mostrar '%s'" % expected)


func _cost(from_id: StringName, to_id: StringName) -> int:
	return ProvincialMapDataScript.travel_cost(from_id, to_id)


func test_cost_grows_with_distance_and_needs_no_stopovers() -> void:
	for row: Array in [[&"raso", &"naufragi", 1], [&"raso", &"camp_vandals", 1], [&"naufragi", &"camp_vandals", 2],
			[&"raso", &"ciudad_caos", 2], [&"ciudad_caos", &"granada", -1], [&"zaragoza", &"m_zero", -1]]:
		assert_eq(_cost(row[0], row[1]), row[2], "%s > %s" % [row[0], row[1]])
	for from_id in ProvincialMapDataScript.ORDER:
		assert_eq(_cost(from_id, from_id), 0)
		for to_id in ProvincialMapDataScript.ORDER:
			assert_eq(_cost(from_id, to_id), _cost(to_id, from_id), "Anar i tornar costa igual: %s, %s" % [from_id, to_id])
			if from_id != to_id and ProvincialMapDataScript.same_province(from_id, to_id):
				assert_gt(_cost(from_id, to_id), 0, "Cap viatge no és gratis")
	assert_eq(_cost(&"raso", &"inventat"), -1)


func test_every_trip_has_an_arrival() -> void:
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


func test_state_resets_and_discovers() -> void:
	_new_character()
	assert_true(GameState.is_provincial_location_discovered(&"raso"),
		"El Raso ha d'estar descobert des del principi")
	assert_false(GameState.is_provincial_location_discovered(&"naufragi"))
	assert_true(GameState.discover_provincial_location(&"naufragi"),
		"Descobrir el Naufragi ha de retornar cert el primer cop")
	assert_false(GameState.discover_provincial_location(&"naufragi"),
		"Descobrir una ubicació ja coneguda no ha de canviar res")
	assert_false(GameState.discover_provincial_location(&"inventat"))
	_new_character()
	assert_true(GameState.is_provincial_location_discovered(&"raso"))
	assert_false(GameState.is_provincial_location_discovered(&"naufragi"))


func test_fast_travel_spends_rations_and_sets_pending_arrival() -> void:
	_new_character()
	GameState.force_add_item(ItemDB.racio(), 3)
	var denied := GameState.try_fast_travel(&"naufragi", &"raso")
	assert_false(bool(denied.get("ok", false)), "No es pot viatjar a un lloc no descobert")
	assert_eq(GameState.pending_arrival, &"", "Un viatge denegat no ha de deixar arribada pendent")
	assert_false(bool(GameState.try_fast_travel(&"raso", &"raso").get("ok", false)), "No es pot viatjar a la mateixa ubicació")
	GameState.discover_provincial_location(&"naufragi")
	GameState.discover_provincial_location(&"camp_vandals")
	var before := GameState.health.current_hp()
	var ok := GameState.try_fast_travel(&"naufragi", &"raso")
	assert_true(bool(ok.get("ok", false)), "Amb racions s'ha de poder viatjar")
	assert_eq(int(ok.get("cost", 0)), 1, "El viatge Raso > Naufragi costa 1 ració")
	assert_eq(GameState.inventory.count_of(&"racio"), 2, "S'ha de consumir la ració")
	assert_eq(GameState.take_pending_arrival(), &"fast_travel_naufragi", "S'ha de desar l'arribada del viatge ràpid")
	assert_eq(String(ok.get("scene_path", "")),
		SceneTransitionsScript.scene_path("platja_naufragi"), "Ha d'apuntar a la platja")
	ok = GameState.try_fast_travel(&"camp_vandals", &"naufragi")
	assert_eq(int(ok.get("cost", 0)), 2)
	assert_eq(GameState.inventory.count_of(&"racio"), 0)
	assert_eq(GameState.take_pending_arrival(), &"camp_vandals_from_raso")
	assert_eq(GameState.health.current_hp(), before, "Amb prou racions el viatge no costa salut")


func test_forced_march_costs_health_but_never_kills() -> void:
	_new_character()
	GameState.discover_provincial_location(&"ciudad_caos")
	GameState.force_add_item(ItemDB.racio(), 1)
	var hp := GameState.health.current_hp()
	var plan := GameState.evaluate_fast_travel(&"raso", &"ciudad_caos")
	assert_eq(int(plan["missing"]), int(plan["cost"]) - 1)
	assert_gt(float(plan["health_loss"]), 0.0)
	assert_eq(GameState.health.current_hp(), hp, "Mirar el viatge no gasta res")
	assert_true(bool(GameState.try_fast_travel(&"ciudad_caos", &"raso")["ok"]))
	assert_eq(GameState.inventory.count_of(&"racio"), 0, "Es gasten les racions que hi ha")
	assert_true(GameState.health.current_hp() < hp, "Les que falten es paguen amb salut")
	for i in 12:
		assert_true(bool(GameState.try_fast_travel(&"raso", &"ciudad_caos")["ok"]), "Sempre s'ha de poder marxar")
	assert_gt(GameState.health.current_hp(), 0.0, "La marxa forçada no mata")
	GameState.take_pending_arrival()
	_new_character()


func test_nobody_walks_to_another_province() -> void:
	_new_character()
	GameState.discover_provincial_location(&"granada")
	GameState.force_add_item(ItemDB.racio(), 9)
	for from_id: StringName in [&"raso", &"ciudad_caos"]:
		var trip := GameState.try_fast_travel(&"granada", from_id)
		assert_false(bool(trip["ok"]), "De %s a Granada no s'hi va a peu" % from_id)
		assert_contains(String(trip["reason"]), "massa lluny")
	assert_eq(GameState.inventory.count_of(&"racio"), 9)
	assert_eq(GameState.pending_arrival, &"")
	_new_character()


func test_saves_keep_discoveries_and_ignore_old_routes() -> void:
	_new_character()
	GameState.discover_provincial_location(&"naufragi")
	var data := GameState.to_save_data()
	assert_false((data["world"] as Dictionary).has("provincial_routes"), "Les rutes ja no es desen")
	data["world"]["provincial_routes"] = {"raso_naufragi": true, "ruta_antiga": true}
	_new_character()
	assert_false(GameState.is_provincial_location_discovered(&"naufragi"))
	assert_true(GameState.restore_from_save_data(data), "Una partida antiga amb rutes s'ha de poder carregar")
	assert_true(GameState.is_provincial_location_discovered(&"naufragi"))
	_new_character()


func test_only_one_path_is_drawn() -> void:
	var panel = ProvincialMapScript.new()
	Engine.get_main_loop().root.add_child(panel)
	track(panel)
	panel.size = Vector2(680, 430)
	var known := {"raso": true, "ciudad_caos": true, "zaragoza": true, "m_zero": true}
	panel.set_state(&"zaragoza", known, &"m_zero", true)
	assert_eq(panel.travel_path(), {"from": &"zaragoza", "to": &"m_zero", "label": "%d km" % ProvincialMapDataScript.distance_km(&"zaragoza", &"m_zero")})
	panel._hovered_location = &"ciudad_caos"
	assert_eq(panel.travel_path()["to"], &"ciudad_caos", "Mana el lloc que s'assenyala")
	panel._hovered_location = &"granada"
	assert_eq(panel.travel_path()["to"], &"m_zero", "Cap camí fins a un lloc per descobrir")
	panel._hovered_location = &""
	panel.set_state(&"raso", known, &"zaragoza", true)
	assert_eq(panel.travel_path()["from"], &"ciudad_caos", "Al mapa global se surt de la capital de la província")
	panel.set_state(&"raso", known, &"ciudad_caos", true)
	assert_true(panel.travel_path().is_empty())


func test_labels_never_collide_with_twenty_provinces() -> void:
	var view := Vector2(820, 430)
	var points: Array = []
	var sizes: Array = []
	for i in 20:
		points.append(Vector2(170 + (i % 5) * 110 + (i / 5) * 14, 70 + (i / 5) * 88))
		sizes.append(Vector2(100, 18))
	var labels: Array[Rect2] = ProvincialMapScript.layout_labels(points, sizes, 12.0, view)
	var shown := labels.filter(func(r: Rect2) -> bool: return r.size != Vector2.ZERO)
	assert_gt(shown.size(), 17, "Gairebé tots els noms hi han de cabre")
	for i in shown.size():
		for j in i:
			assert_false((shown[i] as Rect2).intersects(shown[j]), "Dos noms es trepitgen")


func test_city_gates_open_the_global_map() -> void:
	for id: String in ["granada", "zaragoza", "puerto_hundido", "m_zero"]:
		var world := MaquetaCheck.open_world(id, Engine.get_main_loop().root)
		var gate := world.get_node_or_null("PortaCami")
		assert_true(gate != null, "%s no té porta de camí" % id)
		world.free()
		var roads: Array = MapScreen.map_definition(id).get("camins", [])
		assert_eq(roads.size(), 1, "La porta de %s ha de sortir al plànol" % id)
	var gate_text := _read_text("res://scripts/ciutats/city_gate.gd")
	assert_contains(gate_text, "open_travel_map")
	assert_contains(_read_text("res://scripts/hud.gd"), "func open_travel_map")
	_new_character()
	var mapa := _instantiate_map()
	mapa.open_travel()
	assert_true(mapa.visible)
	assert_eq(mapa._map_label.text, "· MAPA GLOBAL")


func test_canvas_nodes_are_clickable() -> void:
	var view := Vector2(680, 430)
	var panel = ProvincialMapScript.new()
	Engine.get_main_loop().root.add_child(panel)
	track(panel)
	panel.size = view
	for province_id: StringName in ProvincialMapDataScript.PROVINCES:
		var capital := ProvincialMapDataScript.capital_of(province_id)
		panel.set_state(&"raso", {"raso": true, "naufragi": true}, capital)
		assert_eq(panel.shown_province(), province_id)
		_check_nodes(panel, view)
	panel.set_state(&"raso", {"raso": true}, &"ciudad_caos", true)
	assert_eq(panel.shown_locations().size(), ProvincialMapDataScript.PROVINCES.size(), "Un node per província")
	assert_false(panel.shown_locations().has(&"venta_contador"), "La venta només surt al mapa de la seva província")
	_check_nodes(panel, view)


func _check_nodes(panel: Control, view: Vector2) -> void:
	var seen := {}
	for location_id: StringName in panel.shown_locations():
		var p: Vector2 = panel.location_screen_pos(location_id)
		assert_true(Rect2(Vector2.ZERO, view).has_point(p), "El node '%s' ha de quedar dins del plànol" % location_id)
		assert_eq(panel.location_at(p), location_id, "El clic sobre '%s' ha de seleccionar-lo" % location_id)
		for other: StringName in seen:
			# Una parada de la carretera queda per força entre dues capitals: n'hi ha prou que no es toquin.
			var on_road := ProvincialMapDataScript.is_far(location_id) or ProvincialMapDataScript.is_far(other)
			var gap: float = 2.0 * ProvincialMapScript.NODE_RADIUS + 4.0 if on_road else 60.0
			assert_gt(p.distance_to(seen[other]), gap, "%s i %s queden encavalcats" % [location_id, other])
		seen[location_id] = p


## Camí de la venta, el mapa del viatge n'ha de dibuixar les dues puntes.
func test_a_trip_to_the_inn_is_drawn() -> void:
	var panel = ProvincialMapScript.new()
	track(panel)
	panel.size = Vector2(680, 430)
	panel.travelling = true
	panel.set_state(&"ciudad_caos", {"ciudad_caos": true, "venta_contador": true}, &"venta_contador", true)
	assert_gt(panel.path_points().size(), 8)
	panel.set_state(&"venta_contador", {"granada": true, "venta_contador": true}, &"granada", true)
	assert_gt(panel.path_points().size(), 8)


func test_the_followed_quest_is_marked_on_the_province() -> void:
	_new_character()
	DialogueManager.flags.clear()
	QuestManager.load_quests()
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_FLAG, true)
	DialogueManager.set_flag(DialogueManager.MAYOR_NEWS_FLAG, true)
	assert_eq(QuestWaypoints.locations_for(&"rastre_alcalde"), [&"venta_contador"] as Array[StringName])
	QuestManager.start_quest(&"rastre_alcalde")
	var mapa := _instantiate_map()
	mapa._set_view_mode("provincial")
	assert_true(mapa._provincial_map.has_objective(&"venta_contador"))
	assert_false(mapa._provincial_map.has_objective(&"raso"))
	mapa._set_view_mode("global")
	assert_false(mapa._provincial_map.has_objective(&"venta_contador"), "Al global no hi surt")
	DialogueManager.flags.clear()
	QuestManager.load_quests()


func test_every_city_is_the_centre_of_its_province() -> void:
	for province_id: StringName in ProvincialMapDataScript.PROVINCES:
		var capital := ProvincialMapDataScript.capital_of(province_id)
		assert_eq(ProvincialMapDataScript.province_of(capital), province_id, "La capital ha de ser de la seva província")
	assert_eq(ProvincialMapDataScript.locations_in(&"ciudad_caos").size(), 5)
	assert_false(ProvincialMapDataScript.locations_in(&"ciudad_caos").has(&"granada"), "Granada no és de la província de Ciudad Caos")
	for location_id in ProvincialMapDataScript.ORDER:
		assert_true(ProvincialMapDataScript.PROVINCES.has(ProvincialMapDataScript.province_of(location_id)), "'%s' no té província" % location_id)


func test_the_inn_is_halfway_to_granada() -> void:
	var venta := ProvincialMapDataScript.LOCATION_VENTA
	assert_eq(ProvincialMapDataScript.province_of(venta), &"ciudad_caos")
	var whole := ProvincialMapDataScript.distance_km(&"ciudad_caos", &"granada")
	var first := ProvincialMapDataScript.distance_km(&"ciudad_caos", venta)
	var second := ProvincialMapDataScript.distance_km(venta, &"granada")
	assert_true(absf(first - second) < whole * 0.15, "A mig camí: %.0f i %.0f km" % [first, second])
	assert_true(absf(first + second - whole) < whole * 0.1, "I sense fer volta")
	assert_eq(ProvincialMapDataScript.distance_km(venta, &"raso"), ProvincialMapDataScript.distance_km(&"raso", venta))
	assert_true(Caravan.goes(&"ciudad_caos", venta, Journey.CARAVAN), "La caravana hi para")
	assert_true(Caravan.goes(venta, &"granada", Journey.CARAVAN), "I en torna a sortir")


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
