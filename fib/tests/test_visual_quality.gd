@tool
extends McpTestSuite
## Proves de la capa visual de la fase 0: geometria amb bisell, columnes
## estriades, materials PBR reals i configuració de l'entorn del vestíbul.

func suite_name() -> String:
	return "visual"


func test_pbr_library_loads_real_textures() -> void:
	assert_gt(PbrMaterialLibrary.ids().size(), 4, "La biblioteca PBR ha de tenir diversos materials")
	for id in PbrMaterialLibrary.ids():
		assert_true(PbrMaterialLibrary.has_textures(id), "Falten textures PBR per a '%s'" % id)
		var mat := PbrMaterialLibrary.make(id)
		assert_true(mat != null, "El material '%s' s'ha de crear" % id)
		assert_true(mat.albedo_texture != null, "'%s' ha de tenir albedo" % id)
		assert_true(mat.normal_enabled, "'%s' ha de tenir normal map" % id)
		assert_true(mat.normal_texture != null, "'%s' ha de tenir la textura normal" % id)
		assert_true(mat.roughness_texture != null, "'%s' ha de tenir roughness" % id)


func test_beveled_box_has_chamfer_geometry() -> void:
	var mesh := MeshFactory.beveled_box(Vector3(1.0, 1.0, 1.0), 0.03)
	assert_true(mesh != null, "La caixa bisellada s'ha de generar")
	var arrays := mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var tangents: PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT]
	assert_gt(verts.size(), 24, "Una caixa amb bisell no pot tenir només els 24 vèrtexs d'una caixa plana")
	assert_eq(normals.size(), verts.size(), "Cada vèrtex ha de tenir normal")
	assert_eq(tangents.size(), verts.size() * 4, "Cada vèrtex ha de tenir tangent per als normal maps")
	var aabb := mesh.get_aabb()
	assert_true(aabb.size.is_equal_approx(Vector3(1.0, 1.0, 1.0)), "El bisell no ha de canviar la mida exterior")
	# Les normals han de ser unitàries.
	for n in normals:
		assert_true(absf(n.length() - 1.0) < 0.01, "Normal no unitària: %s" % n)


func test_fluted_column_has_real_flutes() -> void:
	var mesh := MeshFactory.fluted_cylinder(0.5, 4.0, 18, 0.02, 96)
	assert_true(mesh != null, "La columna estriada s'ha de generar")
	var arrays := mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	assert_gt(verts.size(), 500, "La columna ha de tenir prou segments per a les estries")
	var aabb := mesh.get_aabb()
	assert_true(aabb.size.y >= 3.99, "L'alçada de la columna ha de ser correcta")
	assert_true(aabb.size.x <= 1.01, "Les estries no han de superar el radi previst")


func test_bevel_never_collapses_thin_pieces() -> void:
	var mesh := MeshFactory.beveled_box(Vector3(2.0, 0.04, 0.15), 0.05)
	assert_true(mesh != null, "Una peça prima no ha de fallar")
	var aabb := mesh.get_aabb()
	assert_true(aabb.size.y <= 0.041, "El bisell no ha de fer créixer una peça prima")


func test_main_scene_uses_new_visual_pipeline() -> void:
	var scene_text := FileAccess.get_file_as_string("res://scenes/main.tscn")
	assert_contains(scene_text, "ssr_enabled = true", "El vestíbul ha d'activar SSR")
	assert_contains(scene_text, "tonemap_exposure = 1.28", "L'exposició de la fase 0 ha d'estar aplicada")
	assert_contains(scene_text, "volumetric_fog_density = 0.010", "La boira volumètrica ha d'estar ajustada")
	assert_contains(scene_text, "sdfgi_enabled = false", "El vestíbul no ha de pagar SDFGI amb aquesta il·luminació directa")
	var builder := FileAccess.get_file_as_string("res://scripts/art_deco_builder.gd")
	assert_contains(builder, "PbrMaterialLibraryScript", "El builder ha d'usar la biblioteca PBR")
	assert_contains(builder, "MeshFactoryScript", "El builder ha d'usar les malles amb bisell")
	assert_false(builder.contains("CSGBox3D"), "El vestíbul no ha de dependre de CSG per a les caixes")
	assert_contains(builder, "MansionShell.new().build(self)", "La closca i els acabats han de viure al seu mòdul")


func test_texture_import_flags_are_correct_for_normal_maps() -> void:
	var imp := FileAccess.get_file_as_string(
		"res://assets/materials/ambientcg/marble012/marble012_normal.jpg.import"
	)
	assert_contains(imp, "compress/normal_map=1", "El normal map ha d'importar-se com a normal map")
	assert_contains(imp, "mipmaps/generate=true", "El normal map ha de generar mipmaps")
	assert_contains(imp, "detect_3d/compress_to=0", "No volem reimportació automàtica en 3D")
	assert_contains(imp, "compress/mode=2", "El normal map ha d'anar comprimit a VRAM (RGTC)")
	var colour := FileAccess.get_file_as_string(
		"res://assets/materials/ambientcg/marble012/marble012_color.jpg.import"
	)
	assert_contains(colour, "compress/mode=2", "L'albedo ha d'anar comprimit a VRAM")
	assert_contains(colour, "compress/high_quality=true", "L'albedo ha de fer servir BPTC d'alta qualitat")
	assert_contains(colour, "detect_3d/compress_to=0", "L'albedo no s'ha de reimportar sol en 3D")
	var rock_normal := FileAccess.get_file_as_string(
		"res://assets/polyhaven/boulder_01/textures/boulder_01_nor_gl_2k.jpg.import"
	)
	assert_contains(rock_normal, "compress/mode=2", "Els normals dels rocs han d'anar comprimits a VRAM")
	assert_contains(rock_normal, "compress/normal_map=1", "Els normals dels rocs han de ser normal maps")
	assert_contains(rock_normal, "mipmaps/generate=true", "Els rocs han de generar mipmaps")
