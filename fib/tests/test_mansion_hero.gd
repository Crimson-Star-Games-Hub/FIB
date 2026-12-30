@tool
extends McpTestSuite
## Proves dels assets hero Art Deco de la mansió (fets a Blender) i de la
## retirada dels packs PSX/retro d'aquesta escena.

const REQUIRED_ALIASES := [
	&"column", &"monument", &"chandelier", &"sconce", &"relief", &"table",
	&"chair", &"candelabra", &"bed", &"desk", &"safe", &"sofa", &"armchair",
	&"coffee_table", &"console", &"display", &"planter", &"rug", &"nightstand",
	&"table_lamp", &"plate", &"books", &"counter", &"sink", &"range", &"fridge",
	&"pantry", &"wardrobe", &"streetlamp", &"gate_pillar",
]


func suite_name() -> String:
	return "mansion_hero"


func _load_asset(alias: StringName) -> Node3D:
	var path := MansionAssets.path_for(String(alias))
	assert_true(ResourceLoader.exists(path), "Falta el GLB hero %s" % path)
	var ps := load(path) as PackedScene
	assert_true(ps != null, "No es pot carregar %s" % path)
	var inst := ps.instantiate() as Node3D
	assert_true(inst != null, "No s'ha pogut instanciar %s" % path)
	return inst


func _aabb(node: Node3D) -> AABB:
	var boxes: Array[AABB] = []
	MansionAssets._collect_aabbs(node, Transform3D.IDENTITY, boxes)
	assert_gt(boxes.size(), 0, "L'asset %s ha de tenir alguna malla" % node.name)
	var out := boxes[0]
	for i in range(1, boxes.size()):
		out = out.merge(boxes[i])
	return out


func test_scene_uses_hero_dresser_without_pack_assets() -> void:
	var main_text := FileAccess.get_file_as_string("res://scenes/main.tscn")
	assert_contains(main_text, "res://scripts/prop_dresser.gd", "main.tscn usa PropDresser")
	assert_false(main_text.contains("pack_prop_dresser.gd"),
		"main.tscn no ha de tenir PackPropDresser (packs PSX/retro)")
	var dresser_text := FileAccess.get_file_as_string("res://scripts/prop_dresser.gd")
	assert_false(dresser_text.contains("assets/Production"), "PropDresser no ha de referenciar assets/Production")
	assert_false(dresser_text.contains("PSX Mega Pack"), "PropDresser no ha de referenciar PSX Mega Pack")
	assert_true(dresser_text.contains("MansionAssetsScript"), "PropDresser ha de carregar els assets hero")
	assert_contains(dresser_text, "apply_shadow_policy(self)", "Els props hero han d'aplicar la política d'ombres")
	var builder_text := FileAccess.get_file_as_string("res://scripts/art_deco_builder.gd")
	assert_contains(builder_text, "MansionAssetsScript", "El builder ha d'usar els assets hero")
	assert_false(builder_text.contains("assets/Production"), "El builder no ha de referenciar assets/Production")


## Les portes interactives de la mansió no poden quedar encastades al marc
## daurat (0,4 m de gruix, que entra 0,2 m dins l'obertura): la fulla ha de
## cabre dins l'obertura lliure amb un marge perquè en girar no toqui el marc.
func test_interactive_doors_fit_inside_the_gilded_frames() -> void:
	var builder_text := FileAccess.get_file_as_string("res://scripts/art_deco_builder.gd")
	assert_contains(builder_text, "const DOOR_FRAME_TRIM := 0.20",
		"El marge del marc de porta ha d'estar definit com a constant")
	assert_contains(builder_text, "const DOOR_EDGE_MARGIN := 0.01",
		"El marge de la fulla respecte del marc ha d'estar definit com a constant")
	assert_contains(builder_text, "(x1 - x0) - 2.0 * (DOOR_FRAME_TRIM + DOOR_EDGE_MARGIN)",
		"Les portes en mur X han de descomptar el gruix del marc a les dues bandes")
	assert_contains(builder_text, "(z1 - z0) - 2.0 * (DOOR_FRAME_TRIM + DOOR_EDGE_MARGIN)",
		"Les portes en mur Z han de descomptar el gruix del marc a les dues bandes")
	assert_contains(builder_text, "(y1 - y0) - DOOR_FRAME_TRIM - DOOR_EDGE_MARGIN",
		"Les portes han de descomptar la llinda del marc per dalt")


func test_all_hero_assets_exist_and_have_materials_and_vertex_masks() -> void:
	for alias in REQUIRED_ALIASES:
		assert_true(MansionAssets.MODELS.has(alias), "Àlies '%s' registrat" % alias)
		var inst := _load_asset(alias)
		var meshes: Array[MeshInstance3D] = []
		_collect_meshes(inst, meshes)
		assert_gt(meshes.size(), 0, "%s ha de tenir una malla" % alias)
		var surfaces := 0
		for mi in meshes:
			for s in range(mi.mesh.get_surface_count()):
				surfaces += 1
				var mat := mi.mesh.surface_get_material(s)
				assert_true(mat != null, "%s superfície %d ha de tenir material" % [alias, s])
				var mat_name := String(mat.resource_name)
				assert_true(mat_name.begins_with("MAT_"),
					"%s superfície %d: material amb nom MAT_* (trobat '%s')" % [alias, s, mat_name])
				assert_true(HeroMaterialLibrary.get_material(mat_name) != null,
					"%s: material hero '%s' ha d'existir" % [alias, mat_name])
				var arrays := mi.mesh.surface_get_arrays(s)
				var colors = arrays[Mesh.ARRAY_COLOR]
				assert_true(colors != null and (colors as PackedColorArray).size() > 0,
					"%s superfície %d ha de tenir color de vèrtex (desgast/brutícia)" % [alias, s])
		assert_gt(surfaces, 0, "%s ha de tenir superfícies" % alias)
		var box := _aabb(inst)
		assert_gt(box.size.y, 0.02, "%s ha de tenir gruix real" % alias)
		inst.free()


func test_hero_assets_real_world_scale_and_origin() -> void:
	var checks := {
		&"column": {"size": Vector3(2.3, 11.0, 2.3), "tolerance": 0.15, "min_y": 0.0},
		&"monument": {"size": Vector3(8.5, 12.39, 8.5), "tolerance": 0.25, "min_y": 0.0},
		&"table": {"size": Vector3(4.07, 0.90, 3.07), "tolerance": 0.15, "min_y": 0.0},
		&"chair": {"size": Vector3(0.48, 1.03, 0.52), "tolerance": 0.08, "min_y": 0.0},
		&"desk": {"size": Vector3(2.50, 0.85, 1.12), "tolerance": 0.1, "min_y": 0.0},
		&"bed": {"size": Vector3(2.24, 1.58, 2.33), "tolerance": 0.12, "min_y": 0.0},
		&"pantry": {"size": Vector3(2.08, 2.52, 0.56), "tolerance": 0.12, "min_y": 0.0},
		&"wardrobe": {"size": Vector3(1.27, 2.03, 0.77), "tolerance": 0.2, "min_y": 0.0},
		&"streetlamp": {"size": Vector3(0.58, 4.40, 0.58), "tolerance": 0.1, "min_y": 0.0},
	}
	for alias in checks.keys():
		var inst := _load_asset(alias)
		var box := _aabb(inst)
		var spec: Dictionary = checks[alias]
		var expected: Vector3 = spec["size"]
		var tol: float = spec["tolerance"]
		assert_true(absf(box.size.x - expected.x) <= tol, "%s ample X %.2f vs %.2f" % [alias, box.size.x, expected.x])
		assert_true(absf(box.size.y - expected.y) <= tol, "%s alt Y %.2f vs %.2f" % [alias, box.size.y, expected.y])
		assert_true(absf(box.size.z - expected.z) <= tol, "%s fons Z %.2f vs %.2f" % [alias, box.size.z, expected.z])
		assert_true(absf(box.position.y - float(spec["min_y"])) <= 0.03,
			"%s ha de recolzar-se a Y=0 (min_y=%.3f)" % [alias, box.position.y])
		inst.free()
	# L'aranya es penja del sostre: origen dalt i baixada de ~2,7 m.
	var ch := _load_asset(&"chandelier")
	var ch_box := _aabb(ch)
	assert_true(absf(ch_box.end.y) <= 0.05, "L'aranya ha de tenir l'origen a dalt (max_y=%.3f)" % ch_box.end.y)
	assert_true(ch_box.position.y <= -2.5, "L'aranya ha de baixar >= 2,5 m (min_y=%.3f)" % ch_box.position.y)
	ch.free()


func test_hero_material_library_complete() -> void:
	for mat_name in HeroMaterialLibrary.DEFS.keys():
		var m := HeroMaterialLibrary.get_material(mat_name)
		assert_true(m != null, "Material hero '%s' s'ha de crear" % mat_name)
		assert_true(m is ShaderMaterial, "'%s' ha de ser ShaderMaterial PBR" % mat_name)
		var sm := m as ShaderMaterial
		assert_true(sm.shader != null, "'%s' ha de tenir shader" % mat_name)
		assert_true(sm.get_shader_parameter("albedo_tex") != null, "'%s' ha de tenir albedo" % mat_name)
		assert_true(sm.get_shader_parameter("normal_tex") != null, "'%s' ha de tenir normal map" % mat_name)
		assert_true(sm.get_shader_parameter("rough_tex") != null, "'%s' ha de tenir roughness" % mat_name)
	assert_true(GlassMaterial.is_transparent(HeroMaterialLibrary.get_material("MAT_GlassDirty")),
		"El vidre brut ha de ser translúcid")
	for special in ["MAT_GlassFrosted", "MAT_Glow"]:
		var m2 := HeroMaterialLibrary.get_material(special)
		assert_true(m2 != null, "Material especial '%s' s'ha de crear" % special)
		assert_true(m2 is StandardMaterial3D, "'%s' ha de ser StandardMaterial3D" % special)
	var shader_text := FileAccess.get_file_as_string("res://shaders/hero_pbr_body.gdshaderinc")
	assert_contains(shader_text, "edge_strength", "El shader ha de tenir desgast d'arestes")
	assert_contains(shader_text, "grime_amount", "El shader ha de tenir brutícia")
	assert_contains(shader_text, "wear_col = COLOR.rgb", "El shader ha de llegir les màscares de vèrtex")
	assert_contains(shader_text, "texture(normal_tex", "El shader ha de mostrejar el normal map")


func test_exterior_ground_not_coplanar_with_interior_floor() -> void:
	# Regressió: el terra exterior i el sòl de la mansió eren tots dos a Y=0 i
	# feien z-fighting (taques fosques sobre el marbre). El terra ha de quedar
	# per sota i la plaça a la mateixa alçada que el sòl interior.
	var dresser := PropDresser.new()
	dresser._build_exterior_ground()
	var ground_top := -999.0
	var paving_top := -999.0
	for node in dresser.get_children():
		for child in node.get_children():
			if child is MeshInstance3D:
				var mi := child as MeshInstance3D
				if mi.mesh == null:
					continue
				var box := mi.mesh.get_aabb()
				var top := mi.position.y + box.end.y
				if box.size.x > 100.0:
					ground_top = top
				elif box.size.x > 20.0 and box.size.z > 20.0 and box.size.y < 0.2:
					paving_top = top
	dresser.free()
	assert_true(ground_top < -0.03, "El terra exterior ha de quedar per sota de Y=0 (top=%.3f)" % ground_top)
	assert_true(absf(paving_top - 0.0) <= 0.005, "La plaça ha de quedar a Y=0 (top=%.3f)" % paving_top)
	assert_true(ground_top < paving_top - 0.02, "El terra i la plaça no poden ser coplanars")


func _collect_meshes(node: Node, out: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append(node as MeshInstance3D)
	for c in node.get_children():
		_collect_meshes(c, out)
