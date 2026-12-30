@tool
extends McpTestSuite
## Proves del calibratge de materials (fase 2 del pla gràfic): rugositat i
## relleu reals, asfalt propi i `hero_pbr` amb menys lectures de textura.

const CALIBRATION := preload("res://scripts/texture_calibration.gd")


func suite_name() -> String:
	return "material_calibration"


func test_matte_materials_reach_declared_roughness() -> void:
	for id in [&"concrete", &"stone", &"paint_white", &"concrete_dark"]:
		var spec: Dictionary = PbrMaterialLibrary.MATERIALS[id]
		var mean: float = CALIBRATION.MEAN_ROUGHNESS[spec["folder"]]
		var got := PbrMaterialLibrary.make(id).roughness * mean
		assert_true(absf(got - float(spec["roughness"])) < 0.03,
			"%s ha de tenir la rugositat declarada (%.2f)" % [id, got])


func test_polished_materials_keep_texture_roughness() -> void:
	assert_eq(PbrMaterialLibrary.make(&"marble").roughness, 1.0, "El marbre no es toca")
	# El llautó de la textura és un mirall (0,09): es puja fins a l'or declarat.
	var gold := PbrMaterialLibrary.make(&"gold").roughness * float(TextureCalibration.MEAN_ROUGHNESS["brass048a"])
	assert_true(gold > 0.2 and gold < 0.35, "L'or ha de ser polit però no un mirall (%.2f)" % gold)


func test_crumpled_concrete_relief_is_reduced() -> void:
	assert_true(PbrMaterialLibrary.make(&"concrete").normal_scale < 0.8,
		"El formigó no ha de semblar paper d'alumini")
	var hero := HeroMaterialLibrary.get_material(&"MAT_ConcreteRaw") as ShaderMaterial
	assert_true(float(hero.get_shader_parameter("normal_strength")) < 0.8,
		"El calibratge també val per a `hero_pbr`")


func test_green_paint_is_not_peeling_brick() -> void:
	assert_eq(PbrMaterialLibrary.MATERIALS[&"paint_green"]["folder"], "paintedplaster017")


func test_road_uses_world_asphalt_and_gets_wet() -> void:
	var road := RasoRoadBuilder.asphalt_material() as ShaderMaterial
	assert_true(road != null, "La calçada fa servir el seu shader")
	for slot in ["albedo_tex", "normal_tex", "orm_tex"]:
		assert_true(road.get_shader_parameter(slot) is Texture2D, "Falta %s" % slot)
	var weather = load("res://scripts/sky_weather.gd")
	assert_true(weather.WET_SHADERS.has(road.shader.resource_path), "La pluja ha de mullar l'asfalt")


func test_hero_shader_handles_missing_wear_mask() -> void:
	var code := FileAccess.get_file_as_string("res://shaders/hero_pbr_body.gdshaderinc")
	assert_true(code.contains("wear_col = vec3(0.0, 0.25, 0.5)"),
		"Una malla sense COLOR no pot sortir tota desgastada")
	assert_true(code.contains("_tri(albedo_tex"), "El triplanar es salta les projeccions sense pes")


func test_plaster_and_brick_share_one_wall() -> void:
	var brick := RasoMaterialLibrary.get_material("MAT_BrickRaw") as ShaderMaterial
	assert_true(brick.get_shader_parameter("layer_albedo") is Texture2D, "El maó porta restes de guix")
	assert_true(float(brick.get_shader_parameter("layer_amount")) > 0.0)
	assert_eq(brick.get_shader_parameter("layer_raise"), 1.0, "El guix queda per sobre del maó")
	var plaster := HeroMaterialLibrary.get_material("MAT_ChurchPlaster") as ShaderMaterial
	assert_true(plaster.get_shader_parameter("layer_albedo") is Texture2D, "El guix deixa veure el maó")
	assert_eq(plaster.get_shader_parameter("layer_raise"), -1.0, "El maó queda enfonsat sota el guix")


func test_low_quality_swaps_to_simple_shader_and_back() -> void:
	var was: bool = PbrShaderMaterial._simple
	PbrShaderMaterial.set_simple(false)
	var mat := RasoMaterialLibrary.get_material("MAT_BrickRaw") as ShaderMaterial
	var amount: float = mat.get_shader_parameter("layer_amount")
	PbrShaderMaterial.set_simple(true)
	assert_eq(mat.shader.resource_path, PbrShaderMaterial.SIMPLE_SHADER_PATH,
		"A Baix els materials ja creats passen a la variant lleugera")
	assert_eq(mat.get_shader_parameter("layer_amount"), amount, "El canvi conserva els paràmetres")
	PbrShaderMaterial.set_simple(false)
	assert_eq(mat.shader.resource_path, PbrShaderMaterial.SHADER_PATH, "I tornen a la completa")
	PbrShaderMaterial.set_simple(was)
	var weather = load("res://scripts/sky_weather.gd")
	assert_true(weather.WET_SHADERS.has(PbrShaderMaterial.SIMPLE_SHADER_PATH),
		"La pluja també mulla la variant lleugera")
	assert_true(GameSettings.QUALITY_PRESETS[0].get("simple_materials", false), "Només Baix és lleuger")
	assert_false(GameSettings.QUALITY_PRESETS[1].get("simple_materials", false))


func test_district_ground_blends_two_layers_by_vertex_colour() -> void:
	var parent := Node3D.new()
	track(parent)
	load("res://scripts/caos_district_terrain.gd").build(parent, {
		"half_x": 8.0, "z0": -8.0, "z1": 8.0, "grid_step": 2.0,
		"rects": [[-4.0, -4.0, 4.0, 4.0]],
		"layer_a": {"folder": "concrete036"}, "layer_b": {"folder": "ground080"},
		"options": {"joint_size": 4.0},
	})
	var mesh := (parent.get_node("Terreny") as MeshInstance3D).mesh
	assert_eq(mesh.get_surface_count(), 1, "Una sola superfície per a les dues capes")
	var mat := mesh.surface_get_material(0) as ShaderMaterial
	assert_eq(mat.get_shader_parameter("joint_size"), 4.0)
	for slot in ["albedo_a", "normal_a", "orm_a", "albedo_b", "normal_b", "orm_b"]:
		assert_true(mat.get_shader_parameter(slot) is Texture2D, "Falta %s" % slot)
	var arrays := mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	for i in points.size():
		var inside := absf(points[i].x) <= 4.0 and absf(points[i].z) <= 4.0
		assert_eq(colors[i].r > 0.5, inside, "La màscara ha de seguir els rectangles")


func test_rain_wets_the_ground() -> void:
	assert_true(load("res://scripts/sky_weather.gd").WET_SHADERS.has(
		GroundMaterial.SHADER.resource_path))


func test_wood_and_metal_tints_are_the_visible_colour() -> void:
	for folder in TextureCalibration.MEAN_COLOR:
		assert_true(TextureCalibration.MEAN_ROUGHNESS.has(folder), "Falta la rugositat de %s" % folder)
		var tint := Color(0.4, 0.3, 0.2)
		var seen := TextureCalibration.tint_for(folder, tint).srgb_to_linear()
		var mean: Vector3 = TextureCalibration.MEAN_COLOR[folder]
		var level := TextureCalibration.WOOD_LEVEL if String(folder).begins_with("wood") else 1.0
		assert_true(absf(seen.r * mean.x - tint.srgb_to_linear().r * level) < 0.002,
			"%s: textura per tint ha de donar el tint" % folder)
	assert_eq(TextureCalibration.tint_for("concrete034", Color.RED), Color.RED)


func test_painted_metal_is_not_half_metal() -> void:
	assert_eq(HeroMaterialLibrary.get_material("MAT_ContainerBlue").get_shader_parameter("painted"), true)
	assert_eq(HeroMaterialLibrary.get_material("MAT_Steel").get_shader_parameter("painted"), false)
	assert_eq(HeroMaterialLibrary.get_material("MAT_CampIron").get_shader_parameter("painted"), false)


func test_wood_grain_follows_the_longest_side() -> void:
	for size in [Vector3(0.1, 2.0, 0.1), Vector3(2.0, 0.1, 0.4), Vector3(0.1, 0.4, 2.0)]:
		var axis: int = (size as Vector3).max_axis_index()
		var arrays := WoodGrain.oriented(MeshFactory.beveled_box(size), 0).surface_get_arrays(0)
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var tangents: PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT]
		var checked := 0
		for i in normals.size():
			if absf(normals[i][axis]) > 0.1:
				continue
			assert_gt(absf(tangents[i * 4 + axis]), 0.95, "La veta ha d'anar al llarg de %s" % size)
			checked += 1
		assert_gt(checked, 0, "S'han de comprovar les cares llargues")


func test_wood_grain_treats_loose_planks_separately() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.append_from(MeshFactory.box(Vector3(0.1, 2.0, 0.1)), 0, Transform3D())
	st.append_from(MeshFactory.box(Vector3(2.0, 0.1, 0.1)), 0, Transform3D(Basis(), Vector3(0, 3, 0)))
	var arrays := WoodGrain.oriented(st.commit(), 0).surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var tangents: PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT]
	for i in points.size():
		if absf(normals[i].z) < 0.9:
			continue
		var axis := 1 if points[i].y < 2.0 else 0
		assert_gt(absf(tangents[i * 4 + axis]), 0.95, "Cada tauló té la seva veta")


func test_batcher_orients_wood_and_keeps_glass_apart() -> void:
	var root := Node3D.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(root)
	track(root)
	var wood := PbrMaterialLibrary.make(&"wood")
	for spec in [["Fusta", wood], ["Vidre", GlassMaterial.make(Color(0.2, 0.3, 0.3, 0.4))]]:
		var mi := MeshInstance3D.new()
		mi.name = spec[0]
		mi.mesh = MeshFactory.box(Vector3(0.2, 2.0, 0.2))
		mi.material_override = spec[1]
		root.add_child(mi)
	StaticBatcher.bake(root)
	var glass := root.get_node_or_null("Vidre") as MeshInstance3D
	assert_true(glass != null and not glass.is_queued_for_deletion(), "El vidre no s'ha de fusionar")
	assert_eq(glass.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	var batch := root.get_node_or_null("StaticBatch0") as MeshInstance3D
	assert_true(batch != null, "La fusta s'ha de fusionar")
	if batch != null:
		assert_false((batch.material_override as StandardMaterial3D).uv1_triplanar,
			"El lot ha de llegir les UV de la veta")
	assert_true(wood.uv1_triplanar, "El material original no ha de canviar")
