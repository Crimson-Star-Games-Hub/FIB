extends McpTestSuite
## Proves de la **Fase 3 de Ciudad Caos**: El Ensanche, amb els
## portals des del Casco, el casino en ruïnes, la Casa de Canvi dels Barons, la
## torre independent de la Salma (sense delegació del Tecnat), els objectius
## d'origen, botigues i perfils.

const ENSANCHE_SCENE := "res://scenes/caos_ensanche.tscn"
const CASCO_SCENE := "res://scenes/caos_casco.tscn"
const ENSANCHE_SCENE_SCRIPT := "res://scripts/location_scene.gd"
const ENSANCHE_WORLD := "res://scripts/caos_ensanche_world.gd"
const ENSANCHE_BUILDER := "res://scripts/caos_ensanche_builder.gd"
const ENSANCHE_TERRAIN := "res://scripts/caos_ensanche_terrain.gd"
const ENSANCHE_GATE := "res://scripts/caos_ensanche_gate.gd"
const ENSANCHE_PLAZA := "res://scripts/caos_ensanche_plaza.gd"
const ENSANCHE_BARRIOS := "res://scripts/caos_ensanche_barrios.gd"
const ENSANCHE_BLOCKS := "res://scripts/caos_ensanche_blocks.gd"
const ENSANCHE_SPAWNER := "res://scripts/caos_ensanche_spawner.gd"
const CASCO_GATE := "res://scripts/caos_casco_gate.gd"

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")


func suite_name() -> String:
	return "caos_ensanche"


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


func test_fase3_scripts_and_scenes_follow_visual_standard() -> void:
	for path in [ENSANCHE_SCENE, ENSANCHE_SCENE_SCRIPT,
			ENSANCHE_WORLD, ENSANCHE_BUILDER, ENSANCHE_TERRAIN, ENSANCHE_GATE,
			ENSANCHE_PLAZA, ENSANCHE_BARRIOS, ENSANCHE_BLOCKS,
			ENSANCHE_SPAWNER]:
		assert_true(ResourceLoader.exists(path), "Ha d'existir %s" % path)
	var ensanche_text := _read_text(ENSANCHE_SCENE)
	for expected in [
		"res://scripts/location_scene.gd", "res://scripts/caos_ensanche_world.gd",
		"res://scripts/caos_ensanche_spawner.gd", "res://scripts/hud.gd",
		"res://scenes/post_process.tscn", 'name="PostProcess"', "sky_dusk.tres",
		'name="ProbeEnsanche" type="ReflectionProbe"', "box_projection = true",
		"tonemap_mode = 3", "glow_enabled = true", "ssao_enabled = true",
		"ssil_enabled = true", "fog_enabled = true", "volumetric_fog_enabled = true",
		"shadow_enabled = true", 'zone = "caos_ensanche"',
		'name="DecalPass"', 'name="HeroDressing"', 'name="AmbientLife"',
		'name="AdvancedLighting"', 'name="SkyWeather"', "climate_enabled = true",
		"auto_weather = true", 'weather_zone = "ensanche"', 'name="DroneFlyby"',
		'name="Player"',
	]:
		assert_contains(ensanche_text, expected, "Falta '%s' a caos_ensanche.tscn" % expected)
	for path in [ENSANCHE_SCENE_SCRIPT, ENSANCHE_WORLD, ENSANCHE_BUILDER,
			ENSANCHE_TERRAIN, ENSANCHE_GATE, ENSANCHE_PLAZA,
			ENSANCHE_BARRIOS, ENSANCHE_BLOCKS, ENSANCHE_SPAWNER]:
		var src := _read_text(path)
		assert_false(src.contains("res://scenes/"), "%s no pot tenir rutes res://scenes/" % path)
		assert_false(src.contains("change_scene_to_file"),
			"%s ha de passar per LoadingScreen" % path)
	var barris := _read_text(ENSANCHE_BARRIOS)
	assert_contains(barris, "CASA DE CAMBIO", "Falta el rètol de la Casa de Canvi")
	assert_false(barris.contains("DELEGACIÓN DEL TECNAT"),
		"El Tecnat no hi té delegació: la torre és només de la Salma")
	assert_contains(barris, "\"TALLER\"", "Falta el rètol del taller de la Salma")
	assert_contains(_read_text(ENSANCHE_GATE), "ESTACIÓN", "Falta el rètol del pas a l'Estació")


func test_transitions_and_casco_ensanche_portal_open() -> void:
	assert_eq(String(SceneTransitionsScript.scene_path("caos_ensanche")), ENSANCHE_SCENE)
	for arrival_id in [&"caos_ensanche_from_casco", &"caos_casco_from_ensanche"]:
		assert_true(SceneTransitionsScript.ARRIVALS.has(arrival_id),
			"Falta l'arribada %s" % arrival_id)
	var ids := []
	for link in SceneTransitionsScript.PORTAL_LINKS:
		ids.append(String((link as Dictionary).get("id", "")))
	for id in ["casco_ensanche"]:
		assert_true(ids.has(id), "Falta el portal %s a PORTAL_LINKS" % id)
	var casco_gate := _read_text(CASCO_GATE)
	assert_false(casco_gate.contains("ColisioEnsanche"),
		"Ja no hi pot haver la paret que tallava el pas a l'Ensanche")
	assert_false(casco_gate.contains("BarreraEnsanche"),
		"Ja no hi pot haver la barrera que tallava el pas a l'Ensanche")
	var ensanche_gate := _read_text(ENSANCHE_GATE)
	assert_contains(ensanche_gate, "PasoALaEstacion",
		"El pas tallat cap a La Estación ha d'existir a l'Ensanche")
	assert_eq(ProvincialMapDataScript.location_for_map_id("caos_ensanche"),
		ProvincialMapDataScript.LOCATION_CAOS)


const ProvincialMapDataScript := preload("res://scripts/provincial_map_data.gd")


func test_map_zone_palette_and_ambient_configs() -> void:
	assert_eq(MapScreen.map_id_for_scene(ENSANCHE_SCENE), "caos_ensanche")
	var names := []
	for r in MapScreen.rooms_in_map("caos_ensanche"):
		names.append(String((r as Dictionary).name))
	for expected in ["Portal del Ensanche", "Plaza de la Reconstrucción",
			"Antiguo Casino", "Casa de Cambio", "Torre de la Salma",
			"La Colonia", "Obra Aturada", "Paso a la Estación"]:
		assert_true(names.has(expected), "Falta la zona '%s' al mapa de l'Ensanche" % expected)
	assert_eq(String(ZoneRegistry.title_for_scene(ENSANCHE_SCENE)), "EL ENSANCHE")
	assert_eq(String(ZoneRegistry.card_title(ENSANCHE_SCENE)), "Ciudad Caos · El Ensanche")
	var decal_cfg: Dictionary = load("res://scripts/decal_pass.gd").get("ZONE_CONFIG")
	var dressing_cfg: Dictionary = load("res://scripts/hero_dressing.gd").get("ZONE_CONFIG")
	var ambient_cfg: Dictionary = load("res://scripts/ambient_life.gd").get("ZONE_CONFIG")
	var lighting_script = load("res://scripts/advanced_lighting.gd")
	for zone in ["caos_ensanche"]:
		assert_eq(ZonePalette.palette(zone).size(), 6, "La paleta de %s ha de tenir 6 colors" % zone)
		assert_true(decal_cfg.has(zone), "DecalPass ha de configurar %s" % zone)
		assert_true(dressing_cfg.has(zone), "HeroDressing ha de configurar %s" % zone)
		assert_true(ambient_cfg.has(zone), "AmbientLife ha de configurar %s" % zone)
		assert_true(lighting_script.zones().has(zone), "AdvancedLighting ha de configurar %s" % zone)
		assert_gt(lighting_script.shaft_count_for(zone), 0,
			"La zona %s ha de tenir feixos de llum" % zone)
		assert_eq(DecalPass.rooms_for(zone), MapScreen.rooms_in_map(zone),
			"Els decals de %s han de sortir del mapa local" % zone)
	assert_eq(ZonePalette.normalize_zone("ensanche"), "caos_ensanche")
	var sky_sites: Dictionary = load("res://scripts/sky_weather.gd").get("PUDDLE_ZONE_SITES")
	assert_true(sky_sites.has("ensanche") and (sky_sites["ensanche"] as Array).size() >= 4,
		"El clima de l'Ensanche ha de tenir bassals")
	assert_eq(load("res://scripts/locations/location_registry.gd").by_id("caos_ensanche").ambience, &"city",
		"El director d'ambient ha de donar a l'Ensanche el llit de ciutat")


func test_dialogues_vendors_profiles_and_origin_objectives() -> void:
	for id in ["ensanche_cambista", "ensanche_tecnico", "ensanche_obrero",
			"asamblea_guardia", "asamblea_clara"]:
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
	assert_contains(_read_text("res://dialogues/ensanche_tecnico.json"), "radio_alt_rang",
		"La Ingeniera Salma ha de lliurar la ràdio d'alt rang")
	assert_contains(_read_text("res://dialogues/ensanche_cambista.json"), "barons_de_jerez",
		"El Cambista ha de permetre pujar la relació amb els Barons")
	assert_contains(_read_text("res://dialogues/asamblea_clara.json"), "confederacio_ebre",
		"La Clara ha de permetre pujar la relació amb la CdE")
	assert_true(ItemDB.by_id(&"radio_alt_rang") != null, "Ha d'existir l'objecte radio_alt_rang")
	assert_true(ItemDB.by_id(&"radio_alt_rang").icon != null, "La ràdio ha de tenir icona")
	for vendor_id in [&"barones", &"salma", &"asamblea"]:
		assert_true(ShopManager.has_vendor(vendor_id), "Falta el venedor %s" % vendor_id)
		for item_id in ShopManager.vendor_def(vendor_id).get("catalog", {}).keys():
			assert_true(ItemDB.by_id(StringName(item_id)) != null,
				"El venedor %s ven un objecte inexistent: %s" % [vendor_id, item_id])
	for role in ["ensanche_cambista", "ensanche_tecnico", "ensanche_obrero",
			"asamblea_guardia", "asamblea_clara"]:
		assert_true(NPC.MODELS.has(role), "Falta el model modular %s" % role)
		assert_true(CharacterStyleLibrary.has_role_profile(role), "Falta el perfil %s" % role)
		var profile := CharacterStyleLibrary.profile_for(role)
		assert_true(ClothingLibrary.ITEMS.has(profile.get("top", &"")),
			"El rol %s ha de tenir una peça de dalt vàlida" % role)
		assert_true(ClothingLibrary.ITEMS.has(profile.get("bottom", &"")),
			"El rol %s ha de tenir una peça de baix vàlida" % role)
	# Objectius d'origen assolibles amb el contingut de la Fase 3.
	var qm: QuestManager = load("res://scripts/quest_manager.gd").new()
	var gs: GameState = load("res://scripts/game_state.gd").new()
	gs.stats = CharacterStats.new()
	gs.health = Health.new()
	gs.health.setup(gs.stats)
	gs.inventory = Inventory.new()
	gs.inventory.max_weight = 100.0
	gs.relations = FactionRelations.new()
	var dm: DialogueManager = load("res://scripts/dialogue_manager.gd").new()
	dm.game_state = gs
	qm.game_state = gs
	qm.dialogue_manager = dm
	qm._connect_events()
	track(qm)
	track(gs)
	track(dm)
	assert_true(qm.start_origin_quest(Origin.DIPLOMAT))
	qm.notify_area(&"asamblea_cde_zaragoza")
	assert_true(qm.is_completed(&"origen_diplomatic"),
		"Entrar a l'Assemblea ha de completar l'origen diplomàtic")
	assert_true(qm.start_origin_quest(Origin.SCIENTIST))
	gs.inventory.add_item(ItemDB.radio_alt_rang(), 1)
	assert_true(qm.is_completed(&"origen_cientific"),
		"La ràdio d'alt rang ha de completar l'origen científic")


func test_fase3_scenes_build_with_required_places() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	GameState.start_new_character("Prova Ensanche", GameState.GENDER_MALE, {})
	# --- El Ensanche exterior ---
	var ensanche_packed := load(ENSANCHE_SCENE) as PackedScene
	assert_true(ensanche_packed != null, "S'ha de poder carregar caos_ensanche.tscn")
	if ensanche_packed != null:
		var ensanche := ensanche_packed.instantiate()
		ensanche.set_meta(&"static_batcher_done", true)
		tree.root.add_child(ensanche)
		track(ensanche)
		var trigger := ensanche.get_node_or_null("World/Pas_caos_casco/SortidaCascoViejo")
		assert_true(trigger != null, "Falta el trigger de tornada al Casco")
		if trigger != null:
			assert_eq(String(trigger.get("scene_path")),
				SceneTransitionsScript.scene_path("caos_casco"),
				"El portal de l'Ensanche ha de tornar al Casco")
		assert_true(ensanche.get_node_or_null("World/PortalDelEnsanche/PasoALaEstacion") != null,
			"Falta el pas tallat cap a La Estación")
		assert_true(ensanche.get_node_or_null(
			"World/PlazaDeLaReconstruccion/MonumentoInacabado") != null,
			"Falta el monument inacabat de la plaça")
		assert_true(ensanche.get_node_or_null(
			"World/PlazaDeLaReconstruccion/GruaTorreAturada") != null,
			"Falta la grua torre aturada")
		var casino := ensanche.find_child("CasinoEnRuines", true, false)
		assert_true(casino != null, "Falta el casino en ruïnes")
		if casino != null:
			assert_true(casino.has_node("ColisioRuna"), "La runa del casino s'ha de poder trepitjar")
		assert_true(ensanche.get_node_or_null(
			"World/EdificisEnsanche/CasaDeCambio") != null,
			"Falta la Casa de Canvi de los Barons")
		assert_true(ensanche.get_node_or_null(
			"World/EdificisEnsanche/TorreDeLaSalma") != null,
			"Falta la torre de la Salma")
		assert_true(ensanche.get_node_or_null(
			"World/EdificisEnsanche/DelegacioDelTecnat") == null,
			"No hi pot haver cap delegació del Tecnat a Ciudad Caos")
		assert_true(ensanche.get_node_or_null("World/BloquesDelEnsanche") != null,
			"Falten els bloques de l'Ensanche")
		var spawner := ensanche.get_node_or_null("EnsancheSpawner")
		assert_true(spawner != null, "Falta l'EnsancheSpawner")
		if spawner != null:
			assert_eq(int(spawner.call("spawned_count")), 3,
				"L'Ensanche ha de tenir el cambista, la técnica i el capatàs")
