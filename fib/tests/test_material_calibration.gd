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
	for id in [&"marble", &"gold", &"steel"]:
		assert_eq(PbrMaterialLibrary.make(id).roughness, 1.0, "%s no es toca" % id)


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
	var code: String = (load("res://shaders/hero_pbr.gdshader") as Shader).code
	assert_true(code.contains("wear_col = vec3(0.0, 0.25, 0.5)"),
		"Una malla sense COLOR no pot sortir tota desgastada")
	assert_true(code.contains("_tri(albedo_tex"), "El triplanar es salta les projeccions sense pes")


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
