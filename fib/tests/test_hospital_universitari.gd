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
## Hospital genèric (`HOS_`): trams de façana de 8 m, terrat a 14,4 m.
const BAY := 8.0
const ROOF := 14.4
## Hospital de Terrassa (`HUT_`): trams de tota la fondària i terrat a 33,1 m.
const DEPTH := 14.0
const HUT_ROOF := 33.1
## Peça -> amplada. Totes es posen en fila i han de quadrar.
const ROW := {"HUT_Tram": 8.0, "HUT_TramVell": 8.0, "HUT_TramEsfondrat": 8.0, "HUT_Escala": 4.0, "HUT_Testera": 4.0, "HUT_TesteraEsfondrada": 4.0}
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
			# Tothom parla igual, tret de la Doctora Vila (missions principals).
			assert_eq(String(npc["dialogue_id"]), "hospital_doctora" if npc["id"] == "DoctoraVila" else "hospital_universitari")


func test_sounds_exist() -> void:
	for id: String in IDS:
		var sounds: Dictionary = Registry.by_id(id).soundscape
		assert_gt((sounds["loops"] as Array).size(), 4, id)
		for row: Array in sounds["loops"]:
			assert_true(Library.POSITIONAL_LOOPS.has(row[0]), "%s: so desconegut %s" % [id, row[0]])
		for row: Array in sounds["calls"]:
			assert_true(Library.CALLS.has(row[0]), "%s: so desconegut %s" % [id, row[0]])


# --- Hospital genèric `HOS_`: el primer kit, per a qualsevol hospital inventat ----------------
func test_facade_modules_tile_every_eight_metres() -> void:
	for row: Array in [["HOS_Facana", 1], ["HOS_FacanaVella", 1], ["HOS_Entrada", 2], ["HOS_Coberta", 1], ["HOS_CobertaTecnica", 1]]:
		var box := CityKit.bounds(row[0])
		assert_true(absf(box.size.x - BAY * int(row[1])) < SLACK, "%s fa %.3f m d'ample" % [row[0], box.size.x])
		assert_true(absf(box.get_center().x) < SLACK, "%s no és centrat" % row[0])


func test_facades_and_entrance_share_the_same_height() -> void:
	var top := CityKit.bounds("HOS_Facana").end.y
	assert_true(top > ROOF, "L'ampit ha de passar del terrat")
	for asset: String in ["HOS_FacanaVella", "HOS_Entrada"]:
		assert_true(absf(CityKit.bounds(asset).end.y - top) < SLACK, "%s no té la mateixa alçada" % asset)
	assert_true(CityKit.bounds("HOS_Cantonada").end.y > top, "La cantonada ha de tapar el cap de l'ampit")


## El genèric no pot dur el nom de cap hospital: només l'ancoratge on posar-l'hi.
func test_the_generic_hospital_has_no_name() -> void:
	assert_eq(CityKit.anchors("HOS_Entrada", "sign").size(), 1, "Cal un lloc on posar el nom")
	var source := FileAccess.get_file_as_string("res://assets/models/hospital_universitari_source/hos_edifici.py")
	assert_false(source.contains("Terrassa") or source.contains("words("), "El kit genèric no pot portar cap rètol escrit")


# --- Hospital de Terrassa `HUT_` ----------------------------------------------------------------
func test_blocks_line_up_and_share_roof_and_depth() -> void:
	for asset: String in ROW:
		var box := CityKit.bounds(asset)
		assert_true(absf(box.size.x - float(ROW[asset])) < 0.1, "%s fa %.3f m d'ample" % [asset, box.size.x])
		assert_true(box.position.z < -DEPTH + 0.05 and box.end.z > -0.05, "%s no arriba d'una façana a l'altra" % asset)
		if not asset.contains("Esfondra"):
			assert_true(box.end.y > HUT_ROOF and box.end.y < HUT_ROOF + 1.2, "%s no té l'alçada del bloc" % asset)


func test_the_scene_rows_leave_no_gap_between_blocks() -> void:
	var spans: Array[Vector2] = []
	for row: Array in _table("hospital_universitari")["PECES"]:
		if ROW.has(row[0]):
			var half := float(ROW[row[0]]) * 0.5
			spans.append(Vector2(float(row[1]) - half, float(row[1]) + half))
	spans.sort()
	assert_gt(spans.size(), 8, "El bloc ha de ser llarg com el de debò")
	for i in range(1, spans.size()):
		assert_true(absf(spans[i].x - spans[i - 1].y) < 0.001, "Forat o encavalcament al bloc, a x = %.2f" % spans[i].x)


## Del carrer a cada porta, per sota del cos d'aletes, ha de passar una persona amb una llitera al costat.
func test_the_way_in_is_clear_under_the_podium() -> void:
	for asset: String in ["HUT_Podi", "HOS_Entrada"]:
		var doors := CityKit.anchors(asset, "door")
		assert_eq(doors.size(), 2, "%s té dues portes dobles" % asset)
		for door in doors:
			assert_true(float(door["width"]) >= 2.0, "La porta doble ha de deixar passar una llitera")
			var from: Vector3 = door["position"]
			var corridor := AABB(Vector3(from.x - 0.9, 0.1, from.z + 0.25), Vector3(1.8, 3.2, 7.0))
			for raw: Array in CityKit.catalog()[asset]["solids"]:
				var size := Vector3(raw[3], raw[4], raw[5])
				assert_false(AABB(Vector3(raw[0], raw[1], raw[2]) - size * 0.5, size).intersects(corridor),
					"%s: una col·lisió tapa el camí de la porta x = %.2f" % [asset, from.x])


## La bandera és una tela pintada (groga amb l'emblema) i la mou el mateix vent que les altres.
func test_terra_lliure_flag_waves_like_the_others() -> void:
	var mat := CityMaterialLibrary.get_material("MAT_KcClothTerraLliure") as ShaderMaterial
	assert_true(mat != null, "La bandera no té material")
	if mat == null:
		return
	assert_true(mat.get_shader_parameter("grain_uv"), "El dibuix s'ha de llegir per les UV de la tela")
	var face := mat.get_shader_parameter("albedo_tex") as Texture2D
	assert_true(absf(face.get_size().aspect() - 1.25) < 0.01, "La bandera fa 5:4, com l'original")
	for asset: String in ["HUT_Bandera", "HUT_BanderaTerrat"]:
		var root := Node3D.new()
		track(root)
		var node := CityKit.spawn(root, asset, Vector3.ZERO, 0.0, false)
		assert_eq(FlagWind.animate(node), 1, "%s ha de tenir un drap que es mou" % asset)
		var cloth := node.find_child("Drap", true, false) as MeshInstance3D
		assert_true(cloth != null, "%s no té drap" % asset)
		if cloth == null:
			continue
		var moving := cloth.get_surface_override_material(0) as ShaderMaterial
		assert_eq(moving.get_shader_parameter("sway_mode"), 4, "Va clavada al pal, no penjada")
		assert_gt(float(moving.get_shader_parameter("sway_strength")), 0.0)
		assert_eq(moving.get_shader_parameter("albedo_tex"), face, "En moure's no pot perdre el dibuix")
		var arrays := cloth.mesh.surface_get_arrays(0)
		assert_true(arrays[Mesh.ARRAY_TEX_UV] != null and arrays[Mesh.ARRAY_TANGENT] != null, "Sense UV ni tangents no s'hi veu l'emblema")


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
