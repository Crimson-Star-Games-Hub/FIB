@tool
extends McpTestSuite
## Proves del kit Brutalista/Racionalista de l'Hospital Central i de la
## substitució dels packs PSX/retro i l'Art Deco daurat a `game_world.gd`.

const REQUIRED_ALIASES := [
	&"bed", &"iv", &"cabinet", &"monitor", &"stretcher", &"wheelchair",
	&"med_cart", &"cleaning_cart", &"reception", &"bench", &"office_chair",
	&"file_cabinet", &"op_table", &"surgery_lamp", &"scrub_sink",
	&"inst_cabinet", &"anesthesia", &"shelf", &"crate", &"oxygen",
	&"vending", &"strip_window", &"instrument_trolley", &"defib_cart",
	&"privacy_screen", &"locker", &"drum", &"pallet", &"suction",
	&"gas_panel", &"caution_sign", &"bin",
]

const HOSPITAL_MATERIALS := [
	"MAT_ConcreteRaw", "MAT_ConcreteDark", "MAT_HospitalWhite",
	"MAT_HospitalGreen", "MAT_LaminateTeal", "MAT_EnamelWhite",
	"MAT_Chrome", "MAT_Rust", "MAT_Plywood", "MAT_Mattress",
	"MAT_Curtain", "MAT_Paper", "MAT_Blood", "MAT_ConcreteWet",
	"MAT_ConcreteSpalled", "MAT_ScreenFabric", "MAT_YellowPaint",
	"MAT_StainedSteel",
]
const SPECIAL_MATERIALS := [
	"MAT_GlassWindow", "MAT_ScreenGreen", "MAT_RedLight", "MAT_ColdLight",
]


func suite_name() -> String:
	return "hospital_brutalist"


func _load_hospital(alias: StringName) -> Node3D:
	var path := MansionAssets.hospital_path_for(String(alias))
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


func test_hospital_scene_uses_brutalist_builder_without_packs() -> void:
	var scene_text := FileAccess.get_file_as_string("res://scenes/game.tscn")
	assert_false(scene_text.contains("pack_prop_dresser.gd"),
		"game.tscn no ha de portar PackPropDresser")
	assert_contains(scene_text, "res://scripts/game_world.gd", "game.tscn ha de tenir el món")
	assert_contains(scene_text, "sdfgi_enabled = false", "L'escena ha de desactivar SDFGI")
	assert_eq(PackPropTables.for_zone(&"hospital").size(), 0, "La taula de packs de l'hospital ha d'estar buida")
	var world_text := FileAccess.get_file_as_string("res://scripts/game_world.gd")
	assert_false(world_text.contains("_gold_mat"), "Fora els daurats Art Deco de l'hospital")
	assert_false(world_text.contains("GOLD"), "Fora la constant GOLD de l'hospital")
	assert_false(world_text.contains("assets/Production"), "El món de l'hospital no ha de referenciar assets/Production")
	assert_contains(world_text, "HospitalShellScript", "game_world ha de delegar l'arquitectura a HospitalShell")
	assert_contains(world_text, "HospitalPropsScript", "game_world ha de delegar el mobiliari a HospitalProps")
	var shell_text := FileAccess.get_file_as_string("res://scripts/hospital_shell.gd")
	assert_false(shell_text.contains("make_gold"), "HospitalShell no ha de crear or Art Deco")
	assert_contains(shell_text, "formigó", "L'arquitectura ha de ser de formigó vist")
	var raso_text := FileAccess.get_file_as_string("res://scripts/raso_world.gd")
	assert_contains(raso_text, "HOSPITAL_FACADE.build", "El món ha de delegar la façana a HospitalFacade")
	var facade_text := FileAccess.get_file_as_string("res://scripts/hospital_facade.gd")
	for expected in ["hospital_sign", "hospital_tower", "hospital_porch", "strip_window", "URGENCIAS"]:
		assert_contains(facade_text, expected, "HospitalFacade ha de contenir '%s'" % expected)


func test_all_hospital_assets_exist_with_materials_and_vertex_masks() -> void:
	for alias in REQUIRED_ALIASES:
		assert_true(MansionAssets.HOSPITAL_MODELS.has(alias), "Àlies hospitalari '%s' registrat" % alias)
		var inst := _load_hospital(alias)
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
				assert_true(HeroMaterialLibrary.get_material(mat_name) != null,
					"%s: material hero '%s' inexistent" % [alias, mat_name])
				var arrays := mi.mesh.surface_get_arrays(s)
				var colors = arrays[Mesh.ARRAY_COLOR]
				assert_true(colors != null and (colors as PackedColorArray).size() > 0,
					"%s superfície %d sense color de vèrtex de desgast" % [alias, s])
		assert_gt(surfaces, 0, "%s ha de tenir superfícies" % alias)
		var box := _aabb(inst)
		assert_gt(box.size.y, 0.05, "%s ha de tenir gruix real" % alias)
		inst.free()


func test_hospital_assets_real_world_scale_and_origins() -> void:
	var checks := {
		&"bed": {"size": Vector3(1.54, 1.17, 2.14), "tol": 0.12, "min_y": 0.0},
		&"reception": {"size": Vector3(5.80, 1.66, 1.05), "tol": 0.15, "min_y": 0.0},
		&"bench": {"size": Vector3(2.34, 1.06, 0.59), "tol": 0.12, "min_y": 0.0},
		&"op_table": {"size": Vector3(1.14, 0.93, 2.23), "tol": 0.12, "min_y": 0.0},
		&"scrub_sink": {"size": Vector3(1.82, 1.23, 0.62), "tol": 0.12, "min_y": 0.0},
		&"shelf": {"size": Vector3(2.00, 2.24, 0.54), "tol": 0.12, "min_y": 0.0},
		&"vending": {"size": Vector3(1.00, 2.06, 0.85), "tol": 0.12, "min_y": 0.0},
		&"strip_window": {"size": Vector3(5.90, 2.18, 0.41), "tol": 0.15, "min_y": null},
		&"instrument_trolley": {"size": Vector3(0.81, 1.04, 0.65), "tol": 0.1, "min_y": 0.0},
		&"defib_cart": {"size": Vector3(0.72, 1.21, 0.59), "tol": 0.1, "min_y": 0.0},
		&"privacy_screen": {"size": Vector3(1.81, 1.69, 0.41), "tol": 0.12, "min_y": 0.0},
		&"locker": {"size": Vector3(0.94, 1.92, 0.55), "tol": 0.1, "min_y": 0.0},
		&"drum": {"size": Vector3(0.63, 0.96, 0.63), "tol": 0.1, "min_y": 0.0},
		&"pallet": {"size": Vector3(1.20, 1.19, 1.00), "tol": 0.12, "min_y": 0.0},
		&"suction": {"size": Vector3(0.42, 1.01, 0.44), "tol": 0.1, "min_y": 0.0},
		&"gas_panel": {"size": Vector3(1.54, 0.66, 0.20), "tol": 0.1, "min_y": null},
		&"caution_sign": {"size": Vector3(0.37, 0.63, 0.30), "tol": 0.08, "min_y": 0.0},
		&"bin": {"size": Vector3(0.59, 0.70, 0.59), "tol": 0.08, "min_y": 0.0},
	}
	for alias in checks.keys():
		var inst := _load_hospital(alias)
		var box := _aabb(inst)
		var spec: Dictionary = checks[alias]
		var exp: Vector3 = spec["size"]
		var tol: float = spec["tol"]
		assert_true(absf(box.size.x - exp.x) <= tol, "%s X %.2f vs %.2f" % [alias, box.size.x, exp.x])
		assert_true(absf(box.size.y - exp.y) <= tol, "%s Y %.2f vs %.2f" % [alias, box.size.y, exp.y])
		assert_true(absf(box.size.z - exp.z) <= tol, "%s Z %.2f vs %.2f" % [alias, box.size.z, exp.z])
		if spec["min_y"] != null:
			assert_true(absf(box.position.y - float(spec["min_y"])) <= 0.03,
				"%s ha de reposar a Y=0 (min_y=%.3f)" % [alias, box.position.y])
		inst.free()
	# El focus quirúrgic penja del sostre: origen a dalt i baixa ~3 m.
	var lamp := _load_hospital(&"surgery_lamp")
	var lbox := _aabb(lamp)
	assert_true(absf(lbox.end.y) <= 0.05, "El focus ha de tenir l'origen a dalt (max_y=%.3f)" % lbox.end.y)
	assert_true(lbox.position.y <= -2.7, "El focus ha de baixar >= 2,7 m (min_y=%.3f)" % lbox.position.y)
	lamp.free()


func test_hospital_materials_and_shader_present() -> void:
	for mat_name in HOSPITAL_MATERIALS:
		assert_true(HeroMaterialLibrary.DEFS.has(mat_name), "Falta el material '%s'" % mat_name)
		var m := HeroMaterialLibrary.get_material(mat_name)
		assert_true(m is ShaderMaterial, "'%s' ha de ser ShaderMaterial" % mat_name)
		if m is ShaderMaterial:
			assert_true((m as ShaderMaterial).get_shader_parameter("albedo_tex") != null, "'%s' sense albedo" % mat_name)
	for mat_name in SPECIAL_MATERIALS:
		if mat_name == "MAT_GlassWindow":
			assert_true(HeroMaterialLibrary.get_material(mat_name) is ShaderMaterial, "El vidre ha de ser de GlassMaterial")
			continue
		var m2 := HeroMaterialLibrary.get_material(mat_name)
		assert_true(m2 is StandardMaterial3D, "'%s' ha de ser StandardMaterial3D" % mat_name)
		if m2 is StandardMaterial3D:
			var sm := m2 as StandardMaterial3D
			assert_true(sm.emission_enabled or mat_name == "MAT_GlassWindow", "'%s' ha de tenir emissió o vidre" % mat_name)
	for id in [&"concrete", &"concrete_dark", &"paint_white", &"paint_green", &"plywood", &"rust"]:
		assert_true(PbrMaterialLibrary.has_textures(id), "Falta la textura PBR '%s'" % id)



func test_hospital_second_pass_detail_and_exterior() -> void:
	# Interior: humitats, formigó escrostonat, bassalls i equipament extra
	var shell_text := FileAccess.get_file_as_string("res://scripts/hospital_shell.gd")
	for expected in ["puddle_pool", "wear_patch", "damp_streak", "mold_patch", "blood_pool"]:
		assert_contains(shell_text, expected, "HospitalShell ha de tenir '%s'" % expected)
	var props_text := FileAccess.get_file_as_string("res://scripts/hospital_props.gd")
	for expected in ["instrument_trolley", "defib_cart", "privacy_screen", "locker",
			"drum", "pallet", "suction", "gas_panel", "caution_sign"]:
		assert_contains(props_text, expected, "HospitalProps ha d'usar '%s'" % expected)
	# Exterior: mobles de façana nord/est dins el mòdul HospitalExterior
	assert_true(FileAccess.file_exists("res://scripts/hospital_exterior.gd"),
		"Ha d'existir el mòdul HospitalExterior")
	var ext_text := FileAccess.get_file_as_string("res://scripts/hospital_exterior.gd")
	for expected in ["SERVICIOS GENERALES", "strip_window", "pallet", "drum",
			"dock_x", "Reixa", "h + 0.90"]:
		assert_contains(ext_text, expected, "HospitalExterior ha de contenir '%s'" % expected)
	var raso_text := FileAccess.get_file_as_string("res://scripts/raso_world.gd")
	assert_contains(raso_text, "HOSPITAL_EXTERIOR.build_north_east",
		"El món d'El Raso ha d'invocar el mòdul de façanes nord/est")



func test_hospital_door_frames_no_coplanar_faces() -> void:
	# La llinda dels marcs ha de ser més ampla i baixa que els brancals i anar
	# encaixada dins el mur, sense compartir caps de cares (z-fighting).
	var shell_text := FileAccess.get_file_as_string("res://scripts/hospital_shell.gd")
	for expected in [
		"Vector3(0.54, 0.14, (ge - gs) + 0.08)",
		"Vector3((xe - xs) + 0.08, 0.14, 0.54)",
		"Vector3(3.44, 0.26, 0.30)",
		"Vector3(0.50, h, 0.10)",
	]:
		assert_contains(shell_text, expected, "HospitalShell ha de contenir '%s'" % expected)
	assert_false(shell_text.contains("Vector3(0.50, 0.10, ge - gs)"),
		"La llinda antiga (0.50 x 0.10) coincidia amb el mur i feia z-fighting")
	assert_false(shell_text.contains("Vector3(xe - xs, 0.10, 0.50)"),
		"La llinda antiga z (0.50 x 0.10) coincidia amb el mur")
	var world_text := FileAccess.get_file_as_string("res://scripts/game_world.gd")
	assert_contains(world_text, "door.width = 2.2",
		"La fulla de la porta de sortida ha de cabre entre els brancals (2.2 m)")
	assert_false(world_text.contains("door.width = 2.4"),
		"Una fulla de 2.4 m xocava amb els brancals de la porta de sortida")
	assert_true(FileAccess.file_exists("res://tests/audit_zfight.gd"),
		"Ha d'existir l'auditoria de cares coplanars audit_zfight.gd")


func _collect_meshes(node: Node, out: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append(node as MeshInstance3D)
	for c in node.get_children():
		_collect_meshes(c, out)
