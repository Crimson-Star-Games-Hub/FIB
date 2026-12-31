@tool
extends McpTestSuite
## Mobles de les cases i equipament de l'hospital (`assets/models/furniture_source/`).

const CASA := "res://assets/models/casa_brutalist/"
const HOSPITAL := "res://assets/models/hospital_brutalist/"
## Peces de paret i de façana que no surten d'aquest generador.
const OTHER_KIT := ["CB_WallPeel", "CB_WallMold", "CB_WallBrickPatch", "CB_WallCrack", "CB_PlasterRubble", "BH_StripWindow"]
## Llums emissives compartides amb els altres kits.
const SHARED_LIGHTS := ["MAT_Glow", "MAT_ColdLight"]
const MAX_TRIS := 15000
const MAX_SURFACES := 17
const HOSPITAL_BUDGET := 260000


func suite_name() -> String:
	return "furniture_models"


func _models(folder: String) -> PackedStringArray:
	var out := PackedStringArray()
	for f in DirAccess.get_files_at(folder):
		if f.ends_with(".glb") and not OTHER_KIT.has(f.get_basename()):
			out.append(folder + f)
	return out


func _check_folder(folder: String) -> int:
	var total := 0
	for path in _models(folder):
		var inst := (load(path) as PackedScene).instantiate() as Node3D
		var tris := 0
		var surfaces := 0
		for mi: MeshInstance3D in inst.find_children("*", "MeshInstance3D", true, false):
			for s in range(mi.mesh.get_surface_count()):
				surfaces += 1
				tris += mi.mesh.surface_get_array_index_len(s) / 3
				var mat_name := String(mi.mesh.surface_get_material(s).resource_name)
				assert_true(FurnitureMaterialLibrary.has_material(mat_name) or SHARED_LIGHTS.has(mat_name), "%s: material fora de la biblioteca (%s)" % [path, mat_name])
				assert_true(HeroMaterialLibrary.get_material(mat_name) != null, "%s: material desconegut %s" % [path, mat_name])
		assert_true(tris > 0 and tris <= MAX_TRIS, "%s té %d triangles" % [path, tris])
		assert_true(surfaces <= MAX_SURFACES, "%s té %d superfícies" % [path, surfaces])
		total += tris
		inst.free()
	return total


func test_every_piece_uses_the_furniture_library_within_budget() -> void:
	assert_eq(_models(CASA).size(), 46, "Han de ser 46 mobles de casa")
	_check_folder(CASA)
	var total := _check_folder(HOSPITAL)
	assert_true(total <= HOSPITAL_BUDGET, "L'equipament de l'hospital té %d triangles" % total)


func test_materials_are_textured_and_not_flat() -> void:
	for key: String in FurnitureMaterialLibrary.ROWS:
		var mat := FurnitureMaterialLibrary.make(FurnitureMaterialLibrary.PREFIX + key)
		assert_true(mat is ShaderMaterial, "%s ha de ser un material PBR" % key)
		if mat is ShaderMaterial:
			assert_true((mat as ShaderMaterial).get_shader_parameter("albedo_tex") != null, "%s sense textura" % key)
	for key: String in FurnitureMaterialLibrary.PAINTED:
		var mat := FurnitureMaterialLibrary.make(FurnitureMaterialLibrary.PREFIX + key) as StandardMaterial3D
		assert_true(mat.albedo_texture != null and mat.normal_texture != null, "%s sense pintura" % key)


func test_pieces_have_no_coplanar_faces() -> void:
	var holder := Node3D.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(holder)
	track(holder)
	for folder in [CASA, HOSPITAL]:
		for path in _models(folder):
			var inst := (load(path) as PackedScene).instantiate() as Node3D
			holder.add_child(inst)
			var hits := ZfightGuard.find_conflicts(inst, {"max_conflicts": 1})
			assert_true(hits.is_empty(), "%s: cares coplanars %s" % [path, str(hits)])
			inst.free()


func test_fixed_hospital_equipment_is_modelled() -> void:
	var text := FileAccess.get_file_as_string("res://scripts/hospital_props.gd")
	for alias in ["nurse_station", "wall_tv", "water_dispenser", "stool", "wall_oxygen", "radiator"]:
		assert_true(MansionAssets.HOSPITAL_MODELS.has(StringName(alias)), "Falta l'àlies %s" % alias)
		assert_contains(text, '_hero("%s"' % alias, "%s ha de venir del kit" % alias)
