extends McpTestSuite
## Proves de la **Fase 4 de Ciudad Caos**: La Estación (exterior) i l'Almacén
## de la Estación (interior), amb el portal obert des de l'Ensanche, el Mercado
## Negro, els Tallers amb banc de fabricació, els Corrales de la Horda, el botí
## i registre del magatzem, l'alliberament del pres i el tancament narratiu de
## l'origen de l'esclavista.

const ESTACION_SCENE := "res://scenes/caos_estacion.tscn"
const ALMACEN_SCENE := "res://scenes/caos_almacen.tscn"
const ENSANCHE_SCENE := "res://scenes/caos_ensanche.tscn"
const ESTACION_SCENE_SCRIPT := "res://scripts/location_scene.gd"
const ESTACION_WORLD := "res://scripts/caos_estacion_world.gd"
const ESTACION_BUILDER := "res://scripts/caos_estacion_builder.gd"
const ESTACION_TERRAIN := "res://scripts/caos_estacion_terrain.gd"
const ESTACION_EDIFICIO := "res://scripts/caos_estacion_edificio.gd"
const ESTACION_CANOPY := "res://scripts/caos_estacion_canopy.gd"
const ESTACION_TRACKS := "res://scripts/caos_estacion_tracks.gd"
const ESTACION_BARRIOS := "res://scripts/caos_estacion_barrios.gd"
const ESTACION_SPAWNER := "res://scripts/caos_estacion_spawner.gd"
const ALMACEN_SCENE_SCRIPT := "res://scripts/location_scene.gd"
const ALMACEN_WORLD := "res://scripts/caos_almacen_world.gd"
const ALMACEN_SPAWNER := "res://scripts/caos_almacen_spawner.gd"
const ENSANCHE_GATE := "res://scripts/caos_ensanche_gate.gd"

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const ProvincialMapDataScript := preload("res://scripts/provincial_map_data.gd")


func suite_name() -> String:
	return "caos_estacion"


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


func _find_choice_effects(dialogue_id: String, label: String) -> Array:
	var parsed: Variant = JSON.parse_string(_read_text("res://dialogues/%s.json" % dialogue_id))
	if not (parsed is Dictionary):
		return []
	var nodes: Dictionary = (parsed as Dictionary).get("nodes", {})
	for node_key in nodes.keys():
		var node: Dictionary = nodes[node_key]
		for choice_raw in node.get("choices", []):
			var choice: Dictionary = choice_raw
			if String(choice.get("label", "")) == label:
				return choice.get("effects", []) as Array
	return []


func test_fase4_scripts_and_scenes_follow_visual_standard() -> void:
	for path in [ESTACION_SCENE, ALMACEN_SCENE, ESTACION_SCENE_SCRIPT,
			ESTACION_WORLD, ESTACION_BUILDER, ESTACION_TERRAIN, ESTACION_EDIFICIO,
			ESTACION_CANOPY, ESTACION_TRACKS, ESTACION_BARRIOS, ESTACION_SPAWNER,
			ALMACEN_SCENE_SCRIPT, ALMACEN_WORLD, ALMACEN_SPAWNER]:
		assert_true(ResourceLoader.exists(path), "Ha d'existir %s" % path)
	var estacion_text := _read_text(ESTACION_SCENE)
	for expected in [
		"res://scripts/location_scene.gd", "res://scripts/caos_estacion_world.gd",
		"res://scripts/caos_estacion_spawner.gd", "res://scripts/hud.gd",
		"res://scenes/post_process.tscn", 'name="PostProcess"', "sky_dusk.tres",
		'name="ProbeEstacion" type="ReflectionProbe"', "box_projection = true",
		"tonemap_mode = 3", "glow_enabled = true", "ssao_enabled = true",
		"ssil_enabled = true", "fog_enabled = true", "volumetric_fog_enabled = true",
		"shadow_enabled = true", 'zone = "caos_estacion"',
		'name="DecalPass"', 'name="HeroDressing"', 'name="AmbientLife"',
		'name="AdvancedLighting"', 'name="SkyWeather"', "climate_enabled = true",
		"auto_weather = true", 'weather_zone = "estacion"', 'name="Player"',
	]:
		assert_contains(estacion_text, expected, "Falta '%s' a caos_estacion.tscn" % expected)
	var almacen_text := _read_text(ALMACEN_SCENE)
	for expected in [
		"res://scripts/location_scene.gd", "res://scripts/caos_almacen_world.gd",
		"res://scripts/caos_almacen_spawner.gd", "res://scripts/hud.gd",
		"res://scenes/post_process.tscn", 'name="PostProcess"', "sky_night.tres",
		'name="ProbeAlmacen" type="ReflectionProbe"', "box_projection = true",
		"tonemap_mode = 3", "glow_enabled = true", "ssao_enabled = true",
		"ssil_enabled = true", "fog_enabled = true", "volumetric_fog_enabled = true",
		"shadow_enabled = true", 'zone = "caos_almacen"',
		'name="DecalPass"', 'name="HeroDressing"', 'name="AmbientLife"',
		'name="AdvancedLighting"', 'name="Player"',
	]:
		assert_contains(almacen_text, expected, "Falta '%s' a caos_almacen.tscn" % expected)
	for path in [ESTACION_SCENE_SCRIPT, ESTACION_WORLD, ESTACION_BUILDER,
			ESTACION_TERRAIN, ESTACION_EDIFICIO, ESTACION_CANOPY, ESTACION_TRACKS,
			ESTACION_BARRIOS, ESTACION_SPAWNER, ALMACEN_SCENE_SCRIPT, ALMACEN_WORLD,
			ALMACEN_SPAWNER]:
		var src := _read_text(path)
		assert_false(src.contains("res://scenes/"), "%s no pot tenir rutes res://scenes/" % path)
		assert_false(src.contains("change_scene_to_file"),
			"%s ha de passar per LoadingScreen" % path)
	# Rètols físics en castellà (la interfície i els diàlegs van en català).
	var edificio := _read_text(ESTACION_EDIFICIO) + _read_text("res://scripts/caos_estacion_vestibul.gd")
	for sign_text in ["ESTACIÓN", "ANDÉN 1", "SALIDA"]:
		assert_contains(edificio, sign_text, "Falta el rètol físic '%s'" % sign_text)
	var barris := _read_text(ESTACION_BARRIOS) + _read_text("res://scripts/caos_estacion_naves.gd")
	for sign_text in ["MERCADO NEGRO", "TALLERES", "CORRALES", "ALMACÉN"]:
		assert_contains(barris, sign_text, "Falta el rètol físic '%s'" % sign_text)
	assert_contains(_read_text(ENSANCHE_GATE), "ESTACIÓN",
		"El portal obert de l'Ensanche ha de portar el rètol ESTACIÓN")
	assert_false(_read_text(ENSANCHE_GATE).contains("ColisioPasoEstacion"),
		"Ja no hi pot haver el mur que tallava el pas a La Estación")


func test_transitions_maps_zones_and_configs() -> void:
	assert_eq(String(SceneTransitionsScript.scene_path("caos_estacion")), ESTACION_SCENE)
	assert_eq(String(SceneTransitionsScript.scene_path("caos_almacen")), ALMACEN_SCENE)
	for arrival_id in [&"caos_estacion_from_ensanche", &"caos_ensanche_from_estacion",
			&"caos_almacen_from_estacion", &"caos_estacion_from_almacen"]:
		assert_true(SceneTransitionsScript.ARRIVALS.has(arrival_id),
			"Falta l'arribada %s" % arrival_id)
	var ids := []
	for link in SceneTransitionsScript.PORTAL_LINKS:
		ids.append(String((link as Dictionary).get("id", "")))
	for id in ["ensanche_estacion", "estacion_almacen"]:
		assert_true(ids.has(id), "Falta el portal %s a PORTAL_LINKS" % id)
	# Mapes.
	assert_eq(MapScreen.map_id_for_scene(ESTACION_SCENE), "caos_estacion")
	assert_eq(MapScreen.map_id_for_scene(ALMACEN_SCENE), "caos_almacen")
	var names := []
	for r in MapScreen.rooms_in_map("caos_estacion"):
		names.append(String((r as Dictionary).name))
	for expected in ["Acceso Norte", "Estación", "Mercado Negro", "Andén Principal",
			"Talleres", "Vías y Vagones", "Corrales de la Horda", "Patio Sur",
			"Almacén de la Estación"]:
		assert_true(names.has(expected), "Falta la zona '%s' al mapa de La Estación" % expected)
	var almacen_names := []
	for r in MapScreen.rooms_in_map("caos_almacen"):
		almacen_names.append(String((r as Dictionary).name))
	for expected in ["Muelle de Descarga", "Nave del Almacén"]:
		assert_true(almacen_names.has(expected), "Falta la zona '%s' al mapa de l'Almacén" % expected)
	# Registres de zona.
	assert_eq(String(ZoneRegistry.title_for_scene(ESTACION_SCENE)), "LA ESTACIÓN")
	assert_eq(String(ZoneRegistry.card_title(ESTACION_SCENE)), "Ciudad Caos · La Estación")
	assert_eq(String(ZoneRegistry.title_for_scene(ALMACEN_SCENE)), "ALMACÉN DE LA ESTACIÓN")
	assert_eq(String(ZoneRegistry.card_title(ALMACEN_SCENE)), "Ciudad Caos · Almacén de la Estación")
	# Paleta, ambient, il·luminació, clima i director.
	var decal_cfg: Dictionary = load("res://scripts/decal_pass.gd").get("ZONE_CONFIG")
	var dressing_cfg: Dictionary = load("res://scripts/hero_dressing.gd").get("ZONE_CONFIG")
	var ambient_cfg: Dictionary = load("res://scripts/ambient_life.gd").get("ZONE_CONFIG")
	var lighting_script = load("res://scripts/advanced_lighting.gd")
	for zone in ["caos_estacion", "caos_almacen"]:
		assert_eq(ZonePalette.palette(zone).size(), 6, "La paleta de %s ha de tenir 6 colors" % zone)
		assert_true(decal_cfg.has(zone), "DecalPass ha de configurar %s" % zone)
		assert_true(dressing_cfg.has(zone), "HeroDressing ha de configurar %s" % zone)
		assert_true(ambient_cfg.has(zone), "AmbientLife ha de configurar %s" % zone)
		assert_true(lighting_script.zones().has(zone), "AdvancedLighting ha de configurar %s" % zone)
		assert_gt(lighting_script.shaft_count_for(zone), 0,
			"La zona %s ha de tenir feixos de llum" % zone)
		assert_eq(DecalPass.rooms_for(zone), MapScreen.rooms_in_map(zone),
			"Els decals de %s han de sortir del mapa local" % zone)
	assert_eq(ZonePalette.normalize_zone("estacion"), "caos_estacion")
	assert_eq(ZonePalette.normalize_zone("estacion_almacen"), "caos_almacen")
	var sky_sites: Dictionary = load("res://scripts/sky_weather.gd").get("PUDDLE_ZONE_SITES")
	assert_true(sky_sites.has("estacion") and (sky_sites["estacion"] as Array).size() >= 4,
		"El clima de La Estación ha de tenir bassals")
	assert_eq(load("res://scripts/locations/location_registry.gd").by_id("caos_estacion").ambience, &"city",
		"El director d'ambient ha de donar a La Estación el llit de ciutat")
	assert_contains(_read_text("res://scripts/loading_screen.gd"), "La Estación",
		"La pantalla de càrrega ha de tenir un consell de La Estación")
	assert_eq(ProvincialMapDataScript.location_for_map_id("caos_estacion"),
		ProvincialMapDataScript.LOCATION_CAOS)
	assert_eq(ProvincialMapDataScript.location_for_scene_path(ALMACEN_SCENE),
		ProvincialMapDataScript.LOCATION_CAOS)


func test_dialogues_vendors_profiles_and_items() -> void:
	for id in ["estacion_mercado", "estacion_corrales", "estacion_nadia",
			"estacion_mecanico", "estacion_horda", "estacion_prisionero",
			"estacion_preso_almacen"]:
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
	assert_contains(_read_text("res://dialogues/estacion_mercado.json"), "open_shop",
		"La Sombra ha d'obrir la botiga del mercat negre")
	assert_contains(_read_text("res://dialogues/estacion_corrales.json"), "estacion_esclavista_tancat",
		"El Corralero ha de tancar narrativament l'origen de l'esclavista")
	assert_contains(_read_text("res://dialogues/estacion_corrales.json"), "troba_nova_font_esclaus",
		"El tancament de l'esclavista ha de dependre d'El Mayoral")
	var rescue_effects := _find_choice_effects("estacion_preso_almacen", "T'obre la gàbia.")
	assert_false(rescue_effects.is_empty(), "El Preso del Almacén ha de poder ser alliberat")
	assert_contains(_read_text("res://dialogues/estacion_nadia.json"), "estacion_preso_alliberat",
		"Nadia ha de reconèixer l'alliberament del pres")
	assert_true(ShopManager.has_vendor(&"estacion"), "Falta el venedor estacion")
	if ShopManager.has_vendor(&"estacion"):
		for item_id in ShopManager.vendor_def(&"estacion").get("catalog", {}).keys():
			assert_true(ItemDB.by_id(StringName(item_id)) != null,
				"El venedor estacion ven un objecte inexistent: %s" % item_id)
	for role in ["estacion_corralero", "estacion_horda", "estacion_traficante",
			"estacion_nadia", "estacion_mecanico", "estacion_prisionero"]:
		assert_true(NPC.MODELS.has(role), "Falta el model modular %s" % role)
		assert_true(CharacterStyleLibrary.has_role_profile(role), "Falta el perfil %s" % role)
		var profile := CharacterStyleLibrary.profile_for(role)
		assert_true(ClothingLibrary.ITEMS.has(profile.get("top", &"")),
			"El rol %s ha de tenir una peça de dalt vàlida" % role)
		assert_true(ClothingLibrary.ITEMS.has(profile.get("bottom", &"")),
			"El rol %s ha de tenir una peça de baix vàlida" % role)
	var note := ItemDB.by_id(&"registre_estacion")
	assert_true(note != null, "Ha d'existir el registre de l'Almacén de la Estación")
	if note != null:
		assert_true(note.icon != null, "El registre ha de tenir icona")
		assert_true(note.is_readable(), "El registre ha de ser una nota llegible")
		assert_true(note.description.length() > 20, "El registre ha de tenir text de lectura")
	assert_eq(String((load("res://scripts/item_pickup_visuals.gd").get_script_constant_map()["ITEM_ASSETS"] as Dictionary).get(&"registre_estacion", &"")), "paper_note",
		"El registre ha d'usar el model de paper")


func test_rescue_and_slaver_origin_closure_effects() -> void:
	var gs: GameState = load("res://scripts/game_state.gd").new()
	gs.stats = CharacterStats.new()
	gs.health = Health.new()
	gs.health.setup(gs.stats)
	gs.inventory = Inventory.new()
	gs.inventory.max_weight = 100.0
	gs.relations = FactionRelations.new()
	var dm: DialogueManager = load("res://scripts/dialogue_manager.gd").new()
	dm.game_state = gs
	track(gs)
	track(dm)
	var rescue := _find_choice_effects("estacion_preso_almacen", "T'obre la gàbia.")
	dm.apply_effects(rescue)
	assert_true(bool(dm.flags.get("estacion_preso_alliberat", false)),
		"Alliberar el pres ha de marcar el flag estacion_preso_alliberat")
	assert_eq(gs.get_faction_relation(Faction.ARRABAL), 5,
		"Alliberar el pres ha de pujar la relació amb la gent d'El Arrabal")
	assert_eq(gs.get_faction_relation(Faction.SEGONA_GRAN_HORDA), 0,
		"Alliberar el pres no toca la Horda: la gàbia és negoci local dels traficants")
	# Tancament de l'origen de l'esclavista: només és possible després d'El Mayoral.
	var closure := _find_choice_effects("estacion_corrales", "Sóc l'enllaç d'El Mayoral.")
	assert_false(closure.is_empty(), "El Corralero ha de tenir l'opció de tancament de l'esclavista")
	dm.apply_effects(closure)
	assert_true(bool(dm.flags.get("estacion_esclavista_tancat", false)),
		"El tancament de l'esclavista ha de marcar el flag estacion_esclavista_tancat")
	assert_eq(gs.get_faction_relation(Faction.SEGONA_GRAN_HORDA), 5,
		"El Corralero ha de pujar 5 punts la relació amb la Horda")
	var closed_text := _read_text("res://dialogues/estacion_corrales.json")
	assert_contains(closed_text, "estacion_esclavista_tancat",
		"El tancament de l'esclavista ha de quedar registrat al diàleg")
	assert_contains(closed_text, "estacion_esclavista_tancat\", \"value\": true",
		"L'opció de tancament ha de comprovar que encara no s'hagi fet")


func test_fase4_scenes_build_with_required_places() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	GameState.start_new_character("Prova Estacion", GameState.GENDER_MALE, {})
	# --- La Estación exterior ---
	var estacion_packed := load(ESTACION_SCENE) as PackedScene
	assert_true(estacion_packed != null, "S'ha de poder carregar caos_estacion.tscn")
	if estacion_packed != null:
		var estacion := estacion_packed.instantiate()
		estacion.set_meta(&"static_batcher_done", true)
		tree.root.add_child(estacion)
		track(estacion)
		var trigger := estacion.get_node_or_null("World/Pas_caos_ensanche/SortidaElEnsanche")
		assert_true(trigger != null, "Falta el trigger de tornada a l'Ensanche")
		if trigger != null:
			assert_eq(String(trigger.get("scene_path")),
				SceneTransitionsScript.scene_path("caos_ensanche"),
				"El trigger de La Estación ha de tornar a l'Ensanche")
			assert_eq(String(trigger.get("arrival_id")), "caos_ensanche_from_estacion",
				"Arribada incorrecta de tornada a l'Ensanche")
		assert_true(estacion.get_node_or_null("World/MarquesinaAnden") != null,
			"Falta l'andana i la marquesina")
		assert_true(estacion.get_node_or_null("World/ViasYVagones") != null,
			"Falten les vies i els vagons")
		assert_true(estacion.get_node_or_null("World/BarriosEstacion/MercadoNegro") != null,
			"Falta el Mercado Negro")
		assert_true(estacion.get_node_or_null(
			"World/BarriosEstacion/TalleresEstacion/BancFabricacioEstacion") != null,
			"Falta el banc de fabricació dels Talleres")
		assert_true(estacion.get_node_or_null(
			"World/BarriosEstacion/CorralesDeLaHorda/CorralA") != null,
			"Falten els Corrales de la Horda")
		assert_true(estacion.get_node_or_null(
			"World/BarriosEstacion/CorralesDeLaHorda/CorralB") != null,
			"Falta el segon corral de la Horda")
		var door := estacion.get_node_or_null(
			"World/BarriosEstacion/AlmacenExterior/PortaAlmacen")
		assert_true(door != null, "Falta la porta de l'Almacén exterior")
		if door != null:
			assert_eq(String(door.get("scene_path")),
				SceneTransitionsScript.scene_path("caos_almacen"),
				"La porta de l'Almacén ha d'anar a caos_almacen")
			assert_eq(String(door.get("arrival_id")), "caos_almacen_from_estacion",
				"Arribada incorrecta de l'Almacén")
		var spawner := estacion.get_node_or_null("EstacionSpawner")
		assert_true(spawner != null, "Falta l'EstacionSpawner")
		if spawner != null:
			assert_eq(int(spawner.call("spawned_count")), 5,
				"La Estación ha de tenir Corralero, La Sombra, Chapista, Nadia i Prisionero")
		assert_true(estacion.get_node_or_null("EstacionSpawner/MatonHorda") == null,
			"La Horda no ha de tenir pinxos a La Estación: només hi queda El Corralero")
		for npc_name in ["ElCorralero", "LaSombra", "ElChapista",
				"Nadia", "Prisionero"]:
			assert_true(estacion.get_node_or_null("EstacionSpawner/" + npc_name) != null,
				"Falta el NPC %s a La Estación" % npc_name)
		var nadia := estacion.get_node_or_null("EstacionSpawner/Nadia") as Node3D
		assert_true(nadia != null and nadia.global_position.z < 0.0,
			"La Nadia ha d'estar a l'altra banda de la via, lluny dels corrals")
	# --- Almacén de la Estación (interior) ---
	var almacen_packed := load(ALMACEN_SCENE) as PackedScene
	assert_true(almacen_packed != null, "S'ha de poder carregar caos_almacen.tscn")
	if almacen_packed != null:
		var almacen := almacen_packed.instantiate()
		almacen.set_meta(&"static_batcher_done", true)
		tree.root.add_child(almacen)
		track(almacen)
		var door_out := almacen.get_node_or_null("World/PortaSortidaAlmacen")
		assert_true(door_out != null, "Falta la porta de sortida de l'Almacén")
		if door_out != null:
			assert_eq(String(door_out.get("scene_path")),
				SceneTransitionsScript.scene_path("caos_estacion"),
				"La porta de l'Almacén ha de tornar a La Estación")
			assert_eq(String(door_out.get("arrival_id")), "caos_estacion_from_almacen",
				"Arribada incorrecta de tornada a La Estación")
		assert_true(almacen.get_node_or_null("World/JaulaAlmacen") != null,
			"Falta la gàbia de l'Almacén")
		var pickup := almacen.get_node_or_null("World/RegistreEstacion")
		assert_true(pickup != null, "Falta el registre de l'Almacén")
		if pickup != null:
			assert_eq(StringName(pickup.get("item_id")), &"registre_estacion",
				"El pickup de l'Almacén ha de ser el registre_estacion")
		assert_true(almacen.get_node_or_null("World/ExistenciesAlmacen") != null,
			"Falten les existències i el botí de l'Almacén")
		var npcs := almacen.get_node_or_null("NPCs")
		assert_true(npcs != null, "Falta el spawner de l'Almacén")
		if npcs != null:
			assert_eq(int(npcs.call("spawned_count")), 2,
				"L'Almacén ha de tenir el Preso del Almacén i el seu guarda")
		assert_true(almacen.get_node_or_null("NPCs/PresoDelAlmacen") != null,
			"Falta el Preso del Almacén")
		assert_true(almacen.get_node_or_null("NPCs/GuardaDelAlmacen") != null,
			"Falta el guarda de la Horda de l'Almacén")
		assert_true(almacen.get_node_or_null("Sentinelles") == null,
			"L'Almacén no ha de tenir sentinelles: la Horda no té màquines")
