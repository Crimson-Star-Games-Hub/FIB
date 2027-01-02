@tool
extends McpTestSuite
## Zaragoza jugable: la Ribera, la Aljafería i l'interior de l'Assemblea, la seva descoberta a
## La Estación, la gent de l'Assemblea i els passos entre els uns i els altres.

const Registry := preload("res://scripts/locations/location_registry.gd")
const Library := preload("res://scripts/ambience_sound_library.gd")
const Exit := preload("res://scripts/scene_exit_trigger.gd")
const IDS := ["zaragoza", "zaragoza_aljaferia", "zaragoza_asamblea"]
## Metres entre una arribada i qualsevol pas: menys, i es tornaria a marxar sense voler.
const MIN_FROM_EXIT := 2.5


func suite_name() -> String:
	return "zaragoza"


func _table(id: String) -> Dictionary:
	return (load("res://scripts/ciutats/maqueta_%s.gd" % id) as GDScript).get_script_constant_map()


func test_scenes_use_the_same_tables_as_the_mockups() -> void:
	for id: String in IDS:
		var scene: Node = (load(SceneTransitions.scene_path(id)) as PackedScene).instantiate()
		track(scene)
		assert_eq(scene.scene_file_path, Registry.by_id(id).scene, id)
		assert_eq((scene.get_script() as Script).resource_path, "res://scripts/location_scene.gd", id)
		assert_eq((scene.get_node("World").get("dades") as Script).resource_path, "res://scripts/ciutats/maqueta_%s.gd" % id)
		if id == "zaragoza_asamblea":
			assert_false(scene.has_node("SkyWeather"), "L'Assemblea és un interior")
		else:
			assert_eq(String(scene.get_node("SkyWeather").get("weather_zone")), id)
		for node: String in ["Player", "HUD", "PostProcess", "AmbientLife", "AdvancedLighting"]:
			assert_true(scene.has_node(node), "%s: falta %s" % [id, node])


func test_exits_lead_to_known_arrivals_and_back() -> void:
	var links := {}
	for id: String in IDS:
		var exits: Array = _table(id).get("SORTIDES", [])
		assert_gt(exits.size(), 0, "%s no té cap sortida" % id)
		for row: Array in exits:
			if row[0] == "mapa":
				links["%s>mapa" % id] = true
				continue
			var arrival := SceneTransitions.arrival(row[1])
			assert_false(arrival.is_empty(), "%s: arribada desconeguda %s" % [id, row[1]])
			assert_eq(String(arrival.get("scene", "")), String(row[0]), "%s porta a un altre lloc" % row[1])
			links["%s>%s" % [id, row[0]]] = true
	for pair: Array in [["zaragoza", "zaragoza_aljaferia"], ["zaragoza", "zaragoza_asamblea"]]:
		assert_true(links.has("%s>%s" % pair), "Falta el pas %s > %s" % pair)
		assert_true(links.has("%s>%s" % [pair[1], pair[0]]), "Falta la tornada de %s" % pair[1])
	assert_true(links.has("zaragoza>mapa"), "Hi ha d'haver una porta de camí")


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


func test_world_builds_exits_and_landmark() -> void:
	var world := MaquetaCheck.open_world("zaragoza", Engine.get_main_loop().root)
	var exits := world.get_children().filter(func(n: Node) -> bool: return n.get_script() == Exit)
	assert_eq(exits.size(), 1, "El pas cap a l'Aljafería es travessa caminant")
	var doors := world.get_children().filter(func(n: Node) -> bool: return n is SceneDoor)
	assert_eq(doors.size(), 1, "La porta de l'Asamblea s'obre amb [E]")
	assert_true(world.has_node("PortaCami"))
	assert_eq(world.get_node("FitaViatge").get("location_id"), &"zaragoza")
	world.free()


func test_station_opens_the_route() -> void:
	GameState.start_new_character("Prova Zaragoza", GameState.GENDER_MALE, {})
	assert_false(GameState.is_provincial_location_discovered(&"zaragoza"))
	GameState.discover_provincial_location(&"ciudad_caos")
	assert_true(GameState.discover_provincial_location(&"zaragoza"))
	GameState.inventory.add_vaines(500)
	var trip := Caravan.depart(&"ciudad_caos", &"zaragoza")
	assert_true(bool(trip["ok"]), "Un cop descoberta, la caravana hi ha de portar")
	assert_eq(GameState.take_pending_arrival(), &"fast_travel_zaragoza")
	assert_contains(FileAccess.get_file_as_string("res://scripts/caos_estacion_world.gd"), "FitaViatgeZaragoza")
	GameState.start_new_character("Prova Zaragoza", GameState.GENDER_MALE, {})


## La Clara hi és des que es va tancar l'Embaixada de Ciudad Caos, i l'origen diplomàtic s'hi cobra.
func test_assembly_has_people_and_the_quest_area() -> void:
	var sheet = Registry.by_id("zaragoza_asamblea")
	var spawner: Node = track((load(sheet.people) as GDScript).new())
	var ids: Array = spawner.call("roster").map(func(r: Dictionary) -> String: return r["id"])
	assert_true(ids.has("Clara"))
	assert_eq(sheet.quest_areas[0][0], &"asamblea_cde_zaragoza")
	assert_contains(FileAccess.get_file_as_string("res://quests/origens/origen_diplomatic.json"), "asamblea_cde_zaragoza")


func test_sounds_exist() -> void:
	for id: String in IDS:
		var sounds: Dictionary = Registry.by_id(id).soundscape
		assert_gt((sounds["loops"] as Array).size(), 4, id)
		for row: Array in sounds["loops"]:
			assert_true(Library.POSITIONAL_LOOPS.has(row[0]), "%s: so desconegut %s" % [id, row[0]])
		for row: Array in sounds["calls"]:
			assert_true(Library.CALLS.has(row[0]), "%s: so desconegut %s" % [id, row[0]])


## La palissada de l'Horda arriba fins al mur de la CdE pel costat del campament:
## sense els dos trams del sud quedava un forat de més de sis metres.
func test_camp_palisade_reaches_the_city_wall() -> void:
	var spans: Array[Vector2] = []
	for row: Array in HordaCamp.PIECES:
		if row[0] != "HOR_Empalizada" or float(row[2]) < -106.0:
			continue
		var xf := Transform3D(Basis(Vector3.UP, deg_to_rad(float(row[3]))),
			Vector3(float(row[1]), 5.0, float(row[2])))
		var box := xf * CityKit.bounds("HOR_Empalizada")
		spans.append(Vector2(box.position.z, box.end.z))
	spans.sort()
	assert_gt(spans.size(), 4, "Falten trams de palissada al costat sud del campament")
	for i in range(1, spans.size()):
		assert_true(spans[i].x <= spans[i - 1].y + 0.01,
			"Forat entre dos trams de palissada a z = %.2f" % spans[i].x)
	var wall_xf := Transform3D(Basis(Vector3.UP, PI), Vector3(0.0, 5.0, NorthWall.LINES[0]))
	var wall := wall_xf * CityKit.bounds("CDE_Mur")
	assert_true(spans[-1].y >= wall.position.z - 0.01,
		"La palissada s'acaba a z = %.2f i el mur comença a z = %.2f" % [spans[-1].y, wall.position.z])
	assert_true(spans[-1].y <= wall.end.z,
		"La palissada travessa el mur fins a z = %.2f" % spans[-1].y)
