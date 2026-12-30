@tool
extends McpTestSuite
## Tests de la **Platja del Naufragi**: escena, camí d'aproximació, cala,
## buc encallat, far, portal de sortida des de El Raso i mapa.

const SCENE := "res://scenes/platja_naufragi.tscn"
const WORLD := "res://scripts/platja_naufragi_world.gd"
const SCENE_SCRIPT := "res://scripts/platja_naufragi_scene.gd"
const BUILDER := "res://scripts/platja_builder.gd"
const WRECK := "res://scripts/naufragi_builder.gd"
const DRESSER := "res://scripts/platja_dresser.gd"
const FOREST := "res://scripts/platja_forest.gd"
const CLIFFS := "res://scripts/platja_cliffs.gd"
const ROCK_ASSET := "res://scripts/rock_asset.gd"
const ROCK_MODEL := "res://scripts/rock_model.gd"
const RASO_WORLD := "res://scripts/raso_world.gd"
const BEACH_GATE := "res://scripts/raso_beach_gate.gd"
const EXIT_TRIGGER := "res://scripts/scene_exit_trigger.gd"
const TREE_ASSET := "res://scripts/tree_asset.gd"
const LOADING_SCREEN := "res://scripts/loading_screen.gd"
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const BeachGateScript := preload("res://scripts/raso_beach_gate.gd")


func suite_name() -> String:
	return "platja_naufragi"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func test_scene_exists_and_follows_visual_standard() -> void:
	for path in [SCENE, WORLD, SCENE_SCRIPT, BUILDER, WRECK, DRESSER, FOREST, CLIFFS]:
		assert_true(ResourceLoader.exists(path), "Ha d'existir %s" % path)
	var text := _read_text(SCENE)
	assert_contains(text, "res://scripts/platja_naufragi_scene.gd", "Falta el director de l'escena")
	assert_contains(text, "res://scripts/platja_naufragi_world.gd", "Falta el generador del món")
	assert_contains(text, "res://scripts/hud.gd", "Falta el HUD")
	assert_contains(text, "res://scenes/post_process.tscn", "Falta la vinyeta")
	assert_contains(text, "WorldEnvironment", "Falta l'entorn 3D")
	assert_contains(text, "sky_dusk.tres", "La posta de sol ha de tenir el cel HDRI de capvespre")
	assert_contains(text, "ReflectionProbe", "Ha de tenir una sonda de reflexos per a l'aigua i els metalls")
	assert_contains(text, "tonemap_mode = 3", "Ha d'usar ACES")
	assert_contains(text, "glow_enabled = true", "Ha de tenir glow")
	assert_contains(text, "ssao_enabled = true", "Ha de tenir SSAO")
	assert_contains(text, "volumetric_fog_enabled = true", "Ha de tenir boira volumètrica")
	assert_contains(text, "directional_shadow_mode = 0",
		"Ha de fer servir una sola cascada d'ombra")
	assert_contains(text, "directional_shadow_max_distance = 45.0",
		"Ha de limitar l'abast de les ombres")
	assert_contains(text, "[node name=\"Player\"", "Falta el jugador")


func test_world_is_split_into_modules() -> void:
	var world := _read_text(WORLD)
	for expected in ["_build_ground", "_build_sea", "_build_path", "_build_cliffs",
			"_build_wreck", "_build_lighthouse", "_build_exit", "_build_dresser"]:
		assert_contains(world, expected, "Falta '%s' al món de la platja" % expected)
	assert_contains(world, "platja_builder.gd", "El món ha d'usar la paleta compartida")
	assert_contains(world, "naufragi_builder.gd", "El buc ha de viure al seu mòdul")
	assert_contains(world, "platja_dresser.gd", "La decoració ha de viure al seu mòdul")
	assert_contains(world, "platja_cliffs.gd", "Els penya-segats han de viure al seu mòdul")
	assert_contains(world, "static_batcher.gd", "Ha d'usar el fusionador de geometria")
	assert_contains(world, "bake_deferred(self)", "Ha de fusionar la geometria estàtica")
	# Regla del projecte: cap script de món per sobre de ~500 línies.
	var lines := world.split("\n").size()
	assert_true(lines < 500, "platja_naufragi_world.gd té %d línies (màxim ~500)" % lines)


func test_path_descends_from_the_gate_to_the_cove() -> void:
	var script = load(WORLD)
	assert_true(script != null, "El món s'ha de poder carregar")
	if script == null:
		return
	var constants: Dictionary = script.get_script_constant_map()
	var points: Array = constants.get("PATH_POINTS", [])
	assert_true(points.size() >= 5, "El camí ha de tenir prou punts per fer revolts")
	if points.size() < 2:
		return
	var first: Vector3 = points[0]
	var last: Vector3 = points[points.size() - 1]
	assert_true(first.y >= 3.0, "El camí ha de començar alt, darrere del portal")
	assert_true(last.y <= 0.3, "El camí ha d'acabar a nivell de la sorra")
	assert_true(last.z < first.z - 50.0, "El camí ha de baixar cap a la cala (nord)")
	var min_x := INF
	var max_x := -INF
	for p in points:
		min_x = minf(min_x, (p as Vector3).x)
		max_x = maxf(max_x, (p as Vector3).x)
	assert_true(max_x - min_x >= 8.0, "El camí ha de fer revolts perquè no es vegi sencer")


func test_wreck_builder_has_the_cscl_europa() -> void:
	var wreck := _read_text(WRECK)
	for expected in ["CSCL EUROPA", "TRANS-IBERIANA", "_build_hull",
			"_build_deck", "_build_superstructure", "_build_masts",
			"_build_containers", "_build_damage", "_build_entry",
			"spawn_platja", "container_blue", "container_orange",
			"container_green", "container_white"]:
		assert_contains(wreck, expected, "Falta '%s' al constructor del buc" % expected)
	assert_contains(wreck, "placeholder_message",
		"La bretxa del casc ha de ser una porta placeholder")
	assert_false(wreck.contains("npc_spawner"), "El buc no ha de tenir NPCs encara")
	assert_eq(String(MansionAssets.PLATJA_MODELS.get(&"ship", "")), "PB_CSCLEuropa",
		"El buc ha de ser el model de Blender PB_CSCLEuropa")


func test_beach_has_no_npcs_or_loot_yet() -> void:
	# Decisió de la sessió: primer l'escenari. Els NPCs i el botí vindran
	# després, quan es dissenyi el campament dels saquejadors.
	for path in [SCENE, WORLD, DRESSER]:
		var text := _read_text(path)
		assert_false(text.contains("npc_spawner"), "%s no ha de tenir NPCs encara" % path)
		assert_false(text.contains("LootContainer"), "%s no ha de tenir botí encara" % path)


func test_transitions_are_declared_both_ways() -> void:
	assert_eq(SceneTransitionsScript.scene_path("platja_naufragi"),
		"res://scenes/platja_naufragi.tscn", "Falta l'escena a SceneTransitions")
	var inside := SceneTransitionsScript.arrival(&"platja_naufragi_from_raso")
	assert_false(inside.is_empty(), "Falta l'arribada a la platja")
	assert_eq(String(inside.get("scene", "")), "platja_naufragi",
		"L'arribada ha d'anar a la platja")
	var p: Vector3 = inside.get("position", Vector3.ZERO)
	assert_true(p.z > 70.0 and p.z < 80.0, "El jugador ha d'aparèixer darrere del portal")
	assert_true(p.y > 3.0, "L'arribada ha de quedar a l'altura del camí")
	var outside := SceneTransitionsScript.arrival(&"raso_from_platja_naufragi")
	assert_false(outside.is_empty(), "Falta la tornada a El Raso")
	assert_eq(String(outside.get("scene", "")), "raso", "La tornada ha d'anar a El Raso")
	var r: Vector3 = outside.get("position", Vector3.ZERO)
	assert_true(r.x > 70.0, "La sortida ha de quedar davant del portal de llevant")
	assert_true(r.z < -24.0 and r.z > -38.0, "La sortida ha de ser al carrer de l'Hospital")


func test_raso_gate_leads_to_the_beach() -> void:
	var raso := _read_text(RASO_WORLD)
	assert_contains(raso, "BEACH_GATE_SCRIPT", "El món ha de muntar el mòdul del portal")
	assert_contains(raso, "raso_beach_gate.gd", "El portal ha de viure al seu mòdul")
	assert_contains(raso, "BEACH_GATE_SCRIPT.new(self).build()",
		"El portal s'ha de construir en carregar El Raso")
	var gate := _read_text(BEACH_GATE)
	assert_true(not gate.is_empty(), "raso_beach_gate.gd ha d'existir")
	assert_contains(gate, "scene_exit_trigger.gd",
		"La sortida ha de ser automàtica en caminar")
	assert_contains(gate, "SceneTransitionsScript.scene_path(\"platja_naufragi\")",
		"El portal ha de carregar l'escena registrada a SceneTransitions")
	assert_contains(gate, "platja_naufragi_from_raso", "Falta l'arribada des del portal")
	assert_contains(gate, "PLAYA DEL CAMPO", "Falta el cartell de fusta de la platja")
	assert_false(gate.contains("Door"), "El portal no ha de tenir cap porta accionable")
	assert_false(gate.contains("_solid_box"),
		"El camí no ha de tenir cap marc de porta ni cresta de terra")
	assert_false(gate.contains("OmniLight3D"),
		"No hi ha d'haver llum de portal perquè no hi ha cap portal")
	assert_false(gate.contains("_rng.randf_range"),
		"El camí no ha de tenir plaques de sorra rectangulars")
	assert_contains(gate, "SurfaceTool",
		"El camí ha de ser una cinta contínua de grava, no una caixa recta")
	assert_contains(gate, "TERRAIN_SCRIPT.ground_y",
		"El camí ha de seguir el relleu fins a la boira")
	assert_true(BeachGateScript.PATH_END_X >= 150.0,
		"El camí ha de continuar fins a la boira (X %.1f)" % BeachGateScript.PATH_END_X)
	assert_true(BeachGateScript.TRIGGER_X < 82.0,
		"El trigger automàtic ha de quedar dins el límit invisible d'El Raso")


func test_sign_fits_on_a_wooden_board() -> void:
	var max_width: float = BeachGateScript.SIGN_BOARD_SIZE.x \
		- BeachGateScript.SIGN_TEXT_MARGIN
	var pixel: float = BeachGateScript.fit_text_pixel_size(
		BeachGateScript.SIGN_TEXT, BeachGateScript.SIGN_FONT_SIZE, max_width)
	var estimated: float = pixel * float(BeachGateScript.SIGN_FONT_SIZE) \
		* float(BeachGateScript.SIGN_TEXT.length()) * BeachGateScript.SIGN_CHAR_RATIO
	assert_true(estimated <= max_width,
		"El text no ha de sortir del tauler (%.2f > %.2f)" % [estimated, max_width])
	assert_true(estimated >= max_width * 0.75,
		"El text no ha de quedar massa petit al tauler (%.2f)" % estimated)
	assert_true(pixel <= BeachGateScript.SIGN_MAX_PIXEL_SIZE,
		"El text ha de ser més petit que abans")
	var gate := _read_text(BEACH_GATE)
	assert_contains(gate, "pbr_material_library.gd",
		"El cartell ha de fer servir fusta PBR amb textura")
	assert_contains(gate, "fit_text_pixel_size(", "El text s'ha d'ajustar al tauler")
	assert_contains(gate, "SIGN_PLANK_COUNT", "El tauler ha de ser de posts de fusta")


func test_scene_exit_trigger_is_automatic() -> void:
	var text := _read_text(EXIT_TRIGGER)
	assert_true(not text.is_empty(), "scene_exit_trigger.gd ha d'existir")
	for expected in ["extends Area3D", "body_entered", "\"player\"",
			"LoadingScreen.change_scene_to", "set_pending_arrival", "modal_open"]:
		assert_contains(text, expected, "Falta '%s' al trigger de sortida" % expected)


func test_no_invisible_walls() -> void:
	var world := _read_text(WORLD)
	assert_false(world.contains("_invisible_wall"),
		"La platja no ha de fer servir barreres invisibles")
	assert_false(world.contains("_build_bounds"),
		"Els límits han de ser naturals (penya-segats, bosc i mar)")
	assert_false(_read_text(BEACH_GATE).contains("_invisible_wall"),
		"El portal tampoc no ha de tenir barreres invisibles")


func test_signs_have_been_removed() -> void:
	var dresser := _read_text(DRESSER)
	assert_false(dresser.contains("PERILL · CASC INESTABLE"),
		"El cartell de perill s'ha d'haver eliminat")
	assert_false(dresser.contains("PLATJA DEL NAUFRAGI"),
		"El cartell de la platja s'ha d'haver eliminat")
	assert_false(_read_text(BEACH_GATE).contains("_add_sign(\"PLATJA DEL NAUFRAGI\""),
		"El rètol del portal s'ha d'haver substituït pel cartell de fusta")


func test_forest_reuses_raso_trees() -> void:
	var dresser := _read_text(DRESSER)
	var forest := _read_text(FOREST)
	assert_true(not forest.is_empty(), "platja_forest.gd ha d'existir")
	assert_contains(dresser, "spawn_platja", "La vegetació baixa ha de sortir del kit de Blender")
	assert_contains(dresser, "_dress_forest", "Falta el bosc de la cala")
	assert_contains(dresser, "PLATJA_FOREST.new().build(parent)",
		"El dresser ha de delegar el bosc a PlatjaForest")
	assert_contains(forest, "raso_forest.gd", "Els arbres s'han de reutilitzar del bosc d'El Raso")
	assert_contains(forest, "forest_lod_meshes", "Ha de reutilitzar els models LOD de RasoForest")
	assert_contains(forest, "CHUNKED_MULTIMESH", "El bosc s'ha de repartir amb ChunkedMultiMesh")
	assert_contains(forest, "CylinderShape3D",
		"Els arbres de dins la cala han de tenir col·lisió de tronc")
	for species in ["&\"pine\"", "&\"oak\"", "&\"cypress\"", "&\"bush\""]:
		assert_contains(forest, species, "Falta l'espècie %s al bosc de la platja" % species)
	assert_contains(dresser, "\"dune_grass\"", "Falta l'herba de duna al dresser")
	assert_false(dresser.contains("\"pine_a\"") or dresser.contains("\"pine_b\""),
		"La platja no ha de fer servir els pins low-poly del kit")
	assert_false(forest.contains("\"pine_a\"") or forest.contains("\"pine_b\""),
		"PlatjaForest no ha de fer servir els pins low-poly")
	assert_false(dresser.contains("assets/Production"), "Fora els packs retro de la platja")
	assert_false(dresser.contains("retro_nature_pack"), "Fora retro_nature_pack")
	assert_false(dresser.contains("Forest Model Pack"), "Fora Forest Model Pack")
	assert_false(dresser.contains("tree_asset.gd"), "La platja no ha de fer servir tree_asset.gd")


func test_campfire_reuses_vandal_animated_fire() -> void:
	var dresser := _read_text(DRESSER)
	assert_contains(dresser, "camp_fire.gd",
		"La foguera ha de reutilitzar el foc animat del Camp dels Vàndalos")
	assert_contains(dresser, "CAMP_ASSETS.spawn(parent, \"fire_pit\"",
		"Falta el braser de pedres fire_pit del campament")
	assert_contains(dresser, "CAMP_FIRE.add_light", "Falta la llum amb pampalluga de la foguera")
	assert_contains(dresser, "CAMP_FIRE.add_particles", "Falten les brases i el fum")
	assert_contains(dresser, "CAMP_FIRE.add_flame", "Falta la flama animada amb shader")
	assert_false(dresser.contains("_hero(parent, \"campfire\""),
		"No s'ha de fer servir la foguera estática PB_Campfire")


func test_map_matches_scene() -> void:
	assert_eq(MapScreen.map_id_for_scene(SCENE), "platja_naufragi")
	var floors := MapScreen.floor_names_for_map("platja_naufragi")
	assert_eq(floors.size(), 1, "La platja ha de ser d'una sola planta")
	var bounds := MapScreen.bounds_for_map("platja_naufragi")
	assert_eq(float(bounds.x0), -56.0)
	assert_eq(float(bounds.x1), 56.0)
	assert_eq(float(bounds.z0), -38.0)
	assert_eq(float(bounds.z1), 80.0)
	var names: Array = []
	for room in MapScreen.rooms_in_map("platja_naufragi"):
		names.append(String(room.name))
	for expected in ["Camí de la costa", "Cala del Naufragi", "Naufragi", "Far", "Mar",
			"Embarcador", "Caseta de la costa"]:
		assert_true(names.has(expected), "Falta la zona '%s' al mapa de la platja" % expected)


func test_raso_map_includes_the_beach_gate() -> void:
	var names: Array = []
	for room in MapScreen.rooms_in_map("raso"):
		names.append(String(room.name))
	assert_true(names.has("Camí de la platja"),
		"El mapa de El Raso ha de mostrar la sortida cap a la platja")
	var bounds := MapScreen.bounds_for_map("raso")
	assert_true(float(bounds.x1) >= 84.0,
		"El mapa de El Raso ha d'arribar fins al portal de llevant")


func test_map_labels_do_not_overlap() -> void:
	var canvas := MapScreen.MapCanvas.new()
	Engine.get_main_loop().root.add_child(canvas)
	track(canvas)
	var view := Vector2(680, 430)
	canvas.size = view
	canvas.set_bounds(MapScreen.bounds_for_map("platja_naufragi"))
	canvas.rooms = MapScreen.rooms_for_map("platja_naufragi", 0)
	canvas.floor = 0
	canvas.has_player = false
	var layouts := canvas.label_layouts(view, 1.0)
	assert_gt(layouts.size(), 2, "El mapa de la platja ha de mostrar etiquetes")
	for i in range(layouts.size()):
		for j in range(i + 1, layouts.size()):
			var a: Rect2 = layouts[i]["rect"]
			var b: Rect2 = layouts[j]["rect"]
			assert_false(a.intersects(b),
				"Les etiquetes '%s' i '%s' no es poden solapar" % [
					String(layouts[i]["text"]), String(layouts[j]["text"])])


func test_loading_screen_has_a_beach_tip() -> void:
	var text := _read_text(LOADING_SCREEN)
	assert_contains(text, "PLATJA", "Hi ha d'haver un consell de la platja")
	var script = load(LOADING_SCREEN)
	if script != null:
		var constants: Dictionary = script.get_script_constant_map()
		var tips: Array = constants.get("MECHANIC_TIPS", [])
		var found := false
		for tip in tips:
			if String(tip).contains("PLATJA"):
				found = true
		assert_true(found, "Els consells han d'incloure la platja")


func test_cliffs_use_angular_rocks_not_ovals() -> void:
	# El límit del mapa no pot ser una filera d'esferes escalades: els rocs han
	# de sortir d'un icosaedre desplaçat per soroll, no d'un `SphereMesh`.
	var rock := _read_text(ROCK_ASSET)
	assert_true(not rock.is_empty(), "rock_asset.gd ha d'existir")
	assert_contains(rock, "rock_mesh", "Ha de generar la malla de roc")
	assert_contains(rock, "FastNoiseLite", "El relleu ha de venir de soroll fractal")
	assert_contains(rock, "_icosphere", "Ha de partir d'un icosaedre subdividit")
	var builder := _read_text(BUILDER)
	assert_contains(builder, "ROCK_ASSET.rock_mesh",
		"`boulder()` ha de fer servir els rocs angulars")
	assert_false(builder.contains("MeshFactory.sphere(1.0, 2.0, 12, 6"),
		"`boulder()` ja no ha de fer servir l'esfera llisa")


func test_cliffs_module_builds_the_boundary() -> void:
	var cliffs := _read_text(CLIFFS)
	assert_true(not cliffs.is_empty(), "platja_cliffs.gd ha d'existir")
	for expected in ["_build_gorge", "_build_cove", "_build_south",
			"_build_promontory", "_build_back_talus", "_row_line",
			"_row_curve_path", "_spawn_face"]:
		assert_contains(cliffs, expected, "Falta '%s' al mòdul dels penya-segats" % expected)
	# Cap caixa massissa ni cilindre primitiu: tot són rocs escanejats.
	assert_false(cliffs.contains("solid_box"),
		"Els penya-segats no poden fer servir caixes massisses (bancs plans)")
	assert_false(cliffs.contains("mesh_cylinder"),
		"El promontori no ha de ser un cilindre primitiu")
	for tint_name in ["TINT_LOW", "TINT_MID", "TINT_HIGH", "TINT_WET"]:
		assert_contains(cliffs, tint_name, "Falta l'estrat '%s'" % tint_name)


func test_cliffs_use_scanned_rock_models() -> void:
	# L'aspecte AAA ve dels rocs escanejats (fotogrametria de Poly Haven, CC0),
	# no només de les primitives: el mòdul `rock_model.gd` els carrega i la
	# paleta n'aplica les textures PBR reals.
	var rock_model := _read_text(ROCK_MODEL)
	assert_true(not rock_model.is_empty(), "rock_model.gd ha d'existir")
	assert_contains(rock_model, "polyhaven", "Ha de carregar els models de Poly Haven")
	assert_contains(rock_model, "StaticBody3D", "Els rocs escanejats han de tenir col·lisió")
	assert_contains(rock_model, "_subtree_aabb", "Ha de posar els rocs a terra per l'AABB")
	var cliffs := _read_text(CLIFFS)
	assert_contains(cliffs, "ROCK_MODEL", "Els penya-segats han d'usar rocs escanejats")
	assert_contains(cliffs, "rock_face_01", "Falta la cara de penya-segat escanejada")
	assert_contains(cliffs, "boulder_01", "Falten els blocs escanejats destacats")
	assert_contains(cliffs, "rock_07", "Falten els blocs petits escanejats rock_07")
	var builder := _read_text(BUILDER)
	assert_contains(builder, "scanned_rock", "La paleta ha de tenir material de roca escanejada")
	for id in ["rock_face_01", "boulder_01", "rock_07"]:
		assert_true(ResourceLoader.exists("res://assets/polyhaven/%s/%s.gltf" % [id, id]),
			"Falta l'asset escanejat %s" % id)


func test_terrain_follows_the_path_and_sinks_under_the_sea() -> void:
	for p: Vector3 in PlatjaTerrain.PATH_POINTS:
		if p.z > 14.0:
			assert_true(absf(PlatjaTerrain.height(p.x, p.z) - p.y) < 0.12,
				"El terreny ha de seguir la cota del camí a z %.0f" % p.z)
	assert_true(absf(PlatjaTerrain.height(0.0, 0.0)) < 0.15, "El centre de la cala ha de ser pla")
	assert_true(PlatjaTerrain.height(0.0, -12.0) > -0.32, "La platja ha de quedar fora de l'aigua")
	assert_true(PlatjaTerrain.height(0.0, -26.0) < -0.7, "La sorra s'ha d'enfonsar sota el mar")
	assert_true(PlatjaTerrain.height(31.8, 8.8) > 0.4, "Hi ha d'haver dunes a les vores")
	# Cap graó que el jugador no pugui pujar a la zona de pas.
	var steepest := 0.0
	for iz in range(-20, 76, 2):
		var center := PlatjaTerrain.path_at(maxf(float(iz), 10.0)).x
		for ix in range(-3, 4):
			var x := center + float(ix)
			steepest = maxf(steepest, absf(PlatjaTerrain.height(x + 0.5, iz) - PlatjaTerrain.height(x, iz)) / 0.5)
	assert_true(steepest < 0.6, "Pendent màxim massa fort: %.2f" % steepest)


func test_terrain_is_one_blended_mesh_with_collision() -> void:
	var holder := Node3D.new()
	Engine.get_main_loop().root.add_child(holder)
	track(holder)
	var root := PlatjaTerrain.new().build(holder)
	var cove := root.get_node("SorraDeLaCala") as MeshInstance3D
	var mat := cove.mesh.surface_get_material(0) as ShaderMaterial
	assert_true(mat != null and mat.shader == GroundMaterial.SHADER, "Ha d'usar ground_blend")
	assert_gt(float(mat.get_shader_parameter("shore_amount")), 0.5, "La vora ha de quedar molla")
	for slot in ["albedo_a", "normal_a", "orm_a", "albedo_b", "normal_b", "orm_b"]:
		assert_true(mat.get_shader_parameter(slot) is Texture2D, "Falta la textura %s" % slot)
	assert_eq(root.get_node("ColisioTerra").get_child_count(), 4, "Cada tros ha de tenir col·lisió")
	var tris := 0
	for child in root.get_children():
		if child is MeshInstance3D:
			tris += (child as MeshInstance3D).mesh.surface_get_array_index_len(0) / 3
	assert_true(tris < 60000, "Terreny massa pesat: %d triangles" % tris)
