@tool
extends McpTestSuite
## Hospital Universitari de Terrassa: campus exterior i interior, el pas entre
## tots dos, la sortida al mapa i el descobriment lligat al de Barcelona.

const Registry := preload("res://scripts/locations/location_registry.gd")
const Library := preload("res://scripts/ambience_sound_library.gd")
const ProvincialMapDataScript := preload("res://scripts/provincial_map_data.gd")
const IDS := ["hospital_universitari", "hospital_universitari_interior"]
## Metres entre una arribada i qualsevol pas: menys, i es tornaria a marxar sense voler.
const MIN_FROM_EXIT := 2.5
## Kit `HUT_` (del PR 33): trams de façana de 8 m, terrat a 14,4 m.
const BAY := 8.0
const ROOF := 14.4
## La façana pot sortir uns mil·límetres de la graella: el generador infla les peces.
const SLACK := 0.03


func suite_name() -> String:
	return "hospital_universitari"


func _table(id: String) -> Dictionary:
	return (load("res://scripts/ciutats/maqueta_%s.gd" % id) as GDScript).get_script_constant_map()


func test_scenes_use_the_same_tables_as_the_mockups() -> void:
	for id: String in IDS:
		var scene: Node = (load(SceneTransitions.scene_path(id)) as PackedScene).instantiate()
		track(scene)
		assert_eq(scene.scene_file_path, Registry.by_id(id).scene, id)
		assert_eq((scene.get_script() as Script).resource_path, "res://scripts/location_scene.gd", id)
		assert_eq((scene.get_node("World").get("dades") as Script).resource_path, "res://scripts/ciutats/maqueta_%s.gd" % id)
		if id == "hospital_universitari_interior":
			assert_false(scene.has_node("SkyWeather"), "L'interior no té cel")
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
	assert_true(links.has("hospital_universitari>hospital_universitari_interior"), "Falta el pas cap a l'interior")
	assert_true(links.has("hospital_universitari_interior>hospital_universitari"), "Falta la tornada a l'exterior")
	assert_true(links.has("hospital_universitari>mapa"), "Hi ha d'haver una porta de camí")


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


func test_it_belongs_to_the_barcelona_province_and_is_discovered_with_it() -> void:
	assert_true(ProvincialMapDataScript.same_province(&"barcelona", &"hospital_universitari"))
	assert_eq(ProvincialMapDataScript.travel_cost(&"barcelona", &"hospital_universitari"), 1,
		"De Barcelona a l'hospital hi ha una ració")
	GameState.start_new_character("Prova hospital", GameState.GENDER_MALE, {})
	assert_false(GameState.is_provincial_location_discovered(&"hospital_universitari"))
	GameState.discover_provincial_location(&"barcelona")
	assert_true(GameState.is_provincial_location_discovered(&"hospital_universitari"),
		"En descobrir Barcelona es descobreix l'hospital")
	GameState.start_new_character("Prova hospital", GameState.GENDER_MALE, {})


func test_an_old_save_with_barcelona_sees_the_hospital() -> void:
	# Partida desada abans que existís l'hospital: Barcelona hi és, ell no.
	GameState.start_new_character("Prova hospital", GameState.GENDER_MALE, {})
	GameState._provincial_locations = {"raso": true, "barcelona": true}
	assert_true(GameState.is_provincial_location_discovered(&"hospital_universitari"),
		"Amb Barcelona descoberta, l'hospital també hi és en una partida vella")
	assert_true(bool(GameState.provincial_discovered_locations().get("hospital_universitari", false)),
		"El mapa provincial el rep com a descobert (amb nom)")
	GameState.start_new_character("Prova hospital", GameState.GENDER_MALE, {})
	assert_false(GameState.is_provincial_location_discovered(&"hospital_universitari"),
		"En un personatge nou, sense Barcelona, l'hospital no hi és")


func test_people_are_generic_and_the_dialogue_exists() -> void:
	assert_true(ResourceLoader.exists("res://dialogues/hospital_universitari.json"))
	for id: String in IDS:
		var people: String = Registry.by_id(id).people
		assert_false(people.is_empty(), "%s sense spawner de gent" % id)
		var spawner: Node = (load(people) as GDScript).new()
		track(spawner)
		var roster: Array = spawner.roster()
		assert_gt(roster.size(), 0, "%s sense ningú" % id)
		var seen := {}
		for npc: Dictionary in roster:
			assert_false(seen.has(String(npc["id"])), "%s: id repetit %s" % [id, npc["id"]])
			seen[String(npc["id"])] = true
			assert_eq(String(npc["dialogue_id"]), "hospital_universitari")


func test_sounds_exist() -> void:
	for id: String in IDS:
		var sounds: Dictionary = Registry.by_id(id).soundscape
		assert_gt((sounds["loops"] as Array).size(), 4, id)
		for row: Array in sounds["loops"]:
			assert_true(Library.POSITIONAL_LOOPS.has(row[0]), "%s: so desconegut %s" % [id, row[0]])
		for row: Array in sounds["calls"]:
			assert_true(Library.CALLS.has(row[0]), "%s: so desconegut %s" % [id, row[0]])


# --- Kit `HUT_` (assets del PR 33, de Claude): mòduls, entrada i rètols --------------------
func test_facade_modules_tile_every_eight_metres() -> void:
	for row: Array in [["HUT_Facana", 1], ["HUT_FacanaVella", 1], ["HUT_Entrada", 2], ["HUT_Coberta", 1], ["HUT_CobertaTecnica", 1]]:
		var box := CityKit.bounds(row[0])
		assert_true(absf(box.size.x - BAY * int(row[1])) < SLACK, "%s fa %.3f m d'ample" % [row[0], box.size.x])
		assert_true(absf(box.get_center().x) < SLACK, "%s no és centrat" % row[0])


func test_facades_and_entrance_share_the_same_height() -> void:
	var top := CityKit.bounds("HUT_Facana").end.y
	assert_true(top > ROOF, "L'ampit ha de passar del terrat")
	for asset: String in ["HUT_FacanaVella", "HUT_Entrada"]:
		assert_true(absf(CityKit.bounds(asset).end.y - top) < SLACK, "%s no té la mateixa alçada" % asset)
	assert_true(CityKit.bounds("HUT_Cantonada").end.y > top, "La cantonada ha de tapar el cap de l'ampit")


## Del carrer a cada porta, per sota la marquesina, ha de passar una persona amb una llitera al costat.
func test_the_way_in_is_clear_under_the_canopy() -> void:
	var doors := CityKit.anchors("HUT_Entrada", "door")
	assert_eq(doors.size(), 2, "L'entrada té dues portes dobles")
	for door in doors:
		assert_true(float(door["width"]) >= 2.0, "La porta doble ha de deixar passar una llitera")
		var from: Vector3 = door["position"]
		var corridor := AABB(Vector3(from.x - 0.9, 0.1, 0.05), Vector3(1.8, 3.2, 7.0))
		for raw: Array in CityKit.catalog()["HUT_Entrada"]["solids"]:
			var size := Vector3(raw[3], raw[4], raw[5])
			assert_false(AABB(Vector3(raw[0], raw[1], raw[2]) - size * 0.5, size).intersects(corridor),
				"Una col·lisió tapa el camí de la porta x = %.2f" % from.x)


func test_signs_carry_their_painted_face() -> void:
	for asset: String in ["HUT_Placa", "HUT_Totem"]:
		var mat := CityMaterialLibrary.get_material("MAT_KcHut" + asset.trim_prefix("HUT_")) as StandardMaterial3D
		assert_true(mat != null, "%s no té material de rètol" % asset)
		if mat == null:
			continue
		assert_true(mat.albedo_texture != null and mat.normal_texture != null and mat.roughness_texture != null,
			"El rètol de %s ha de ser PBR" % asset)
		# La textura no es pot deformar: la cara i la imatge han de tenir la mateixa proporció.
		var box := CityKit.bounds(asset)
		var face := Vector2(3.2, 0.8) if asset == "HUT_Placa" else Vector2(1.6, 3.2)
		assert_true(box.size.x >= face.x and box.size.y >= face.y, "%s és més petit que la seva cara" % asset)
		assert_true(absf(mat.albedo_texture.get_size().aspect() - face.aspect()) < 0.01, "%s deforma el text" % asset)


func test_stretcher_fits_through_the_doors_and_a_ward() -> void:
	var box := CityKit.bounds("HUT_Llitera")
	assert_true(box.size.x < 1.0, "La llitera ha de passar per una fulla de porta (%.2f m)" % box.size.x)
	assert_true(box.size.y > 1.9 and box.size.y < 2.3, "El pal de sèrum no pot tocar el sostre")
