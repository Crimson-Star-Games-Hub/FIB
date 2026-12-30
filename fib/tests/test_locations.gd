extends McpTestSuite
## Registre d'ubicacions: cada fitxa de `scripts/locations/` ha d'estar completa
## i enllaçada, i cap porta no pot demanar una arribada que no existeixi.

const Registry := preload("res://scripts/locations/location_registry.gd")
const LocationDef := preload("res://scripts/locations/location_def.gd")
const LOCATIONS_DIR := "res://scripts/locations/"
const NOT_LOCATIONS: Array[String] = ["location_def.gd", "location_registry.gd"]
const AMBIENCES: Array[StringName] = [&"interior", &"exterior", &"city", &"factory", &"bunker"]


func suite_name() -> String:
	return "locations"


func test_every_file_is_registered() -> void:
	var registered: Array = Registry.LOCATION_SCRIPTS.map(
		func(script: GDScript) -> String: return script.resource_path.get_file())
	for file in DirAccess.get_files_at(LOCATIONS_DIR):
		if file.ends_with(".gd") and not NOT_LOCATIONS.has(file):
			assert_true(registered.has(file), "%s no és a LOCATION_SCRIPTS" % file)
	for def: LocationDef in Registry.all():
		assert_true(registered.has(def.id + ".gd"),
			"L'id '%s' ha de coincidir amb el nom del fitxer" % def.id)


func test_every_location_is_complete() -> void:
	var seen := {}
	for def: LocationDef in Registry.all():
		for field: String in ["id", "scene", "zone"]:
			var key := "%s:%s" % [field, def.get(field)]
			assert_false(seen.has(key), "%s repetit" % key)
			seen[key] = true
		assert_true(ResourceLoader.exists(def.scene), "%s: no existeix %s" % [def.id, def.scene])
		for field: String in ["title", "card_title", "zone", "map",
				"palette", "light_projector", "ambient_life", "decals", "dressing"]:
			assert_false(def.get(field).is_empty(), "%s: falta el camp '%s'" % [def.id, field])
		assert_true(AMBIENCES.has(def.ambience), "%s: ambient desconegut" % def.id)
		assert_false((def.map.get("rooms", []) as Array).is_empty(), "%s: mapa sense sales" % def.id)
		assert_eq(Registry.by_scene(def.scene), def, "%s: cerca per escena" % def.id)
		assert_eq(Registry.by_id(def.id), def, "%s: cerca per id" % def.id)


func test_arrivals_and_portals_are_linked() -> void:
	var total := 0
	for def: LocationDef in Registry.all():
		total += def.arrivals.size()
		if def.default_arrival != &"":
			assert_true(def.arrivals.has(String(def.default_arrival)),
				"%s: default_arrival no és una arribada seva" % def.id)
		for arrival_id: String in def.arrivals:
			assert_true(def.arrivals[arrival_id].get("position") is Vector3, "%s sense posició" % arrival_id)
		for link: Dictionary in def.portals:
			assert_eq(String(link["b"]["map"]), def.id, "El costat b del portal ha de ser %s" % def.id)
			assert_true(Registry.by_id(String(link["a"]["map"])) != null,
				"El portal %s surt d'un mapa desconegut" % link["id"])
	assert_eq(Registry.arrivals().size(), total, "Hi ha un id d'arribada repetit")


func test_doors_ask_for_known_arrivals() -> void:
	var regex := RegEx.create_from_string("arrival_id = &\"(\\w+)\"")
	var found := 0
	for file in DirAccess.get_files_at("res://scripts/"):
		if not file.ends_with(".gd"):
			continue
		for result in regex.search_all(FileAccess.get_file_as_string("res://scripts/" + file)):
			found += 1
			assert_false(SceneTransitions.arrival(StringName(result.get_string(1))).is_empty(),
				"%s demana l'arribada desconeguda '%s'" % [file, result.get_string(1)])
	assert_gt(found, 20, "S'haurien de trobar les portes del joc")


func test_scene_paths_live_only_in_locations() -> void:
	for file in DirAccess.get_files_at("res://scripts/"):
		if not file.ends_with(".gd"):
			continue
		var text := FileAccess.get_file_as_string("res://scripts/" + file)
		for def: LocationDef in Registry.all():
			assert_false(text.contains(def.scene), "%s té escrita la ruta %s" % [file, def.scene])


func test_unknown_scene_falls_back() -> void:
	assert_true(Registry.by_scene("res://scenes/no_existeix.tscn") == null)
	assert_true(Registry.by_scene("") == null, "Una ruta buida no és cap ubicació")
	assert_eq(MapScreen.map_id_for_scene("res://scenes/no_existeix.tscn"), MapScreen.DEFAULT_MAP)


func test_place_player_uses_the_arrival() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var host := Node3D.new()
	var player := Node3D.new()
	host.add_child(player)
	tree.root.add_child(host)
	track(host)
	# Es posa el primer del grup perquè no el tapi cap altre jugador de proves.
	for other in tree.get_nodes_in_group("player"):
		other.remove_from_group("player")
	player.add_to_group("player")
	GameState.set_pending_arrival(&"motel_from_raso")
	assert_true(SceneTransitions.apply_pending_arrival(host), "S'ha d'aplicar l'arribada pendent")
	assert_eq(player.global_position, Vector3(-17.0, 0.2, 0.0))
	assert_eq(GameState.pending_arrival, &"", "L'arribada s'ha de consumir")
	assert_false(SceneTransitions.place_player(host, &"no_existeix"), "Una arribada desconeguda no mou ningú")
	player.remove_from_group("player")
