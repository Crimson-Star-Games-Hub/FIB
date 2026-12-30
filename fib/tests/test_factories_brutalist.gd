@tool
extends McpTestSuite
## Proves del kit Brutalista/Racionalista de les tres fàbriques bessones
## d'El Raso: 38 models GLB fets a Blender, materials PBR, escales, orígens,
## substitació de les peces procedurals i muntatge de les tres escenes.

const FACTORY_SCENES := {
	"conserves": "res://scenes/fabrica_conserves.tscn",
	"hierros": "res://scenes/fabrica_hierros.tscn",
	"textiles": "res://scenes/fabrica_textiles.tscn",
}
const BUILDER := "res://scripts/factory_builder.gd"
const SHELL := "res://scripts/factory_shell.gd"
const ASSETS_SCRIPT := "res://scripts/factory_assets.gd"
const MATERIAL_LIB := "res://scripts/factory_material_library.gd"
const COMMON_PROPS := "res://scripts/factory_common_props.gd"
const THEMES := {
	"conserves": "res://scripts/factory_theme_conserves.gd",
	"hierros": "res://scripts/factory_theme_hierros.gd",
	"textiles": "res://scripts/factory_theme_textiles.gd",
}
const BUILD_PY := "res://assets/models/factories_brutalist_source/build_factories_assets.py"
const BUILD_BLEND := "res://assets/models/factories_brutalist_source/factories_brutalist_source.blend"

const REQUIRED_ALIASES := [
	&"conveyor", &"conveyor_stalled", &"can_tray", &"can_tray_spilled",
	&"labeler", &"labeler_stalled", &"retort", &"brine_tank",
	&"fish_table", &"fish_crate", &"cold_shelf", &"compressor", &"cold_door",
	&"loom", &"loom_broken", &"sewing_table", &"spool_rack", &"spool_rack_tipped",
	&"dye_vat_red", &"dye_vat_blue", &"folding_table", &"cloth_trolley",
	&"forge", &"anvil", &"power_hammer", &"hydraulic_press",
	&"hydraulic_press_stalled", &"bar_rack", &"bar_stack",
	&"overhead_crane", &"cut_saw", &"cut_saw_stalled", &"grinder",
	&"quench_tank", &"workbench", &"locker_row", &"changing_bench",
	&"peg_rail", &"wash_basin", &"office_desk", &"hanging_lamp",
	&"linear_light", &"pallet_crates", &"hand_truck",
	&"crate_open_cans", &"crate_open_parts", &"cardboard_collapsed", &"scrap_pile",
	&"fire_extinguisher", &"hose_reel", &"traffic_cone", &"roof_debris",
]

const OWN_MATERIALS := [
	"MAT_FactoryBrick", "MAT_FactoryBrickDark", "MAT_FactoryGreenSteel",
	"MAT_FactoryRedSteel", "MAT_FactoryBlueSteel", "MAT_FactoryCreamSteel",
	"MAT_FactoryBelt", "MAT_FactoryBrass", "MAT_FactoryDyeRed",
	"MAT_FactoryDyeBlue", "MAT_FactoryBrine", "MAT_FactoryOil",
	"MAT_FactoryClothRed", "MAT_FactoryClothBlue", "MAT_FactoryClothCream",
]
const SPECIAL_MATERIALS := ["MAT_FactoryGlow"]
const WALL_ALIASES := [&"hose_reel", &"peg_rail", &"wash_basin"]
const CEILING_ALIASES := [&"hanging_lamp", &"linear_light"]


func suite_name() -> String:
	return "fabriques_brutalist"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _load_asset(alias: StringName) -> Node3D:
	var path := FactoryAssets.path_for(String(alias))
	assert_true(ResourceLoader.exists(path), "Falta el GLB %s" % path)
	var ps := load(path) as PackedScene
	assert_true(ps != null, "No es pot carregar %s" % path)
	var inst := ps.instantiate() as Node3D
	assert_true(inst != null, "No s'ha pogut instanciar %s" % path)
	return inst


func _aabb(node: Node3D) -> AABB:
	var boxes: Array[AABB] = []
	MansionAssets._collect_aabbs(node, Transform3D.IDENTITY, boxes)
	assert_gt(boxes.size(), 0, "L'asset %s ha de tenir malla" % node.name)
	var out := boxes[0]
	for i in range(1, boxes.size()):
		out = out.merge(boxes[i])
	return out


func _collect_meshes(node: Node, out: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append(node as MeshInstance3D)
	for c in node.get_children():
		_collect_meshes(c, out)


func test_factories_use_brutalist_shell_and_blender_assets() -> void:
	for path in [BUILDER, SHELL, ASSETS_SCRIPT, MATERIAL_LIB, COMMON_PROPS]:
		assert_true(ResourceLoader.exists(path), "Ha d'existir %s" % path)
	for theme in FACTORY_SCENES:
		var scene_text := _read_text(String(FACTORY_SCENES[theme]))
		assert_false(scene_text.contains("pack_prop_dresser.gd"),
			"%s no ha de portar PackPropDresser" % scene_text)
		assert_contains(scene_text, "res://scripts/factory_world.gd", "L'escena ha de tenir el món")
		var theme_text := _read_text(String(THEMES[theme]))
		assert_contains(theme_text, "factory_assets.gd", "El tema '%s' ha d'instanciar els GLB de Blender" % theme)
		assert_contains(theme_text, "ASSETS.spawn", "El tema '%s' ha de fer servir FactoryAssets" % theme)
	var builder_text := _read_text(BUILDER)
	assert_false(builder_text.contains("func conveyor("), "La cinta transportadora ja no es construeix per codi")
	assert_false(builder_text.contains("func crate("), "Les caixes ja no es construeixen per codi")
	assert_false(builder_text.contains("func machine("), "La maquinària ja no es construeix per codi")
	var shell_text := _read_text(SHELL)
	assert_contains(shell_text, "formigó", "L'arquitectura ha de ser de formigó vist")
	assert_contains(shell_text, "ROOF_ANGLE_DEG", "La coberta en dent de serra ha d'existir")
	assert_contains(shell_text, "build_service_ceilings", "Falten els sostres tècnics de la franja de serveis")
	assert_contains(shell_text, "high_window", "Falten les finestres altes industrials")
	var common_text := _read_text(COMMON_PROPS)
	assert_contains(common_text, "hanging_lamp", "Falten els fanals industrials")
	assert_contains(common_text, "locker_row", "Falten els armaris del vestidor")
	assert_contains(common_text, "pallet_crates", "Falten els palets del moll")
	assert_contains(common_text, "office_desk", "Falta l'escriptori de l'oficina")
	assert_contains(common_text, "cardboard_collapsed", "Falta el cartró xafat de l'oficina")
	assert_contains(common_text, "crate_open_cans", "Falta la caixa oberta del moll")
	var world_text := _read_text("res://scripts/factory_world.gd")
	assert_contains(world_text, "factory_wear.gd", "El món ha de muntar FactoryWear")
	assert_contains(world_text, "_build_wear", "El món ha de cridar el mòdul de desgast")
	var wear_text := _read_text("res://scripts/factory_wear.gd")
	assert_contains(wear_text, "class_name FactoryWear", "Ha d'existir el mòdul FactoryWear")
	assert_contains(wear_text, "_rust_streaks", "Falten els regalims de rovell sota els finestrals")
	assert_contains(wear_text, "_conserves_wear", "Falten el gel i els regalims de la cambra freda")
	assert_contains(wear_text, "_hierros_wear", "Falten el sutge i l'oli de la forja i la premsa")
	assert_contains(wear_text, "_textiles_wear", "Falten els tints i els retalls tèxtils")
	var conserves_text := _read_text(THEMES["conserves"])
	for token in ["conveyor_stalled", "can_tray_spilled", "labeler_stalled", "crate_open_cans", "cardboard_collapsed", "retort", "brine_tank", "fish_table", "cold_shelf", "compressor", "cold_door"]:
		assert_contains(conserves_text, token, "Conserves del Mar ha de tenir '%s'" % token)
	var hierros_text := _read_text(THEMES["hierros"])
	for token in ["forge", "anvil", "power_hammer", "hydraulic_press_stalled", "cut_saw_stalled", "crate_open_parts", "cardboard_collapsed", "scrap_pile", "bar_rack", "bar_stack", "overhead_crane", "grinder", "quench_tank", "workbench"]:
		assert_contains(hierros_text, token, "Hierros del Mar ha de tenir '%s'" % token)
	var textiles_text := _read_text(THEMES["textiles"])
	for token in ["loom", "loom_broken", "sewing_table", "spool_rack_tipped", "crate_open_parts", "cardboard_collapsed", "scrap_pile", "folding_table", "cloth_trolley", "dye_vat_red", "dye_vat_blue"]:
		assert_contains(textiles_text, token, "Textiles Ruiz ha de tenir '%s'" % token)


func test_all_factory_assets_exist_with_materials_and_masks() -> void:
	assert_eq(FactoryAssets.MODELS.size(), REQUIRED_ALIASES.size(),
		"Tots els àlies del kit han d'estar registrats a FactoryAssets.MODELS")
	for alias in REQUIRED_ALIASES:
		assert_true(FactoryAssets.MODELS.has(alias), "Àlies de fàbrica '%s' registrat" % alias)
		var inst := _load_asset(alias)
		var meshes: Array[MeshInstance3D] = []
		_collect_meshes(inst, meshes)
		assert_gt(meshes.size(), 0, "%s ha de tenir una malla" % alias)
		var surfaces := 0
		for mi in meshes:
			for s in range(mi.mesh.get_surface_count()):
				surfaces += 1
				var mat := mi.mesh.surface_get_material(s)
				assert_true(mat != null, "%s superfície %d sense material" % [alias, s])
				var mat_name := String(mat.resource_name)
				assert_true(mat_name.begins_with("MAT_"), "%s: material MAT_* (trobat %s)" % [alias, mat_name])
				assert_true(FactoryMaterialLibrary.get_material(mat_name) != null,
					"%s: material '%s' inexistent" % [alias, mat_name])
				var arrays := mi.mesh.surface_get_arrays(s)
				var colors = arrays[Mesh.ARRAY_COLOR]
				assert_true(colors != null and (colors as PackedColorArray).size() > 0,
					"%s superfície %d sense color de vèrtex de desgast" % [alias, s])
		assert_gt(surfaces, 0, "%s ha de tenir superfícies" % alias)
		var box := _aabb(inst)
		assert_gt(box.size.y, 0.012, "%s ha de tenir gruix real" % alias)
		inst.free()


func test_factory_assets_real_world_scale_and_origins() -> void:
	for alias in REQUIRED_ALIASES:
		var inst := _load_asset(alias)
		var box := _aabb(inst)
		if alias in WALL_ALIASES:
			assert_true(absf(box.position.z) <= 0.03,
				"%s ha de tenir el pla de paret a z=0 (min_z=%.3f)" % [alias, box.position.z])
		elif alias in CEILING_ALIASES:
			assert_true(absf(box.end.y) <= 0.04,
				"%s ha de penjar del sostre amb el montatge a Y=0 (max_y=%.3f)" % [alias, box.end.y])
		elif alias == &"overhead_crane":
			assert_true(box.position.y > 1.0 and box.end.y > 9.5,
				"El pont grua ha d'anar de la cota del ganxo fins a la coberta")
		else:
			assert_true(absf(box.position.y) <= (0.06 if alias == &"roof_debris" else 0.03),
				"%s ha de reposar a Y=0 (min_y=%.3f)" % [alias, box.position.y])
		inst.free()
	var checks := {
		&"conveyor": {"size": Vector3(4.10, 0.98, 1.24), "tol": 0.15},
		&"conveyor_stalled": {"size": Vector3(4.26, 1.04, 1.88), "tol": 0.16},
		&"can_tray_spilled": {"size": Vector3(1.55, 0.36, 1.14), "tol": 0.12},
		&"labeler_stalled": {"size": Vector3(3.52, 2.78, 2.10), "tol": 0.20},
		&"crate_open_cans": {"size": Vector3(1.46, 0.61, 0.75), "tol": 0.12},
		&"crate_open_parts": {"size": Vector3(1.43, 0.55, 0.70), "tol": 0.12},
		&"cardboard_collapsed": {"size": Vector3(1.56, 0.46, 1.17), "tol": 0.15},
		&"scrap_pile": {"size": Vector3(1.31, 0.45, 1.22), "tol": 0.15},
		&"spool_rack_tipped": {"size": Vector3(2.68, 0.51, 1.74), "tol": 0.15},
		&"hydraulic_press_stalled": {"size": Vector3(2.84, 3.30, 2.31), "tol": 0.20},
		&"cut_saw_stalled": {"size": Vector3(3.06, 2.01, 1.97), "tol": 0.20},
		&"locker_row": {"size": Vector3(3.84, 2.24, 0.63), "tol": 0.12},
		&"hanging_lamp": {"size": Vector3(0.76, 2.88, 0.76), "tol": 0.12},
		&"linear_light": {"size": Vector3(1.60, 0.17, 0.21), "tol": 0.08},
		&"overhead_crane": {"size": Vector3(28.82, 6.51, 0.98), "tol": 0.30},
		&"fish_table": {"size": Vector3(2.57, 1.20, 1.14), "tol": 0.15},
		&"workbench": {"size": Vector3(2.14, 1.88, 1.28), "tol": 0.15},
		&"pallet_crates": {"size": Vector3(1.12, 1.04, 1.06), "tol": 0.15},
	}
	for alias in checks.keys():
		var inst := _load_asset(alias)
		var box := _aabb(inst)
		var exp: Vector3 = checks[alias]["size"]
		var tol: float = float(checks[alias]["tol"])
		assert_true(absf(box.size.x - exp.x) <= tol, "%s X %.2f vs %.2f" % [alias, box.size.x, exp.x])
		assert_true(absf(box.size.y - exp.y) <= tol, "%s Y %.2f vs %.2f" % [alias, box.size.y, exp.y])
		assert_true(absf(box.size.z - exp.z) <= tol, "%s Z %.2f vs %.2f" % [alias, box.size.z, exp.z])
		inst.free()
	# La forja ha d'arribar fins a la coberta (xemeneia de 10 m).
	var forge := _load_asset(&"forge")
	var fb := _aabb(forge)
	assert_true(fb.size.y > 9.6, "La forja ha de tenir xemeneia fins a la coberta (%.2f m)" % fb.size.y)
	assert_true(fb.size.x > 2.8 and fb.size.z > 2.4, "La forja ha de tenir cos de totxo ampli")
	forge.free()
	# El teler trencat ha de ser un asset propi.
	var broken := _load_asset(&"loom_broken")
	assert_gt(_aabb(broken).size.x, 1.5, "El teler trencat ha de tenir amplada real")
	broken.free()


func test_factory_material_library_and_reuse() -> void:
	for mat_name in OWN_MATERIALS:
		assert_true(FactoryMaterialLibrary.DEFS.has(mat_name), "Falta el material '%s'" % mat_name)
		var m := FactoryMaterialLibrary.get_material(mat_name)
		assert_true(m is ShaderMaterial, "'%s' ha de ser ShaderMaterial" % mat_name)
		if m is ShaderMaterial:
			assert_true((m as ShaderMaterial).get_shader_parameter("albedo_tex") != null,
				"'%s' sense albedo" % mat_name)
	for mat_name in SPECIAL_MATERIALS:
		assert_true(FactoryMaterialLibrary.SPECIALS.has(mat_name), "Falta l'especial '%s'" % mat_name)
		var m2 := FactoryMaterialLibrary.get_material(mat_name)
		assert_true(m2 is StandardMaterial3D, "'%s' ha de ser StandardMaterial3D" % mat_name)
		if m2 is StandardMaterial3D:
			assert_true((m2 as StandardMaterial3D).emission_enabled, "'%s' ha de tenir emissió" % mat_name)
	# Materials compartits resolts amb BrutalistMaterialLibrary/Hero.
	assert_true(FactoryMaterialLibrary.get_material("MAT_BlackPaint") != null,
		"MAT_BlackPaint s'ha de resoldre via BrutalistMaterialLibrary")
	assert_true(FactoryMaterialLibrary.get_material("MAT_Steel") != null,
		"MAT_Steel s'ha de resoldre via HeroMaterialLibrary")
	for spec in [["MAT_HazardYellow", "MAT_HazardYellow"], ["MAT_GlassDirty", "MAT_GlassDirty"]]:
		assert_true(FactoryMaterialLibrary.get_material(String(spec[0])) != null,
			"Falta el material compartit %s" % spec[0])


func test_build_sources_exist() -> void:
	assert_true(FileAccess.file_exists(BUILD_PY), "Ha d'existir l'script de Blender de les fàbriques")
	assert_true(FileAccess.file_exists(BUILD_BLEND), "Ha d'existir el .blend font de les fàbriques")
	var build_text := _read_text(BUILD_PY)
	assert_contains(build_text, "def build_and_save", "L'script ha de poder reconstruir i desar tots els GLB")
	assert_contains(build_text, "def validate", "L'script ha de validar les malles")
	assert_contains(build_text, "brutalist_asset_lib", "Cal reutilitzar la llibreria comuna brutalista")


func test_factory_scenes_build_with_assets_and_exit_door() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	for theme in FACTORY_SCENES:
		var path := String(FACTORY_SCENES[theme])
		var ps := load(path) as PackedScene
		assert_true(ps != null, "No es pot carregar %s" % path)
		if ps == null:
			continue
		var inst := ps.instantiate()
		tree.root.add_child(inst)
		track(inst)
		assert_true(inst.find_child("PortaSortidaElRaso", true, false) != null,
			"%s ha de tenir la porta de sortida" % path)
		var heroes := _count_hero_nodes(inst)
		assert_gt(heroes, 18, "%s ha d'instanciar els assets hero de Blender" % path)
		assert_true(inst.find_child("MollCarrega", true, false) != null,
			"%s ha de tenir el moll de càrrega" % path)
		assert_true(inst.find_child("Desgast", true, false) != null,
			"%s ha de muntar els decals de desgast de FactoryWear" % path)
		if theme == "conserves":
			assert_true(inst.find_child("CambraFreda", true, false) != null,
				"Conserves del Mar ha de tenir la cambra freda")
			assert_true(inst.find_child("LiniaEnllaunat", true, false) != null,
				"Conserves del Mar ha de tenir la línia d'enllaunat")
			assert_true(inst.find_child("Hero_FB_ConveyorStalled", true, false) != null,
				"Falta el mòdul de cinta aturat a Conserves del Mar")
			assert_true(inst.find_child("Hero_FB_LabelerStalled", true, false) != null,
				"Falta l'etiquetadora aturada a Conserves del Mar")
			var fish_tables := inst.get_node_or_null("World/Mobiliari/TaulesPeix")
			assert_true(fish_tables != null, "Falta el grup de taules de peix")
			var fish_crates := 0
			if fish_tables != null:
				for child in fish_tables.get_children():
					if not (child is Node3D and child.has_meta(&"fib_asset")):
						continue
					var box := _world_aabb(child)
					if box.size.y >= 0.5:
						continue
					fish_crates += 1
					var cy := (child as Node3D).position.y
					assert_true(cy <= 0.97,
						"Les caixes de peix no poden quedar flotant sobre la taula (y=%.2f)" % cy)
			assert_eq(fish_crates, 5, "Conserves del Mar ha de tenir cinc caixes de peix")
		elif theme == "hierros":
			assert_true(inst.find_child("Forja", true, false) != null, "Hierros del Mar ha de tenir la forja")
			assert_true(inst.find_child("PontGrup", true, false) != null, "Hierros del Mar ha de tenir el pont grua")
			assert_true(inst.find_child("Hero_FB_HydraulicPressStalled", true, false) != null,
				"Falta la premsa aturada a Hierros del Mar")
			assert_true(inst.find_child("Hero_FB_CutSawStalled", true, false) != null,
				"Falta la serra aturada a Hierros del Mar")
			assert_true(inst.find_child("Hero_FB_ScrapPile", true, false) != null,
				"Falta el munt de ferralla a Hierros del Mar")
		else:
			assert_true(inst.find_child("Telers", true, false) != null, "Textiles Ruiz ha de tenir els telers")
			assert_true(inst.find_child("Tintoreria", true, false) != null, "Textiles Ruiz ha de tenir la tintoreria")
			assert_true(inst.find_child("Hero_FB_SpoolRackTipped", true, false) != null,
				"Falta la prestatgeria de bobines tombada a Textiles Ruiz")
		_check_factory_interior(inst, theme)


func test_labeler_has_no_coplanar_faces() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	for alias in [&"labeler", &"labeler_stalled"]:
		var inst := _load_asset(alias)
		tree.root.add_child(inst)
		track(inst)
		var conflicts := ZfightGuard.find_conflicts(inst,
			{"ignore_same_material": false, "max_conflicts": 20})
		assert_eq(conflicts.size(), 0,
			"El model '%s' no pot tenir cares coplanars (finestra, panells, nanses o potes)" % alias)


func _check_factory_interior(inst: Node, theme: String) -> void:
	# Les obertures de la paret de serveis i de la façana nord han de quedar
	# lliures de sòcol, juntes, forats de tirant i decals.
	var openings := [
		["oficina", AABB(Vector3(-12.4, 0.0, -5.36), Vector3(1.8, 2.6, 0.72))],
		["vestidor", AABB(Vector3(-7.4, 0.0, -5.36), Vector3(1.8, 2.6, 0.72))],
		["moll interior", AABB(Vector3(-4.0, 0.0, -5.36), Vector3(8.0, 6.0, 0.72))],
		["sala tècnica", AABB(Vector3(8.6, 0.0, -5.36), Vector3(1.8, 2.6, 0.72))],
		["entrada", AABB(Vector3(-12.5, 0.0, -10.3), Vector3(2.0, 2.8, 0.6))],
		["moll exterior", AABB(Vector3(-4.0, 0.0, -10.3), Vector3(8.0, 6.0, 0.6))],
	]
	var details := inst.get_node_or_null("World/DetallsParets")
	assert_true(details != null, "%s ha de tenir DetallsParets" % theme)
	if details != null:
		var detail_meshes: Array[MeshInstance3D] = []
		_collect_meshes(details, detail_meshes)
		for m in detail_meshes:
			var mi := m as MeshInstance3D
			var box := mi.global_transform * mi.get_aabb()
			for o in openings:
				assert_false(box.intersects(o[1]),
					"%s: %s no pot quedar dins de l'obertura %s" % [theme, mi.get_path(), o[0]])
	# El desgast no pot quedar fora dels límits interiors (decoració flotant).
	var wear := inst.get_node_or_null("World/Desgast")
	assert_true(wear != null, "%s ha de tenir Desgast" % theme)
	if wear != null:
		var wear_meshes: Array[MeshInstance3D] = []
		_collect_meshes(wear, wear_meshes)
		for m in wear_meshes:
			var mi2 := m as MeshInstance3D
			var c := (mi2.global_transform * mi2.get_aabb()).get_center()
			assert_true(c.x >= -14.78 and c.x <= 14.78 and c.z >= -9.78 and c.z <= 9.78
					and c.y >= 0.0 and c.y <= 10.05,
				"%s: decal de desgast fora de la nau a %s" % [theme, str(c)])
	# Cap prop no pot quedar flotant sense tocar terra, paret, sostre o un altre prop.
	var all_meshes: Array[MeshInstance3D] = []
	_collect_meshes(inst, all_meshes)
	var props: Array = []
	_collect_props(inst, props)
	assert_gt(props.size(), 40, "%s ha de tenir props de Blender" % theme)
	for prop in props:
		var pa := _world_aabb(prop)
		if pa.position.y <= 0.03:
			continue
		var best := 1e9
		for m in all_meshes:
			if prop.is_ancestor_of(m):
				continue
			var mi3 := m as MeshInstance3D
			var mb := mi3.global_transform * mi3.get_aabb()
			best = minf(best, _aabb_gap(pa, mb))
		assert_true(best <= 0.015,
			"%s: el prop %s queda flotant (forat %.3f m)" % [theme, prop.get_path(), best])


func _collect_props(node: Node, out: Array) -> void:
	if node is Node3D and node.has_meta(&"fib_asset"):
		out.append(node)
		return
	for c in node.get_children():
		_collect_props(c, out)


func _world_aabb(node: Node) -> AABB:
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(node, meshes)
	if meshes.is_empty():
		return AABB()
	var first := meshes[0] as MeshInstance3D
	var out := first.global_transform * first.get_aabb()
	for i in range(1, meshes.size()):
		var mi := meshes[i] as MeshInstance3D
		out = out.merge(mi.global_transform * mi.get_aabb())
	return out


func _aabb_gap(a: AABB, b: AABB) -> float:
	var dx := maxf(0.0, maxf(b.position.x - a.end.x, a.position.x - b.end.x))
	var dy := maxf(0.0, maxf(b.position.y - a.end.y, a.position.y - b.end.y))
	var dz := maxf(0.0, maxf(b.position.z - a.end.z, a.position.z - b.end.z))
	return Vector3(dx, dy, dz).length()


func _count_hero_nodes(node: Node) -> int:
	var total := 0
	if node is Node3D and String(node.name).begins_with("Hero_"):
		total += 1
	for child in node.get_children():
		total += _count_hero_nodes(child)
	return total
