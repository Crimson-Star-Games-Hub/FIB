extends McpTestSuite
## Proves de la **Fase 2 de Ciudad Caos**: El Casco Viejo (exterior), l'Hospital
## de la Caritat (interior dels Jesuïtes) i El Coso (interior de la Horda), amb
## els portals des d'El Arrabal, les arribades, el mapa local, la paleta, els
## diàlegs, el venedor, els perfils de personatge i l'efecte de relació.

const CASCO_SCENE := "res://scenes/caos_casco.tscn"
const CARIDAD_SCENE := "res://scenes/caos_caridad.tscn"
const COSO_SCENE := "res://scenes/caos_coso.tscn"
const ARRABAL_SCENE := "res://scenes/caos_arrabal.tscn"
const CASCO_SCENE_SCRIPT := "res://scripts/caos_casco_scene.gd"
const CASCO_WORLD := "res://scripts/caos_casco_world.gd"
const CASCO_BUILDER := "res://scripts/caos_casco_builder.gd"
const CASCO_TERRAIN := "res://scripts/caos_casco_terrain.gd"
const CASCO_GATE := "res://scripts/caos_casco_gate.gd"
const CASCO_CATHEDRAL := "res://scripts/caos_casco_cathedral.gd"
const CASCO_BARRIOS := "res://scripts/caos_casco_barrios.gd"
const CASCO_SPAWNER := "res://scripts/caos_casco_spawner.gd"
const CARIDAD_SCENE_SCRIPT := "res://scripts/caos_caridad_scene.gd"
const CARIDAD_WORLD := "res://scripts/caos_caridad_world.gd"
const CARIDAD_SPAWNER := "res://scripts/caos_caridad_spawner.gd"
const COSO_SCENE_SCRIPT := "res://scripts/caos_coso_scene.gd"
const COSO_WORLD := "res://scripts/caos_coso_world.gd"
const COSO_SPAWNER := "res://scripts/caos_coso_spawner.gd"
const DISTRICT_TERRAIN := "res://scripts/caos_district_terrain.gd"
const ARRABAL_BUILDINGS := "res://scripts/caos_arrabal_buildings.gd"
const HUD_SCRIPT := "res://scripts/hud.gd"

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")


func suite_name() -> String:
	return "caos_casco"


func setup() -> void:
	GameState.first_mission = false
	GameState.modal_open = false


func teardown() -> void:
	GameState.modal_open = false


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func test_fase2_scripts_and_scenes_follow_visual_standard() -> void:
	for path in [CASCO_SCENE, CARIDAD_SCENE, COSO_SCENE, CASCO_SCENE_SCRIPT,
			CASCO_WORLD, CASCO_BUILDER, CASCO_TERRAIN, CASCO_GATE, CASCO_CATHEDRAL,
			CASCO_BARRIOS, CASCO_SPAWNER, CARIDAD_SCENE_SCRIPT, CARIDAD_WORLD,
			CARIDAD_SPAWNER, COSO_SCENE_SCRIPT, COSO_WORLD, COSO_SPAWNER,
			DISTRICT_TERRAIN]:
		assert_true(ResourceLoader.exists(path), "Ha d'existir %s" % path)
	var casco_text := _read_text(CASCO_SCENE)
	for expected in [
		"res://scripts/caos_casco_scene.gd", "res://scripts/caos_casco_world.gd",
		"res://scripts/caos_casco_spawner.gd", "res://scripts/hud.gd",
		"res://scenes/post_process.tscn", 'name="PostProcess"', "sky_dusk.tres",
		'name="ProbeCasco" type="ReflectionProbe"', "box_projection = true",
		"tonemap_mode = 3", "glow_enabled = true", "ssao_enabled = true",
		"ssil_enabled = true", "fog_enabled = true", "volumetric_fog_enabled = true",
		"shadow_enabled = true", 'zone = "caos_casco"',
		'name="DecalPass"', 'name="HeroDressing"', 'name="AmbientLife"',
		'name="AdvancedLighting"', 'name="SkyWeather"', "climate_enabled = true",
		"auto_weather = true", 'weather_zone = "casco"', 'name="Player"',
	]:
		assert_contains(casco_text, expected, "Falta '%s' a caos_casco.tscn" % expected)
	for spec in [[CARIDAD_SCENE, "caos_caridad", "sky_night.tres", "hospital de la caridad"],
			[COSO_SCENE, "caos_coso", "sky_night.tres", "el coso"]]:
		var text := _read_text(String(spec[0]))
		for expected in ["res://scenes/post_process.tscn", 'name="PostProcess"',
				String(spec[2]), "tonemap_mode = 3", "glow_enabled = true",
				"ssao_enabled = true", "ssil_enabled = true", "fog_enabled = true",
				"volumetric_fog_enabled = true", "shadow_enabled = true",
				'zone = "%s"' % String(spec[1]), 'name="DecalPass"',
				'name="HeroDressing"', 'name="AmbientLife"',
				'name="AdvancedLighting"', 'name="Player"']:
			assert_contains(text, expected,
				"Falta '%s' a %s" % [expected, String(spec[0])])
	# Cap script dels districtes no escampa rutes d'escena ni canvia d'escena
	# directament: tot passa per SceneTransitions/LoadingScreen.
	for path in [CASCO_SCENE_SCRIPT, CASCO_WORLD, CASCO_BUILDER, CASCO_TERRAIN,
			CASCO_GATE, CASCO_CATHEDRAL, CASCO_BARRIOS, CASCO_SPAWNER,
			CARIDAD_SCENE_SCRIPT, CARIDAD_WORLD, CARIDAD_SPAWNER,
			COSO_SCENE_SCRIPT, COSO_WORLD, COSO_SPAWNER]:
		var src := _read_text(path)
		assert_false(src.contains("res://scenes/"), "%s no pot tenir rutes res://scenes/" % path)
		assert_false(src.contains("change_scene_to_file"),
			"%s ha de passar per LoadingScreen" % path)
	# La paleta del Casco és arquitectura de pedra, estuc i teula (PBR real).
	var barrios_src := _read_text(CASCO_BARRIOS)
	assert_contains(barrios_src, "HOSPITAL DE LA CARIDAD", "Falta el rètol de l'Hospital")
	assert_contains(barrios_src, "PLAZA DE TOROS", "Falta el rètol de la plaça de toros")
	assert_contains(_read_text(CASCO_GATE), "CASCO VIEJO", "Falta el rètol del portal")
	assert_contains(_read_text(CASCO_GATE), "ENSANCHE", "Falta el rètol del pas a l'Ensanche")


func test_transitions_and_arrabal_portal_are_open() -> void:
	assert_eq(String(SceneTransitionsScript.scene_path("caos_casco")), CASCO_SCENE)
	assert_eq(String(SceneTransitionsScript.scene_path("caos_caridad")), CARIDAD_SCENE)
	assert_eq(String(SceneTransitionsScript.scene_path("caos_coso")), COSO_SCENE)
	for arrival_id in [&"caos_casco_from_arrabal", &"caos_arrabal_from_casco",
			&"caos_caridad_from_casco", &"caos_casco_from_caridad",
			&"caos_coso_from_casco", &"caos_casco_from_coso"]:
		assert_true(SceneTransitionsScript.ARRIVALS.has(arrival_id),
			"Falta l'arribada %s" % arrival_id)
	var link_ids := []
	for link in SceneTransitionsScript.PORTAL_LINKS:
		link_ids.append(String((link as Dictionary).get("id", "")))
	for id in ["arrabal_casco", "casco_caridad", "casco_coso"]:
		assert_true(link_ids.has(id), "Falta el portal %s a PORTAL_LINKS" % id)
	var buildings := _read_text(ARRABAL_BUILDINGS)
	assert_contains(buildings, "PortalAlCascoViejo",
		"El portal nord d'El Arrabal ha d'estar obert cap al Casco Viejo")
	assert_contains(buildings, "SortidaCascoViejo",
		"El portal ha de tenir el trigger de sortida cap al Casco")
	assert_contains(buildings, "caos_casco_from_arrabal",
		"El trigger ha d'usar l'arribada caos_casco_from_arrabal")
	assert_false(buildings.contains("PasTancatCascoViejo"),
		"Ja no hi pot haver el pas tancat al Casco Viejo")
	assert_false(buildings.contains("ColisioPasCasco"),
		"Ja no hi pot haver la paret invisible que tallava el pas al Casco Viejo")
	# El HUD no necessita cap booleà nou: les portes interiors fan servir arribada.
	var hud := _read_text(HUD_SCRIPT)
	assert_true(hud.contains("SceneTransitions"), "El HUD ha de continuar llegint les transicions")


func test_map_zone_palette_and_ambient_configs() -> void:
	assert_eq(MapScreen.map_id_for_scene(CASCO_SCENE), "caos_casco")
	assert_eq(MapScreen.map_id_for_scene(CARIDAD_SCENE), "caos_caridad")
	assert_eq(MapScreen.map_id_for_scene(COSO_SCENE), "caos_coso")
	var casco_names := []
	for r in MapScreen.rooms_in_map("caos_casco"):
		casco_names.append(String((r as Dictionary).name))
	for expected in ["Portal del Casco", "Plaza del Cardenal", "Catedral de Santa María",
			"Palacio Episcopal", "Hospital de la Caridad", "El Coso",
			"Barrio de las Adoberías", "Paso al Ensanche"]:
		assert_true(casco_names.has(expected), "Falta la zona '%s' al mapa del Casco" % expected)
	assert_true(MapScreen.rooms_in_map("caos_caridad").size() >= 2,
		"L'Hospital de la Caridad ha de tenir rebedor i nau")
	assert_true(MapScreen.rooms_in_map("caos_coso").size() >= 3,
		"El Coso ha de tenir arena, grades i entrada")
	assert_eq(String(ZoneRegistry.title_for_scene(CASCO_SCENE)), "CASCO VIEJO")
	assert_eq(String(ZoneRegistry.card_title(CASCO_SCENE)), "Ciudad Caos · El Casco Viejo")
	assert_eq(String(ZoneRegistry.title_for_scene(CARIDAD_SCENE)), "HOSPITAL DE LA CARIDAD")
	assert_eq(String(ZoneRegistry.title_for_scene(COSO_SCENE)), "EL COSO")
	for zone in ["caos_casco", "caos_caridad", "caos_coso"]:
		assert_eq(ZonePalette.palette(zone).size(), 6, "La paleta de %s ha de tenir 6 colors" % zone)
		var decal_cfg: Dictionary = load("res://scripts/decal_pass.gd").get_script_constant_map()["ZONE_CONFIG"]
		var dressing_cfg: Dictionary = load("res://scripts/hero_dressing.gd").get_script_constant_map()["ZONE_CONFIG"]
		var ambient_cfg: Dictionary = load("res://scripts/ambient_life.gd").get_script_constant_map()["ZONE_CONFIG"]
		assert_true(decal_cfg.has(zone), "DecalPass ha de configurar %s" % zone)
		assert_true(dressing_cfg.has(zone), "HeroDressing ha de configurar %s" % zone)
		assert_true(ambient_cfg.has(zone), "AmbientLife ha de configurar %s" % zone)
		var lighting_script = load("res://scripts/advanced_lighting.gd")
		assert_true(lighting_script.zones().has(zone), "AdvancedLighting ha de configurar %s" % zone)
		assert_gt(lighting_script.shaft_count_for(zone), 0,
			"La zona %s ha de tenir almenys un feix de llum" % zone)
		assert_eq(DecalPass.rooms_for(zone), MapScreen.rooms_in_map(zone),
			"Els decals de %s han de sortir del mapa local" % zone)
	var sky_script = load("res://scripts/sky_weather.gd")
	var sky_sites: Dictionary = sky_script.get_script_constant_map()["PUDDLE_ZONE_SITES"]
	assert_true(sky_sites.has("casco") and (sky_sites["casco"] as Array).size() >= 4,
		"El clima del Casco ha de tenir bassals")
	assert_contains(_read_text("res://scripts/ambient_director.gd"), "caos_casco.tscn",
		"El director d'ambient ha de tractar el Casco com a exterior")


func test_dialogues_vendors_profiles_and_faction_effects() -> void:
	for id in ["caos_caridad", "casco_terraliure", "casco_predicador",
			"casco_vecina", "coso_mayoral", "coso_cautivo"]:
		var path := "res://dialogues/%s.json" % id
		assert_true(FileAccess.file_exists(path), "Falta el diàleg %s" % path)
		var parsed: Variant = JSON.parse_string(_read_text(path))
		assert_true(parsed is Dictionary, "El diàleg %s ha de ser JSON vàlid" % id)
		if parsed is Dictionary:
			var dlg: Dictionary = parsed as Dictionary
			assert_eq(String(dlg.get("npc_id", "")), id, "npc_id ha de coincidir a %s" % id)
			var nodes: Dictionary = dlg.get("nodes", {})
			var start := String(dlg.get("start_node", ""))
			assert_true(nodes.has(start), "El start_node de %s ha d'existir" % id)
			for node_key in nodes.keys():
				var node: Dictionary = nodes[node_key]
				for choice_raw in node.get("choices", []):
					var choice: Dictionary = choice_raw
					var nxt: Variant = choice.get("next", null)
					if nxt != null:
						assert_true(nodes.has(String(nxt)),
							"%s/%s apunta a un node inexistent: %s" % [id, node_key, String(nxt)])
					assert_true(String(choice.get("label", "")) != "",
						"%s/%s té una opció sense etiqueta" % [id, node_key])
	assert_true(ShopManager.has_vendor(&"caridad"), "Falta el venedor caridad")
	for item_id in ShopManager.vendor_def(&"caridad").get("catalog", {}).keys():
		assert_true(ItemDB.by_id(StringName(item_id)) != null,
			"El venedor caridad ven un objecte inexistent: %s" % item_id)
	for role in ["casco_terraliure", "casco_predicador", "casco_vecina",
			"casco_hermana", "casco_mayoral", "casco_cautivo"]:
		assert_true(NPC.MODELS.has(role), "Falta el model modular %s" % role)
		assert_true(CharacterStyleLibrary.has_role_profile(role), "Falta el perfil %s" % role)
		var profile := CharacterStyleLibrary.profile_for(role)
		assert_true(ClothingLibrary.ITEMS.has(profile.get("top", &"")),
			"El rol %s ha de tenir una peça de dalt vàlida" % role)
		assert_true(ClothingLibrary.ITEMS.has(profile.get("bottom", &"")),
			"El rol %s ha de tenir una peça de baix vàlida" % role)
	# El Mayoral ha de marcar l'objectiu d'origen de l'esclavista i donar relació.
	var mayoral_text := _read_text("res://dialogues/coso_mayoral.json")
	assert_contains(mayoral_text, "troba_nova_font_esclaus",
		"El Mayoral ha de resoldre la font d'esclaus de l'origen")
	assert_contains(mayoral_text, "faction_relation", "El Mayoral ha de donar relació amb la Horda")
	# L'efecte de relació de facció del diàleg funciona i respecta el límit.
	GameState.start_new_character("Prova Casco", GameState.GENDER_MALE, {})
	DialogueManager.apply_effects([{"faction_relation": {"faction": "jesuites", "delta": 5}}])
	assert_eq(GameState.get_faction_relation(Faction.JESUITES), 5,
		"L'efecte faction_relation ha de pujar la relació amb els Jesuïtes")
	DialogueManager.apply_effects([{"faction_relation": {"faction": "terra_lliure", "delta": 8}}])
	assert_eq(GameState.get_faction_relation(Faction.TERRA_LLIURE), 8,
		"L'efecte faction_relation ha de pujar la relació amb Terra Lliure")
	DialogueManager.apply_effects([{"faction_relation": {"faction": "segona_gran_horda", "delta": 999}}])
	assert_eq(GameState.get_faction_relation(Faction.SEGONA_GRAN_HORDA), 100,
		"La relació de facció no pot passar del màxim")


func test_fase2_scenes_build_with_required_places() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	GameState.start_new_character("Prova Escenes", GameState.GENDER_MALE, {})
	# --- Casco Viejo exterior ---
	var casco_packed := load(CASCO_SCENE) as PackedScene
	assert_true(casco_packed != null, "S'ha de poder carregar caos_casco.tscn")
	if casco_packed != null:
		var casco := casco_packed.instantiate()
		casco.set_meta(&"static_batcher_done", true)
		tree.root.add_child(casco)
		track(casco)
		assert_true(casco.get_node_or_null("World/PortalDelCasco") != null,
			"Falta el portal sud del Casco")
		assert_true(casco.get_node_or_null("World/PortalDelCasco/SortidaElArrabal") != null,
			"Falta el trigger de tornada a El Arrabal")
		assert_true(casco.get_node_or_null("World/PortalDelCasco/PasoAlEnsanche") != null,
			"Falta el carreró tallat cap a l'Ensanche")
		assert_true(casco.get_node_or_null("World/CatedralYPlaza/CatedralSantaMaria") != null,
			"Falta la catedral en ruïnes")
		assert_true(casco.get_node_or_null("World/CatedralYPlaza/PalacioEpiscopal") != null,
			"Falta el Palacio Episcopal")
		assert_true(casco.get_node_or_null("World/BarrisDelCasco/HospitalDeLaCaridad") != null,
			"Falta l'Hospital de la Caridad")
		var door_caridad := casco.get_node_or_null(
			"World/BarrisDelCasco/HospitalDeLaCaridad/PortaCaridad")
		assert_true(door_caridad != null, "Falta la porta de l'Hospital de la Caridad")
		if door_caridad != null:
			assert_eq(String(door_caridad.get("scene_path")),
				SceneTransitionsScript.scene_path("caos_caridad"),
				"La porta de l'Hospital ha d'anar a caos_caridad")
			assert_eq(String(door_caridad.get("arrival_id")),
				"caos_caridad_from_casco", "Arribada incorrecta de l'Hospital")
		assert_true(casco.get_node_or_null("World/BarrisDelCasco/RecinteElCoso") != null,
			"Falta el recinte exterior d'El Coso")
		var door_coso := casco.get_node_or_null(
			"World/BarrisDelCasco/RecinteElCoso/PortaCoso")
		assert_true(door_coso != null, "Falta la porta d'El Coso")
		if door_coso != null:
			assert_eq(String(door_coso.get("scene_path")),
				SceneTransitionsScript.scene_path("caos_coso"),
				"La porta d'El Coso ha d'anar a caos_coso")
		assert_true(casco.get_node_or_null(
			"World/BarrisDelCasco/Adoberias/CasaSeguraTerraLliure") != null,
			"Falta la casa segura de Terra Lliure a les Adoberies")
		var casco_spawner := casco.get_node_or_null("CascoSpawner")
		assert_true(casco_spawner != null, "Falta el CascoSpawner")
		if casco_spawner != null:
			assert_eq(int(casco_spawner.call("spawned_count")), 3,
				"El Casco ha de tenir Rocío, el germà Damián i Doña Carmen")
	# --- Arrabal: portal obert cap al Casco ---
	var arrabal_packed := load(ARRABAL_SCENE) as PackedScene
	if arrabal_packed != null:
		var arrabal := arrabal_packed.instantiate()
		arrabal.set_meta(&"static_batcher_done", true)
		tree.root.add_child(arrabal)
		track(arrabal)
		assert_true(arrabal.get_node_or_null(
			"World/EdificisArrabal/PortalAlCascoViejo/SortidaCascoViejo") != null,
			"El portal del nord d'El Arrabal ha d'estar obert i tenir trigger")
		assert_true(arrabal.get_node_or_null(
			"World/EdificisArrabal/PasTancatCascoViejo") == null,
			"El pas tancat antic ja no ha d'existir a El Arrabal")
	# --- Hospital de la Caridad (interior) ---
	var caridad_packed := load(CARIDAD_SCENE) as PackedScene
	assert_true(caridad_packed != null, "S'ha de poder carregar caos_caridad.tscn")
	if caridad_packed != null:
		var caridad := caridad_packed.instantiate()
		caridad.set_meta(&"static_batcher_done", true)
		tree.root.add_child(caridad)
		track(caridad)
		assert_true(caridad.get_node_or_null("World/PresbiteriCaritat") != null,
			"Falta el presbiteri-altar de l'Hospital de la Caritat")
		assert_true(caridad.get_node_or_null("World/ZonaLlits") != null,
			"Falten els llits de l'Hospital de la Caritat")
		var door_out := caridad.get_node_or_null("World/PortaSortidaCaridad")
		assert_true(door_out != null, "Falta la porta de sortida de l'Hospital de la Caritat")
		if door_out != null:
			assert_eq(String(door_out.get("scene_path")),
				SceneTransitionsScript.scene_path("caos_casco"),
				"La porta de l'Hospital ha de tornar al Casco")
		var caridad_spawner := caridad.get_node_or_null("NPCs")
		assert_true(caridad_spawner != null, "Falta el spawner de l'Hospital")
		if caridad_spawner != null:
			assert_eq(int(caridad_spawner.call("spawned_count")), 1,
				"L'Hospital de la Caritat ha de tenir la germana Ángeles")
	# --- El Coso (interior) ---
	var coso_packed := load(COSO_SCENE) as PackedScene
	assert_true(coso_packed != null, "S'ha de poder carregar caos_coso.tscn")
	if coso_packed != null:
		var coso := coso_packed.instantiate()
		coso.set_meta(&"static_batcher_done", true)
		tree.root.add_child(coso)
		track(coso)
		assert_true(coso.get_node_or_null("World/AnellExteriorCoso") != null,
			"Falta l'anell de maó d'El Coso")
		assert_true(coso.get_node_or_null("World/BarreraArena") != null,
			"Falta la barrera de l'arena")
		assert_true(coso.get_node_or_null("World/PalcoMayoral") != null,
			"Falta el palco d'El Mayoral")
		var door_coso_out := coso.get_node_or_null(
			"World/TunelEntradaCoso/PortaSortidaCoso")
		assert_true(door_coso_out != null, "Falta la porta de sortida d'El Coso")
		if door_coso_out != null:
			assert_eq(String(door_coso_out.get("scene_path")),
				SceneTransitionsScript.scene_path("caos_casco"),
				"La porta d'El Coso ha de tornar al Casco")
		var coso_spawner := coso.get_node_or_null("NPCs")
		assert_true(coso_spawner != null, "Falta el spawner d'El Coso")
		if coso_spawner != null:
			assert_eq(int(coso_spawner.call("spawned_count")), 2,
				"El Coso ha de tenir El Mayoral i El Cautivo")
			var mayoral := coso.get_node_or_null("NPCs/CosoMayoral") as Node3D
			assert_true(mayoral != null, "Falta El Mayoral")
			if mayoral != null:
				assert_gt(mayoral.position.y, 0.25, "El Mayoral ha de ser damunt la tarima")
