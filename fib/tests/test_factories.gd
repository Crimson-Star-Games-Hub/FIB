@tool
extends McpTestSuite
## Tests dels interiors de les **tres fàbriques bessones** del polígon
## industrial de El Raso: escenes, planta compartida, producció específica,
## portes des del carrer i mapes.

const FACTORY_SCENES := {
	"conserves": "res://scenes/fabrica_conserves.tscn",
	"hierros": "res://scenes/fabrica_hierros.tscn",
	"textiles": "res://scenes/fabrica_textiles.tscn",
}
const FACTORY_WORLD := "res://scripts/factory_world.gd"
const FACTORY_SCENE := "res://scripts/location_scene.gd"
const FACTORY_LAYOUT := "res://scripts/factory_layout.gd"
const FACTORY_BUILDER := "res://scripts/factory_builder.gd"
const FACTORY_COMMON_PROPS := "res://scripts/factory_common_props.gd"
const FACTORY_THEMES := {
	"conserves": "res://scripts/factory_theme_conserves.gd",
	"hierros": "res://scripts/factory_theme_hierros.gd",
	"textiles": "res://scripts/factory_theme_textiles.gd",
}
const RASO_WORLD := "res://scripts/raso_world.gd"
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")


func suite_name() -> String:
	return "fabriques"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func test_scenes_exist_and_follow_visual_standard() -> void:
	for script_path in [FACTORY_WORLD, FACTORY_SCENE, FACTORY_LAYOUT,
			FACTORY_BUILDER, FACTORY_COMMON_PROPS]:
		assert_true(ResourceLoader.exists(script_path),
			"Ha d'existir %s" % script_path)
	for theme in FACTORY_SCENES:
		var path: String = FACTORY_SCENES[theme]
		assert_true(ResourceLoader.exists(path), "Ha d'existir %s" % path)
		var text := _read_text(path)
		assert_contains(text, "res://scripts/location_scene.gd",
			"%s ha de tenir el director comú" % path)
		assert_contains(text, "res://scripts/factory_world.gd",
			"%s ha de generar el món per codi" % path)
		assert_contains(text, "res://scripts/hud.gd", "%s ha de tenir HUD" % path)
		assert_contains(text, "res://scenes/post_process.tscn",
			"%s ha de tenir la vinyeta" % path)
		assert_contains(text, "WorldEnvironment", "%s ha de tenir entorn 3D" % path)
		assert_contains(text, "tonemap_mode = 3", "%s ha d'usar ACES" % path)
		assert_contains(text, "glow_enabled = true", "%s ha de tenir glow" % path)
		assert_contains(text, "ssao_enabled = true", "%s ha de tenir SSAO" % path)
		assert_contains(text, "volumetric_fog_enabled = true",
			"%s ha de tenir boira volumètrica" % path)
		assert_contains(text, "directional_shadow_mode = 0",
			"%s ha de fer servir una sola cascada d'ombra" % path)
		assert_contains(text, "directional_shadow_max_distance = 45.0",
			"%s ha de limitar l'abast de les ombres" % path)
		assert_contains(text, "[node name=\"Player\"", "%s ha de tenir jugador" % path)
		assert_contains(text, "theme = \"%s\"" % theme,
			"%s ha de declarar el tema '%s'" % [path, theme])


func test_exterior_doors_lead_inside() -> void:
	var text := _read_text(RASO_WORLD)
	assert_contains(text, "_build_factory_door", "Falta la porta funcional de les naus")
	assert_contains(text, "FACTORY_DOOR_STEP_H", "La porta exterior ha de tenir un graó propi")
	assert_contains(text, "front_z - 0.27", "La porta exterior ha d'anar per davant de la cimentació")
	assert_contains(text, "_mat(\"brut_steel\")", "El panell exterior ha de ser acer PBR")
	assert_contains(text, "_mat(\"brut_rust\")", "La ferramenta exterior ha de ser rovell PBR")
	assert_contains(_read_text(FACTORY_WORLD), "door.panel_material = _mat(\"steel\")",
		"El panell interior ha de fer servir el mateix acer PBR que l'exterior")
	assert_contains(text, "SceneTransitionsScript.scene_path(scene_id)",
		"La porta ha de carregar l'escena registrada a SceneTransitions")
	assert_contains(text, "Entrar a Conserves del Mar [E]", "Falta el prompt de conserves")
	assert_contains(text, "Entrar a Hierros del Mar [E]", "Falta el prompt del ferro")
	assert_contains(text, "Entrar a Textiles Ruiz [E]", "Falta el prompt dels tèxtils")
	assert_false(text.contains("La fàbrica està tancada"),
		"Les fàbriques ja no poden ser placeholders sense interior")
	for theme in FACTORY_SCENES:
		var scene_id := "fabrica_%s" % theme
		assert_true(SceneTransitionsScript.scene_path(scene_id) != "",
			"Falta l'escena '%s' a SceneTransitions" % scene_id)


func test_shared_layout_is_used_by_all_three() -> void:
	var script = load(FACTORY_LAYOUT)
	assert_true(script != null, "factory_layout.gd s'ha de poder carregar")
	if script != null:
		var constants: Dictionary = script.get_script_constant_map()
		assert_eq(float(constants.get("FLOOR_H", 0.0)), 10.0,
			"Les tres naus han de compartir alçada interior")
		assert_eq(float(constants.get("X_HALF", 0.0)), 15.0,
			"Les tres naus han de compartir amplada")
		assert_eq(float(constants.get("Z_HALF", 0.0)), 10.0,
			"Les tres naus han de compartir fondària")
		assert_eq(float(constants.get("ENTRANCE_X", 0.0)), -11.5,
			"L'entrada ha de coincidir amb la porta exterior")
		var themes: Dictionary = constants.get("THEMES", {})
		assert_eq(themes.size(), 3, "Hi ha d'haver exactament tres temes")
		for theme in FACTORY_SCENES:
			assert_true(themes.has(theme), "Falta el tema '%s'" % theme)

	var world := _read_text(FACTORY_WORLD)
	for expected in ["_build_shell", "_build_floor", "_build_outer_walls",
			"_build_service_walls", "_build_roof", "_build_common_props",
			"_build_theme_props", "_build_doors"]:
		assert_contains(world, expected, "Falta '%s' al món de les fàbriques" % expected)
	var common := _read_text(FACTORY_COMMON_PROPS)
	for expected in ["_build_office", "_build_changing_room", "_build_loading_dock",
			"_build_hall_details"]:
		assert_contains(common, expected, "Falta '%s' als detalls comuns" % expected)
	for path in FACTORY_THEMES.values():
		assert_contains(world, path.trim_prefix("res://scripts/"),
			"El món ha de carregar el mòdul %s" % path)


func test_each_factory_has_its_own_production() -> void:
	var expected := {
		"conserves": ["_build_canning_line", "conveyor", "CambraFreda", "tank"],
		"hierros": ["_build_forge", "EnclusaIMartell", "Premsa", "PontGrup"],
		"textiles": ["_loom", "Telers", "Tintoreria", "Enderroc"],
	}
	for theme in FACTORY_THEMES:
		var path: String = FACTORY_THEMES[theme]
		assert_true(ResourceLoader.exists(path), "Ha d'existir %s" % path)
		var text := _read_text(path)
		for token in expected[theme]:
			assert_contains(text, String(token),
				"El tema '%s' ha de tenir '%s'" % [theme, token])


func test_factories_map_matches_scene() -> void:
	var common_names := ["Oficina d'entrada", "Vestidor", "Moll de càrrega"]
	var specific := {
		"fabrica_conserves": ["Cambra freda", "Nau d'enllaunat"],
		"fabrica_hierros": ["Tall de ferro", "Nau de forja"],
		"fabrica_textiles": ["Tintoreria", "Nau de telers"],
	}
	for map_id in specific:
		assert_eq(MapScreen.map_id_for_scene("res://scenes/%s.tscn" % map_id), map_id)
		var floors := MapScreen.floor_names_for_map(map_id)
		assert_eq(floors.size(), 1, "%s ha de ser d'una sola planta" % map_id)
		var bounds := MapScreen.bounds_for_map(map_id)
		assert_eq(float(bounds.x0), -15.0)
		assert_eq(float(bounds.x1), 15.0)
		assert_eq(float(bounds.z0), -10.0)
		assert_eq(float(bounds.z1), 10.0)
		var names: Array = []
		for room in MapScreen.rooms_in_map(map_id):
			names.append(String(room.name))
		for name in common_names + specific[map_id]:
			assert_true(names.has(name), "Falta la zona '%s' al mapa %s" % [name, map_id])


func test_factory_map_labels_do_not_overlap() -> void:
	var canvas := MapScreen.MapCanvas.new()
	Engine.get_main_loop().root.add_child(canvas)
	track(canvas)
	var view := Vector2(680, 430)
	canvas.size = view
	for map_id in ["fabrica_conserves", "fabrica_hierros", "fabrica_textiles"]:
		canvas.set_bounds(MapScreen.bounds_for_map(map_id))
		canvas.rooms = MapScreen.rooms_for_map(map_id, 0)
		canvas.floor = 0
		canvas.has_player = false
		var layouts := canvas.label_layouts(view, 1.0)
		assert_gt(layouts.size(), 3, "%s ha de mostrar les zones al mapa" % map_id)
		for i in range(layouts.size()):
			for j in range(i + 1, layouts.size()):
				var a: Rect2 = layouts[i]["rect"]
				var b: Rect2 = layouts[j]["rect"]
				assert_false(a.intersects(b),
					"%s: les etiquetes '%s' i '%s' no es poden solapar" % [
						map_id, String(layouts[i]["text"]), String(layouts[j]["text"])])


func test_return_transitions_are_declared() -> void:
	var return_x := {
		"conserves": -55.5,
		"hierros": -11.5,
		"textiles": 32.5,
	}
	for theme in FACTORY_SCENES:
		var scene_id := "fabrica_%s" % theme
		var entrance_id := StringName("%s_from_raso" % scene_id)
		var entrance := SceneTransitionsScript.arrival(entrance_id)
		assert_false(entrance.is_empty(), "Falta l'arribada '%s'" % entrance_id)
		assert_eq(String(entrance.get("scene", "")), scene_id,
			"L'arribada '%s' ha d'anar a la fàbrica" % entrance_id)
		var inside: Vector3 = entrance.get("position", Vector3.ZERO)
		assert_true(inside.x > -15.0 and inside.x < 15.0 and inside.z > -10.0
			and inside.z < 10.0, "L'entrada ha de quedar dins de la nau")
		var exit_id := StringName("raso_from_%s" % scene_id)
		var exit := SceneTransitionsScript.arrival(exit_id)
		assert_false(exit.is_empty(), "Falta la tornada '%s'" % exit_id)
		assert_eq(String(exit.get("scene", "")), "raso",
			"La tornada '%s' ha d'anar a El Raso" % exit_id)
		var outside: Vector3 = exit.get("position", Vector3.ZERO)
		assert_eq(outside.x, float(return_x[theme]),
			"La sortida ha de quedar davant de la porta de la nau")
		assert_true(outside.z < 80.0, "La sortida ha de quedar fora de la façana")


func test_interiors_have_no_npcs_yet() -> void:
	# Decisió de la sessió: construir els interiors sense NPCs. Quan s'hi
	# afegeixin, aquesta prova s'haurà d'actualitzar amb el nou spawner.
	for path in FACTORY_SCENES.values():
		var text := _read_text(path)
		assert_false(text.contains("npc_spawner"),
			"%s no ha de tenir cap spawner d'NPCs encara" % path)
		assert_false(text.contains("[node name=\"NPCs\""),
			"%s no ha de tenir cap node d'NPCs encara" % path)
