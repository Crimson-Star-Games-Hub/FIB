@tool
extends McpTestSuite
## Proves del kit de l'Església de El Raso (assets fets a Blender, materials
## PBR i arquitectura interior de naus, arcs i encavallades de fusta).

const REQUIRED_ALIASES := [
	&"pew", &"confessional", &"altar", &"tabernacle", &"crucifix",
	&"candelabra", &"altar_candlestick", &"votive_rack", &"baptismal_font",
	&"holy_water_stoup", &"ambo", &"celebrant_chair", &"madonna",
	&"christ_statue", &"station_plaque", &"wall_sconce", &"nave_pendant",
	&"sanctuary_lamp", &"debris_pile", &"slit_window", &"sacristy_cabinet",
	&"credence_table", &"sacristy_table", &"side_altar", &"tabernacle_plinth", &"retable",
]

const CHURCH_MATERIALS := [
	"MAT_ChurchConcrete", "MAT_ChurchConcreteDark", "MAT_ChurchOak",
	"MAT_ChurchOakWorn", "MAT_ChurchBronze", "MAT_ChurchStone",
	"MAT_ChurchTerrazzo", "MAT_ChurchPlaster", "MAT_ChurchFabricRed",
	"MAT_ChurchFabricPurple", "MAT_ChurchLinen", "MAT_ChurchWax",
]
const SPECIAL_MATERIALS := [
	"MAT_ChurchFlame", "MAT_ChurchLampWarm", "MAT_ChurchGlassBlue",
	"MAT_ChurchGlassAmber", "MAT_ChurchGlassRed", "MAT_ChurchWater",
]
const CHURCH_PBR := [
	&"church_terrazzo", &"church_terrazzo_dark", &"church_runner",
	&"church_oak", &"church_bronze",
]


func suite_name() -> String:
	return "esglesia_brutalist"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _load_church(alias: StringName) -> Node3D:
	var path := MansionAssets.church_path_for(String(alias))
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


func test_church_scene_uses_brutalist_shell_and_props() -> void:
	var scene_text := _read_text("res://scenes/esglesia.tscn")
	assert_contains(scene_text, "res://scripts/esglesia_world.gd", "esglesia.tscn ha de tenir el món")
	assert_contains(scene_text, "res://scenes/post_process.tscn", "Ha de mantenir el post-processat")
	assert_true(not scene_text.contains("pack_prop_dresser.gd"), "L'església no ha de fer servir packs")
	var world_text := _read_text("res://scripts/esglesia_world.gd")
	assert_contains(world_text, "ChurchShellScript", "El món ha de delegar l'arquitectura a ChurchShell")
	assert_contains(world_text, "ChurchPropsScript", "El món ha de delegar el mobiliari a ChurchProps")
	assert_false(world_text.contains("assets/Production"), "El món no ha de referenciar assets/Production")
	assert_contains(world_text, "PortaSortidaElRaso", "Ha de mantenir la porta a El Raso")
	assert_contains(world_text, "PortaCatacumbes", "Ha de mantenir la porta de les catacumbes")
	var shell_text := _read_text("res://scripts/church_shell.gd")
	assert_contains(shell_text, "church_interior", "Les naus han de sortir del model de Blender")
	assert_contains(shell_text, "ChurchFinishes", "L'arquitectura ha d'usar els acabats PBR de l'església")
	assert_true(RasoAssets.MODELS.has(&"church_interior"), "Falta registrar l'interior de l'església")
	assert_false(shell_text.contains("make_gold"), "Fora l'or Art Deco de l'església")
	var props_text := _read_text("res://scripts/church_props.gd")
	assert_contains(props_text, "spawn_church", "El mobiliari ha de sortir del kit de Blender")
	assert_contains(props_text, "Capella", "Falta la capella del Santíssim")
	assert_contains(props_text, "Sagristia", "Falta la sagristia")


func test_all_church_assets_exist_with_materials_and_vertex_masks() -> void:
	for alias in REQUIRED_ALIASES:
		assert_true(MansionAssets.CHURCH_MODELS.has(alias), "Àlies d'església '%s' registrat" % alias)
		var inst := _load_church(alias)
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


func test_church_assets_real_world_scale_and_origins() -> void:
	var checks := {
		&"pew": {"size": Vector3(3.08, 1.09, 0.96), "tol": 0.12, "min_y": 0.0},
		&"confessional": {"size": Vector3(1.91, 3.06, 1.10), "tol": 0.15, "min_y": 0.0},
		&"altar": {"size": Vector3(3.39, 1.17, 1.18), "tol": 0.12, "min_y": 0.0},
		&"tabernacle": {"size": Vector3(0.70, 1.05, 0.57), "tol": 0.10, "min_y": 0.0},
		&"crucifix": {"size": Vector3(2.42, 4.47, 0.59), "tol": 0.15, "min_y": null},
		&"baptismal_font": {"size": Vector3(1.12, 1.03, 1.12), "tol": 0.12, "min_y": 0.0},
		&"ambo": {"size": Vector3(0.98, 1.56, 0.74), "tol": 0.12, "min_y": 0.0},
		&"madonna": {"size": Vector3(0.70, 2.27, 0.67), "tol": 0.12, "min_y": 0.0},
		&"christ_statue": {"size": Vector3(1.48, 2.39, 0.74), "tol": 0.15, "min_y": 0.0},
		&"votive_rack": {"size": Vector3(1.14, 1.15, 0.55), "tol": 0.12, "min_y": 0.0},
		&"station_plaque": {"size": Vector3(0.60, 0.84, 0.22), "tol": 0.08, "min_y": null},
		&"wall_sconce": {"size": Vector3(0.14, 0.28, 0.23), "tol": 0.08, "min_y": null},
		&"slit_window": {"size": Vector3(1.31, 5.40, 0.51), "tol": 0.15, "min_y": null},
	}
	for alias in checks.keys():
		var inst := _load_church(alias)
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
	# El llum penjat i la llàntia del Santíssim pengen del sostre (origen a dalt).
	var pendant := _load_church(&"nave_pendant")
	var pbox := _aabb(pendant)
	assert_true(absf(pbox.end.y) <= 0.06, "El penjant ha de tenir l'origen a dalt (max_y=%.3f)" % pbox.end.y)
	assert_true(pbox.position.y <= -3.1, "El penjant ha de baixar >= 3,1 m (min_y=%.3f)" % pbox.position.y)
	pendant.free()
	var lamp := _load_church(&"sanctuary_lamp")
	var lbox := _aabb(lamp)
	assert_true(absf(lbox.end.y) <= 0.06, "La llàntia ha de tenir l'origen a dalt (max_y=%.3f)" % lbox.end.y)
	assert_true(lbox.position.y <= -6.6, "La llàntia ha de baixar >= 6,6 m (min_y=%.3f)" % lbox.position.y)
	lamp.free()


## Les imatges i el retaule tenen prou detall i cap cara coplanar.
func test_church_interior_and_altarpieces_have_no_coplanar_faces() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var world := Node3D.new()
	tree.root.add_child(world)
	track(world)
	assert_true(RasoAssets.spawn(world, &"church_interior", Vector3.ZERO) != null, "Falta l'interior")
	for alias: StringName in [&"retable", &"altar", &"confessional"]:
		var inst := _load_church(alias)
		world.add_child(inst)
		inst.position = Vector3(60.0, 0.0, 20.0 * world.get_child_count())
	var conflicts := ZfightGuard.find_conflicts(world, {"ignore_same_material": true, "max_conflicts": 10})
	assert_eq(conflicts.size(), 0, "Cares coplanars a l'església (%s)" % str(conflicts.slice(0, 1)))


func test_church_materials_and_pbr_present() -> void:
	for mat_name in CHURCH_MATERIALS:
		assert_true(HeroMaterialLibrary.DEFS.has(mat_name), "Falta el material '%s'" % mat_name)
		var m := HeroMaterialLibrary.get_material(mat_name)
		assert_true(m is ShaderMaterial, "'%s' ha de ser ShaderMaterial" % mat_name)
		if m is ShaderMaterial:
			assert_true((m as ShaderMaterial).get_shader_parameter("albedo_tex") != null, "'%s' sense albedo" % mat_name)
	for mat_name in SPECIAL_MATERIALS:
		var m2 := HeroMaterialLibrary.get_material(mat_name)
		assert_true(m2 != null, "Falta el material especial '%s'" % mat_name)
		assert_true(m2 is StandardMaterial3D, "'%s' ha de ser StandardMaterial3D" % mat_name)
		if m2 is StandardMaterial3D:
			var sm := m2 as StandardMaterial3D
			assert_true(sm.emission_enabled or mat_name == "MAT_ChurchWater",
				"'%s' ha de tenir emissió o reflex" % mat_name)
	for id in CHURCH_PBR:
		assert_true(PbrMaterialLibrary.has_textures(id), "Falta la textura PBR '%s'" % id)
		assert_true(PbrMaterialLibrary.make(id) != null, "No es pot crear el material PBR '%s'" % id)


func _collect_meshes(node: Node, out: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append(node as MeshInstance3D)
	for c in node.get_children():
		_collect_meshes(c, out)
