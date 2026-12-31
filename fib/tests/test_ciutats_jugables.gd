@tool
extends McpTestSuite
## Puerto Hundido, M-Zero i Barcelona jugables: escenes, passos, descoberta i viatge.

const Registry := preload("res://scripts/locations/location_registry.gd")
const Library := preload("res://scripts/ambience_sound_library.gd")
const IDS := [
	"puerto_hundido", "puerto_hundido_cauce", "puerto_hundido_dique", "puerto_hundido_llotja",
	"m_zero", "m_zero_monumental", "m_zero_metro",
	"barcelona", "barcelona_vella", "barcelona_port", "barcelona_montjuic", "barcelona_metro",
]
const INTERIORS := ["puerto_hundido_llotja", "m_zero_metro", "barcelona_metro"]
## Ciutat: [des d'on s'hi va, racions, escena on hi ha la fita que la descobreix].
const TRIPS := {
	&"puerto_hundido": [&"ciudad_caos", 2, "res://scripts/caos_estacion_world.gd"],
	&"m_zero": [&"ciudad_caos", 4, "res://scripts/caos_estacion_world.gd"],
	&"barcelona": [&"puerto_hundido", 3, "res://scripts/ciutats/maqueta_puerto_hundido_dique.gd"],
}
## Metres entre una arribada i qualsevol pas: menys, i es tornaria a marxar sense voler.
const MIN_FROM_EXIT := 2.5


func suite_name() -> String:
	return "ciutats_jugables"


func _table(id: String) -> Dictionary:
	return (load("res://scripts/ciutats/maqueta_%s.gd" % id) as GDScript).get_script_constant_map()


func test_scenes_use_the_same_tables_as_the_mockups() -> void:
	for id: String in IDS:
		var scene: Node = (load(SceneTransitions.scene_path(id)) as PackedScene).instantiate()
		track(scene)
		assert_eq((scene.get_node("World").get("dades") as Script).resource_path, "res://scripts/ciutats/maqueta_%s.gd" % id)
		if id in INTERIORS:
			assert_false(scene.has_node("SkyWeather"), "%s és un interior" % id)
		else:
			assert_eq(String(scene.get_node("SkyWeather").get("weather_zone")), id)
		for node: String in ["Player", "HUD", "PostProcess", "AmbientLife", "AdvancedLighting"]:
			assert_true(scene.has_node(node), "%s: falta %s" % [id, node])


func test_exits_lead_to_known_arrivals_and_back() -> void:
	var links := {}
	for id: String in IDS:
		for row: Array in _table(id).get("SORTIDES", []):
			if row[0] == "mapa":
				links["%s>mapa" % id] = true
				continue
			var arrival := SceneTransitions.arrival(row[1])
			assert_eq(String(arrival.get("scene", "")), String(row[0]), "%s: %s" % [id, row[1]])
			links["%s>%s" % [id, row[0]]] = true
	for id: String in IDS:
		var city: String = "puerto_hundido" if id.begins_with("puerto") else ("m_zero" if id.begins_with("m_") else "barcelona")
		if id != city:
			assert_true(links.has("%s>%s" % [city, id]), "No es pot anar a %s" % id)
			assert_true(links.has("%s>%s" % [id, city]), "No es pot tornar de %s" % id)
	for link: String in ["puerto_hundido>mapa", "m_zero>mapa", "barcelona_port>puerto_hundido_dique"]:
		assert_true(links.has(link), "Falta la sortida %s" % link)


func test_arrivals_are_inside_and_away_from_exits() -> void:
	for id: String in IDS:
		var data := _table(id)
		var lim: Array = data["LIMITS"]
		var bounds: Dictionary = Registry.by_id(id).map["bounds"]
		for arrival_id: String in Registry.by_id(id).arrivals:
			var at: Vector3 = Registry.by_id(id).arrivals[arrival_id]["position"]
			assert_true(absf(at.x) < lim[0] and at.z > lim[1] and at.z < lim[2], "%s fora dels límits" % arrival_id)
			assert_true(at.x > bounds["x0"] and at.x < bounds["x1"] and at.z > bounds["z0"] and at.z < bounds["z1"], "%s fora del plànol" % arrival_id)
			for row: Array in data["SORTIDES"]:
				var box := Rect2(row[3] - row[6] * 0.5, row[5] - row[7] * 0.5, row[6], row[7]).grow(MIN_FROM_EXIT)
				assert_false(box.has_point(Vector2(at.x, at.z)), "%s és damunt del pas cap a %s" % [arrival_id, row[0]])


func test_each_city_is_discovered_and_reached() -> void:
	for city: StringName in TRIPS:
		var trip: Array = TRIPS[city]
		GameState.start_new_character("Prova ciutats", GameState.GENDER_MALE, {})
		assert_false(GameState.is_provincial_location_discovered(city))
		for known: StringName in [&"ciudad_caos", &"puerto_hundido", city]:
			GameState.discover_provincial_location(known)
		GameState.force_add_item(ItemDB.racio(), trip[1])
		var result := GameState.try_fast_travel(city, trip[0])
		assert_true(bool(result.get("ok", false)), "%s: no s'hi pot viatjar" % city)
		assert_eq(int(result.get("cost", 0)), trip[1], String(city))
		assert_eq(GameState.take_pending_arrival(), StringName("fast_travel_%s" % city))
		assert_contains(FileAccess.get_file_as_string(trip[2]), String(city))
	GameState.start_new_character("Prova ciutats", GameState.GENDER_MALE, {})


func test_sounds_exist() -> void:
	for id: String in IDS:
		var sounds: Dictionary = Registry.by_id(id).soundscape
		assert_gt((sounds["loops"] as Array).size(), 4, id)
		for row: Array in sounds["loops"]:
			assert_true(Library.POSITIONAL_LOOPS.has(row[0]), "%s: so desconegut %s" % [id, row[0]])
		for row: Array in sounds["calls"]:
			assert_true(Library.CALLS.has(row[0]), "%s: so desconegut %s" % [id, row[0]])
