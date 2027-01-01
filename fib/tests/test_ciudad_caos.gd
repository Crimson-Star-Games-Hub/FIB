@tool
extends McpTestSuite
## Proves de la **Fase 1 de Ciudad Caos**: desbloqueig després de l'epíleg de
## la Successió, carretera i portal a El Raso, ubicació provincial i ruta de
## 2 racions, escena d'El Arrabal amb els seus mòduls, mapa local, paleta,
## títol de zona, fita de viatge, diàlegs i botigues.

const SCENE := "res://scenes/caos_arrabal.tscn"
const SCENE_SCRIPT := "res://scripts/location_scene.gd"
const WORLD := "res://scripts/caos_arrabal_world.gd"
const BUILDER := "res://scripts/caos_arrabal_builder.gd"
const TERRAIN := "res://scripts/caos_arrabal_terrain.gd"
const GATE := "res://scripts/caos_arrabal_gate.gd"
const MARKET := "res://scripts/caos_arrabal_market.gd"
const BUILDINGS := "res://scripts/caos_arrabal_buildings.gd"
const SPAWNER := "res://scripts/caos_arrabal_spawner.gd"
const RASO_CAOS_GATE := "res://scripts/raso_caos_gate.gd"
const HUD_SCRIPT := "res://scripts/hud.gd"
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const ProvincialMapDataScript := preload("res://scripts/provincial_map_data.gd")
const SuccessionRegistryScript := preload("res://scripts/succession_registry.gd")
const ArrabalSpawnerScript := preload("res://scripts/caos_arrabal_spawner.gd")


func suite_name() -> String:
	return "ciudad_caos"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func test_fase1_scripts_and_scene_follow_visual_standard() -> void:
	for path in [SCENE, SCENE_SCRIPT, WORLD, BUILDER, TERRAIN, GATE, MARKET,
			BUILDINGS, SPAWNER, RASO_CAOS_GATE]:
		assert_true(ResourceLoader.exists(path), "Ha d'existir %s" % path)
	var text := _read_text(SCENE)
	for expected in [
		"res://scripts/location_scene.gd", "res://scripts/caos_arrabal_world.gd",
		"res://scripts/caos_arrabal_spawner.gd", "res://scripts/hud.gd",
		"res://scenes/post_process.tscn", 'name="PostProcess"', "sky_dusk.tres",
		'name="ProbeArrabal" type="ReflectionProbe"', "box_projection = true",
		"tonemap_mode = 3", "glow_enabled = true", "ssao_enabled = true",
		"ssil_enabled = true", "fog_enabled = true", "volumetric_fog_enabled = true",
		"shadow_enabled = true", 'zone = "caos_arrabal"',
		'name="DecalPass"', 'name="HeroDressing"', 'name="AmbientLife"',
		'name="AdvancedLighting"', 'name="SkyWeather"', "climate_enabled = true",
		"auto_weather = true", 'weather_zone = "ciudad_caos"', 'name="Player"',
	]:
		assert_contains(text, expected, "Falta '%s' a caos_arrabal.tscn" % expected)
	# Cap script del districte no escampa rutes literals d'escena ni fa servir
	# change_scene_to_file directament.
	for path in [SCENE_SCRIPT, WORLD, BUILDER, TERRAIN, GATE, MARKET, BUILDINGS, SPAWNER]:
		var src := _read_text(path)
		assert_false(src.contains("res://scenes/"), "%s no pot tenir rutes res://scenes/" % path)
		assert_false(src.contains("change_scene_to_file"), "%s ha de passar per LoadingScreen" % path)


func test_epilogue_waits_for_the_player_and_never_moves_them() -> void:
	GameState.start_new_character("Prova Caos", GameState.GENDER_MALE, {})
	assert_eq(DialogueManager.pending_chronicle(), &"", "Un personatge nou no té cap crònica pendent")
	DialogueManager._handle_action("epilogue", {"epilogue": "andres"})
	assert_eq(DialogueManager.pending_chronicle(), &"andres", "La crònica es desa fins que el jugador la llegeix")
	assert_eq(GameState.pending_arrival, &"", "L'epíleg no pot portar el jugador enlloc")
	assert_false(_read_text(HUD_SCRIPT).contains("caos_arrabal"), "El HUD no viatja a Ciudad Caos")
	DialogueManager.clear_pending_chronicle()
	assert_eq(DialogueManager.pending_chronicle(), &"")
	DialogueManager.request_epilogue(&"carlos")
	GameState.start_new_character("Altre", GameState.GENDER_MALE, {})
	assert_eq(DialogueManager.pending_chronicle(), &"")


func test_chronicle_read_away_from_home_says_so() -> void:
	var here := String(SuccessionRegistryScript.epilogue_full_body(&"anarquia", {}))
	var away := String(SuccessionRegistryScript.epilogue_full_body(&"anarquia", {}, true))
	assert_true(away.length() > here.length(), "Lluny d'El Raso, la notícia ha d'arribar d'algú")


func test_gate_and_transitions_are_wired() -> void:
	var raso := _read_text("res://scripts/raso_world.gd")
	for marker in ["raso_caos_gate.gd", "CAOS_GATE_SCRIPT.new(self).build()"]:
		assert_contains(raso, marker, "El Raso ha de muntar la carretera de Ciudad Caos")
	var gate := _read_text(RASO_CAOS_GATE)
	for marker in ["raso_from_ciudad_caos",
			"\"CIUDAD CAOS\"", "\"CONTROL DE ACCESO\"",
			"carretera", "barrera"]:
		assert_contains(gate.to_lower(), marker.to_lower(),
			"La carretera de Ciudad Caos ha de tenir '%s'" % marker)
	for marker in ["required_flag", "caos_desbloquejat"]:
		assert_false(gate.contains(marker), "S'hi ha de poder anar el primer dia, sense acabar la Successió")
	assert_eq(String(SceneTransitionsScript.scene_path("caos_arrabal")), SCENE)
	for arrival_id in [&"caos_arrabal_from_raso",
			&"fast_travel_caos", &"raso_from_ciudad_caos"]:
		assert_true(SceneTransitionsScript.ARRIVALS.has(arrival_id),
			"Falta l'arribada %s" % arrival_id)
	var links := SceneTransitionsScript.PORTAL_LINKS
	var found_link := false
	for link in links:
		if String((link as Dictionary).get("id", "")) == "raso_ciudad_caos":
			found_link = true
	assert_true(found_link, "El portal raso_ciudad_caos ha d'estar a PORTAL_LINKS")


func test_provincial_location_discovery_and_fast_travel() -> void:
	assert_eq(ProvincialMapDataScript.location_for_map_id("caos_arrabal"),
		ProvincialMapDataScript.LOCATION_CAOS)
	assert_eq(ProvincialMapDataScript.location_for_scene_path(SCENE),
		ProvincialMapDataScript.LOCATION_CAOS)
	assert_eq(ProvincialMapDataScript.travel_cost(&"raso", &"ciudad_caos"), 2,
		"El camí entre El Raso i Ciudad Caos ha de costar 2 racions")
	GameState.start_new_character("Viajant", GameState.GENDER_MALE, {})
	assert_false(GameState.is_provincial_location_discovered(&"ciudad_caos"))
	assert_true(GameState.discover_provincial_location(&"ciudad_caos"),
		"Descobrir Ciudad Caos ha de retornar cert el primer cop")
	GameState.force_add_item(ItemDB.racio(), 2)
	var ok := GameState.try_fast_travel(&"raso", &"ciudad_caos")
	assert_true(bool(ok.get("ok", false)), "Amb 2 racions s'ha de poder viatjar a El Raso")
	assert_eq(int(ok.get("cost", 0)), 2, "El viatge ha de costar 2 racions")
	assert_eq(GameState.pending_arrival, &"raso_from_ciudad_caos")
	assert_eq(GameState.inventory.count_of(&"racio"), 0)
	GameState.take_pending_arrival()
	# Tornar a El Raso i viatjar cap a Ciudad Caos.
	GameState.force_add_item(ItemDB.racio(), 2)
	ok = GameState.try_fast_travel(&"ciudad_caos", &"raso")
	assert_true(bool(ok.get("ok", false)), "S'ha de poder viatjar d'El Raso a Ciudad Caos")
	assert_eq(GameState.pending_arrival, &"fast_travel_caos")
	assert_eq(String(ok.get("scene_path", "")), SCENE)


func test_map_registry_palette_and_ambient_configs() -> void:
	assert_eq(MapScreen.map_id_for_scene(SCENE), "caos_arrabal")
	var rooms := MapScreen.rooms_in_map("caos_arrabal")
	var names: Array = []
	for r in rooms:
		names.append(String((r as Dictionary).name))
	for expected in ["Control de la Carretera", "Mercado de la Chapa", "Cobertizo",
			"Barracas del Barranco", "Posada"]:
		assert_true(names.has(expected), "Falta la zona '%s' al mapa de El Arrabal" % expected)
	assert_eq(String(ZoneRegistry.title_for_scene(SCENE)), "CIUDAD CAOS")
	assert_eq(String(ZoneRegistry.card_title(SCENE)), "Ciudad Caos · El Arrabal")
	assert_eq(ZonePalette.palette("caos_arrabal").size(), 6, "La paleta ha de tenir 6 colors")
	assert_eq(ZonePalette.normalize_zone("ciudad_caos"), "caos_arrabal",
		"L'àlies ciudad_caos ha d'apuntar a la paleta d'El Arrabal")
	# Configuracions dels nodes d'ambient a l'escena.
	var decal_script = load("res://scripts/decal_pass.gd")
	var dressing_script = load("res://scripts/hero_dressing.gd")
	var ambient_script = load("res://scripts/ambient_life.gd")
	var lighting_script = load("res://scripts/advanced_lighting.gd")
	assert_true((decal_script.get("ZONE_CONFIG") as Dictionary).has("caos_arrabal"))
	assert_true((dressing_script.get("ZONE_CONFIG") as Dictionary).has("caos_arrabal"))
	var ambient_cfg: Dictionary = ambient_script.get("ZONE_CONFIG")
	assert_true(ambient_cfg.has("caos_arrabal"))
	assert_gt((ambient_cfg["caos_arrabal"].get("dust_centers", []) as Array).size(), 0,
		"El Arrabal ha de tenir pols suspès")
	assert_true(lighting_script.zones().has("caos_arrabal"))
	assert_gt(lighting_script.shaft_count_for("caos_arrabal"), 0,
		"El Arrabal ha de tenir feixos de llum (FogVolume)")
	var sky_script = load("res://scripts/sky_weather.gd")
	var sky_sites: Dictionary = sky_script.get("PUDDLE_ZONE_SITES")
	assert_true(sky_sites.has("ciudad_caos") and (sky_sites["ciudad_caos"] as Array).size() >= 4,
		"El clima de Ciudad Caos ha de tenir bassals al districte")


func test_dialogues_vendors_and_profiles() -> void:
	for id in ["arrabal_mercader", "arrabal_posadera", "arrabal_curandera",
			"arrabal_vecino", "caos_control"]:
		var path := "res://dialogues/%s.json" % id
		assert_true(FileAccess.file_exists(path), "Falta el diàleg %s" % path)
		var parsed: Variant = JSON.parse_string(_read_text(path))
		assert_true(parsed is Dictionary, "El diàleg %s ha de ser JSON vàlid" % id)
		if parsed is Dictionary:
			var dlg: Dictionary = parsed as Dictionary
			assert_eq(String(dlg.get("npc_id", "")), id, "npc_id ha de coincidir a %s" % id)
			assert_true(String(dlg.get("start_node", "")) != "", "Falta start_node a %s" % id)
			var nodes: Dictionary = dlg.get("nodes", {})
			assert_true(nodes.has(String(dlg.get("start_node", ""))),
				"El start_node de %s ha d'existir" % id)
	for vendor_id in [&"arrabal", &"posada"]:
		assert_true(ShopManager.has_vendor(vendor_id), "Falta el venedor %s" % vendor_id)
		for item_id in ShopManager.vendor_def(vendor_id).get("catalog", {}).keys():
			assert_true(ItemDB.by_id(StringName(item_id)) != null,
				"El venedor %s ven un objecte inexistent: %s" % [vendor_id, item_id])
	for role in ["arrabal_mercader", "arrabal_posadera", "arrabal_curandera",
			"arrabal_vecino", "arrabal_vecina"]:
		assert_true(NPC.MODELS.has(role), "Falta el model modular %s" % role)
		assert_true(CharacterStyleLibrary.has_role_profile(role), "Falta el perfil %s" % role)
		var profile := CharacterStyleLibrary.profile_for(role)
		assert_true(ClothingLibrary.ITEMS.has(profile.get("top", &"")),
			"El rol %s ha de tenir una peça de dalt vàlida" % role)
		assert_true(ClothingLibrary.ITEMS.has(profile.get("bottom", &"")),
			"El rol %s ha de tenir una peça de baix vàlida" % role)


func test_generic_neighbours_of_the_arrabal_share_the_generic_name() -> void:
	# Els noms personals són només per als NPCs únics: els quatre veïns, que
	# comparteixen diàleg i no tenen funció pròpia, es diuen tots
	# «Supervivent de Ciudad Caos». Els Mateo, La Encarna i La Tomasa conserven
	# el nom perquè són els serveis únics del districte.
	var spawner: Node = ArrabalSpawnerScript.new()
	var sheets := {}
	for sheet: Dictionary in spawner.call("full_roster"):
		sheets[String(sheet["id"])] = sheet
	spawner.free()
	for id in ["Ciriaco", "Consuelo", "Tobias", "Rosa"]:
		assert_true(sheets.has(id), "Falta la fitxa del veí genèric %s" % id)
		assert_eq(String((sheets[id] as Dictionary).get("display_name", "")),
			"Supervivent de Ciudad Caos",
			"El veí genèric %s s'ha de dir «Supervivent de Ciudad Caos»" % id)
	for id in ["Mateo", "LaEncarna", "LaTomasa"]:
		assert_true(sheets.has(id), "Falta la fitxa de l'NPC únic %s" % id)
		assert_ne(String((sheets[id] as Dictionary).get("display_name", "")),
			"Supervivent de Ciudad Caos",
			"L'NPC únic %s ha de conservar el seu nom propi" % id)
	# El diàleg compartit també s'ha de presentar amb el nom genèric.
	for id in ["arrabal_vecino", "arrabal_vecina"]:
		var dlg: Dictionary = JSON.parse_string(
			_read_text("res://dialogues/%s.json" % id)) as Dictionary
		assert_eq(String(dlg.get("display_name", "")), "Supervivent de Ciudad Caos",
			"El diàleg genèric %s s'ha de dir «Supervivent de Ciudad Caos»" % id)


func test_arrubal_scene_builds_with_required_places() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var packed := load(SCENE) as PackedScene
	assert_true(packed != null, "S'ha de poder carregar caos_arrabal.tscn")
	if packed == null:
		return
	var inst := packed.instantiate()
	inst.set_meta(&"static_batcher_done", true)
	tree.root.add_child(inst)
	track(inst)
	assert_true(inst.get_node_or_null("World") != null, "Falta el node World")
	assert_true(inst.get_node_or_null("World/ControlDeLaCarretera") != null, "Falta el Control de la Carretera")
	assert_true(inst.get_node_or_null("World/ControlDeLaCarretera/FitaViatgeCiutat") != null,
		"Falta la fita de viatge de Ciudad Caos")
	assert_true(inst.get_node_or_null("World/MercadoDeLaChapa/MarquesinaMercado") != null,
		"Falta el mercat amb la seva marquesina")
	assert_true(inst.get_node_or_null("World/EdificisArrabal/Cobertizo/BancFabricacio") != null,
		"Falta el Cobertizo amb el banc de fabricació")
	assert_true(inst.get_node_or_null("World/EdificisArrabal/Posada/PosadaModel") != null,
		"Falta la Posada")
	assert_true(inst.get_node_or_null("World/EdificisArrabal/BarracasDelBarranco") != null,
		"Falten les Barracas del Barranco")
	var spawner := inst.get_node_or_null("ArrabalSpawner")
	assert_true(spawner != null, "Falta l'ArrabalSpawner")
	if spawner != null:
		assert_eq(int(spawner.call("spawned_count")), 7,
			"El Arrabal ha de tenir els 7 NPCs (3 serveis i 4 veïns)")
	var landmark := inst.get_node_or_null("World/ControlDeLaCarretera/FitaViatgeCiutat")
	if landmark != null:
		assert_eq(landmark.get("location_id"), &"ciudad_caos")


func test_arrubal_code_geometry_has_no_coplanar_conflicts() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var packed := load(SCENE) as PackedScene
	if packed == null:
		assert_true(false, "No es pot carregar caos_arrabal.tscn")
		return
	var inst := packed.instantiate()
	inst.set_meta(&"static_batcher_done", true)
	tree.root.add_child(inst)
	track(inst)
	var world := inst.get_node_or_null("World")
	if world == null:
		assert_true(false, "Falta el node World")
		return
	_hide_non_code_nodes(world)
	var conflicts: Array = ZfightGuard.find_conflicts(inst, {
		"ignore_same_material": true,
		"exclude_names": ["HUD"],
		"max_conflicts": 12,
	})
	assert_eq(conflicts.size(), 0,
		"La geometria de codi d'El Arrabal no pot tenir cares coplanars entre materials diferents")


func _hide_non_code_nodes(node: Node) -> void:
	if node is Node3D:
		var n3 := node as Node3D
		var node_name := String(n3.name)
		var skip := n3.has_meta(&"fib_asset") or node_name.begins_with("Hero_") \
			or node_name.begins_with("@") or n3.get_script() != null
		if skip:
			n3.visible = false
			return
	for c in node.get_children():
		_hide_non_code_nodes(c)
