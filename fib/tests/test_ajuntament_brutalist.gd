@tool
extends McpTestSuite
## Proves del kit Brutalista/Racionalista de l'Ajuntament de El Raso i de la
## substitució dels packs PSX/retro i les peces Art Deco per assets de Blender.

const REQUIRED_ALIASES := [
	&"reception", &"registry", &"desk", &"mayor_desk", &"drafting_table",
	&"computer", &"chair", &"mayor_chair", &"plenum_table", &"library_table",
	&"podium", &"bench", &"bookshelf", &"file_cabinet", &"display_case",
	&"notice_board", &"map_board", &"portrait", &"clock", &"flag", &"planter",
	&"sofa", &"coffee_table", &"sideboard", &"safe", &"floor_lamp", &"emblem",
	&"bin", &"rug", &"desk_lamp",
]

const CIVIC_MATERIALS := [
	"MAT_CivicTerrazzo", "MAT_CivicConcreteWarm", "MAT_CivicOchre",
	"MAT_CivicOlive", "MAT_CivicCream", "MAT_CivicWood", "MAT_CivicLeather",
	"MAT_CivicFabric", "MAT_CivicRed", "MAT_CivicYellow", "MAT_CivicLeaf",
]
const SPECIAL_MATERIALS := [
	"MAT_GlassDirty", "MAT_ScreenAmber", "MAT_WarmLight",
]
const ZFIGHT_GUARD := preload("res://scripts/zfight_guard.gd")


func suite_name() -> String:
	return "ajuntament_brutalist"


func _load_asset(alias: StringName) -> Node3D:
	var path := MansionAssets.ajuntament_path_for(String(alias))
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


func test_town_hall_scene_uses_brutalist_builder_without_packs() -> void:
	var scene_text := FileAccess.get_file_as_string("res://scenes/ajuntament.tscn")
	assert_false(scene_text.contains("pack_prop_dresser.gd"),
		"ajuntament.tscn no ha de portar PackPropDresser")
	assert_contains(scene_text, "res://scripts/ajuntament_world.gd", "ajuntament.tscn ha de tenir el món")
	assert_contains(scene_text, "sdfgi_enabled = false", "L'escena ha de desactivar SDFGI")
	assert_eq(PackPropTables.for_zone(&"ajuntament").size(), 0,
		"La taula de packs de l'ajuntament ha d'estar buida")
	var world_text := FileAccess.get_file_as_string("res://scripts/ajuntament_world.gd")
	assert_false(world_text.contains("_gold_mat"), "Fora els daurats Art Deco de l'ajuntament")
	assert_false(world_text.contains("assets/Production"), "El món de l'ajuntament no ha de referenciar assets/Production")
	assert_contains(world_text, "ajuntament_shell.gd", "El món ha de delegar l'arquitectura a AjuntamentShell")
	assert_contains(world_text, "ajuntament_props.gd", "El món ha de delegar el mobiliari a AjuntamentProps")
	assert_contains(world_text, "static_batcher.gd", "El món ha d'usar el fusionador")
	var shell_text := FileAccess.get_file_as_string("res://scripts/ajuntament_shell.gd")
	assert_false(shell_text.contains("make_gold"), "AjuntamentShell no ha de crear or Art Deco")
	assert_contains(shell_text, "formigó", "L'arquitectura ha de ser de formigó vist")
	assert_contains(shell_text, "ATRIUM_X0", "L'atri central ha d'existir")
	var props_text := FileAccess.get_file_as_string("res://scripts/ajuntament_props.gd")
	assert_contains(props_text, "spawn_ajuntament", "El mobiliari ha de venir del kit de Blender")


func test_all_town_hall_assets_exist_with_materials_and_vertex_masks() -> void:
	for alias in REQUIRED_ALIASES:
		assert_true(MansionAssets.AJUNTAMENT_MODELS.has(alias), "Àlies de l'ajuntament '%s' registrat" % alias)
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
				assert_true(HeroMaterialLibrary.get_material(mat_name) != null,
					"%s: material hero '%s' inexistent" % [alias, mat_name])
				var arrays := mi.mesh.surface_get_arrays(s)
				var colors = arrays[Mesh.ARRAY_COLOR]
				assert_true(colors != null and (colors as PackedColorArray).size() > 0,
					"%s superfície %d sense color de vèrtex de desgast" % [alias, s])
		assert_gt(surfaces, 0, "%s ha de tenir superfícies" % alias)
		var box := _aabb(inst)
		assert_gt(box.size.y, 0.012, "%s ha de tenir gruix real" % alias)
		inst.free()


func test_town_hall_assets_real_world_scale_and_origins() -> void:
	var checks := {
		&"reception": {"size": Vector3(3.60, 1.62, 0.90), "tol": 0.12, "min_y": 0.0},
		&"registry": {"size": Vector3(5.20, 1.66, 1.00), "tol": 0.12, "min_y": 0.0},
		&"desk": {"size": Vector3(2.30, 0.81, 1.00), "tol": 0.12, "min_y": 0.0},
		&"mayor_desk": {"size": Vector3(2.80, 0.94, 1.15), "tol": 0.12, "min_y": 0.0},
		&"mayor_chair": {"size": Vector3(0.71, 1.24, 0.69), "tol": 0.12, "min_y": 0.0},
		&"plenum_table": {"size": Vector3(2.88, 1.17, 1.70), "tol": 0.12, "min_y": 0.0},
		&"library_table": {"size": Vector3(2.50, 1.26, 1.40), "tol": 0.12, "min_y": 0.0},
		&"podium": {"size": Vector3(1.15, 1.49, 0.83), "tol": 0.12, "min_y": 0.0},
		&"bench": {"size": Vector3(2.46, 0.90, 0.61), "tol": 0.12, "min_y": 0.0},
		&"bookshelf": {"size": Vector3(2.40, 2.35, 0.45), "tol": 0.12, "min_y": 0.0},
		&"file_cabinet": {"size": Vector3(0.66, 1.41, 0.89), "tol": 0.12, "min_y": 0.0},
		&"display_case": {"size": Vector3(2.24, 1.84, 0.85), "tol": 0.12, "min_y": 0.0},
		&"planter": {"size": Vector3(0.94, 1.66, 0.94), "tol": 0.12, "min_y": 0.0},
		&"sofa": {"size": Vector3(2.32, 0.83, 0.94), "tol": 0.12, "min_y": 0.0},
		&"floor_lamp": {"size": Vector3(0.50, 1.99, 0.50), "tol": 0.12, "min_y": 0.0},
		&"safe": {"size": Vector3(1.20, 1.40, 1.02), "tol": 0.12, "min_y": 0.0},
		&"flag": {"size": Vector3(0.46, 3.14, 0.46), "tol": 0.12, "min_y": 0.0},
		&"rug": {"size": Vector3(8.00, 0.02, 4.20), "tol": 0.06, "min_y": 0.0},
		&"notice_board": {"size": Vector3(2.40, 1.50, 0.10), "tol": 0.08, "min_y": null},
		&"portrait": {"size": Vector3(1.35, 1.80, 0.17), "tol": 0.10, "min_y": null},
		&"clock": {"size": Vector3(0.75, 0.75, 0.12), "tol": 0.08, "min_y": null},
		&"emblem": {"size": Vector3(2.20, 2.20, 0.13), "tol": 0.10, "min_y": null},
	}
	for alias in checks.keys():
		var inst := _load_asset(alias)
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
		else:
			# Peces de paret: origen al pla del darrere (z=0) i centrades en alçada.
			assert_true(absf(box.position.z) <= 0.03,
				"%s ha de tenir el darrere a z=0 (min_z=%.3f)" % [alias, box.position.z])
			assert_true(absf(box.get_center().y) <= 0.06,
				"%s ha d'estar centrat verticalment a la paret (cy=%.3f)" % [alias, box.get_center().y])
		inst.free()


func test_registry_counter_has_no_coplanar_zfighting_faces() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var inst := _load_asset(&"registry")
	tree.root.add_child(inst)
	var conflicts: Array = ZFIGHT_GUARD.find_conflicts(inst, {
		"ignore_same_material": true, "max_conflicts": 10,
	})
	var first := ""
	if not conflicts.is_empty():
		var c: Dictionary = conflicts[0]
		first = "%s a %s (pla %.3f, eix %d)" % [
			str(c["pos"]), str(c["pos"]), float(c["plane"]), int(c["axis"])]
	tree.root.remove_child(inst)
	inst.queue_free()
	assert_eq(conflicts.size(), 0,
		"El taulell de registre no pot tenir cares coplanars entre materials (%d; primer: %s)" % [
			conflicts.size(), first])


func test_town_hall_materials_and_shader_present() -> void:
	for mat_name in CIVIC_MATERIALS:
		assert_true(HeroMaterialLibrary.DEFS.has(mat_name), "Falta el material '%s'" % mat_name)
		var m := HeroMaterialLibrary.get_material(mat_name)
		assert_true(m is ShaderMaterial, "'%s' ha de ser ShaderMaterial" % mat_name)
		if m is ShaderMaterial:
			assert_true((m as ShaderMaterial).get_shader_parameter("albedo_tex") != null, "'%s' sense albedo" % mat_name)
	for mat_name in SPECIAL_MATERIALS:
		if mat_name == "MAT_GlassDirty":
			assert_true(HeroMaterialLibrary.get_material(mat_name) is ShaderMaterial, "El vidre ha de ser de GlassMaterial")
			continue
		var m2 := HeroMaterialLibrary.get_material(mat_name)
		assert_true(m2 is StandardMaterial3D, "'%s' ha de ser StandardMaterial3D" % mat_name)
		if m2 is StandardMaterial3D:
			var sm := m2 as StandardMaterial3D
			assert_true(sm.emission_enabled or mat_name == "MAT_GlassDirty", "'%s' ha de tenir emissió o vidre" % mat_name)
	for id in [&"concrete", &"concrete_dark", &"paint_white", &"paint_green", &"plywood", &"rust"]:
		assert_true(PbrMaterialLibrary.has_textures(id), "Falta la textura PBR '%s'" % id)


func test_gallery_steel_band_skips_ground_floor() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var world := Node3D.new()
	tree.root.add_child(world)
	track(world)
	var shell := AjuntamentShell.new(world, [], [])
	shell.build_wall_details()
	var bands: Array = []
	_collect_gallery_bands(world, bands)
	assert_gt(bands.size(), 0, "Les galeries de les plantes altes han de portar la faixa d'acer")
	var min_y := INF
	for mi in bands:
		min_y = minf(min_y, (mi as Node3D).position.y)
	assert_true(min_y >= AjuntamentShell.FLOOR_H,
		"La faixa d'acer de les galeries no ha de sortir a la planta baixa (y mínima %.2f)" % min_y)


func _collect_gallery_bands(node: Node, out: Array) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh is BoxMesh:
		var size := ((node as MeshInstance3D).mesh as BoxMesh).size
		if absf(size.x - 0.04) < 0.001 and absf(size.y - 0.16) < 0.001 and absf(size.z - 7.8) < 0.001:
			out.append(node)
	for child in node.get_children():
		_collect_gallery_bands(child, out)


func test_flag_cloth_hangs_torn_and_is_ready_for_soft_sway() -> void:
	var inst := _load_asset(&"flag")
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(inst, meshes)
	var cloth_tris := 0
	var red_tris := 0
	var yellow_tris := 0
	var has_colors := false
	var corner_clear := true
	var hole_clear := true
	var lo := Vector3(INF, INF, INF)
	var hi := Vector3(-INF, -INF, -INF)
	var covered_octants := {}
	var min_radius := INF
	var max_radius := 0.0
	# Centres paramètrics del forat i de la cantonada esquinçada del generador
	# (`build_ajuntament_assets.py`, `ah_flag_stand`), en coordenades de Godot.
	const HOLE_CENTER := Vector3(-0.1149, 1.4361, -0.0985)
	const CORNER_TEAR := Vector3(0.1491, 0.5183, 0.0330)
	for mi in meshes:
		for s in range(mi.mesh.get_surface_count()):
			var mat := mi.mesh.surface_get_material(s)
			if mat == null:
				continue
			var mat_name := String(mat.resource_name)
			if mat_name != "MAT_CivicRed" and mat_name != "MAT_CivicYellow":
				continue
			var arrays := mi.mesh.surface_get_arrays(s)
			var cols = arrays[Mesh.ARRAY_COLOR]
			if cols != null and (cols as PackedColorArray).size() > 0:
				has_colors = true
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			var tri_count := idx.size() / 3
			cloth_tris += tri_count
			if mat_name == "MAT_CivicRed":
				red_tris += tri_count
			else:
				yellow_tris += tri_count
			for t in range(tri_count):
				var a := mi.transform * verts[idx[t * 3]]
				var b := mi.transform * verts[idx[t * 3 + 1]]
				var c := mi.transform * verts[idx[t * 3 + 2]]
				lo = lo.min(a).min(b).min(c)
				hi = hi.max(a).max(b).max(c)
				var center := (a + b + c) / 3.0
				var radius := Vector2(center.x, center.z).length()
				min_radius = minf(min_radius, radius)
				max_radius = maxf(max_radius, radius)
				var octant := posmod(int(floor((atan2(center.z, center.x) + PI) / (TAU / 8.0))), 8)
				covered_octants[octant] = true
				if center.distance_to(CORNER_TEAR) < 0.025:
					corner_clear = false
				if center.distance_to(HOLE_CENTER) < 0.040:
					hole_clear = false
	assert_true(has_colors, "La tela ha de conservar les màscares de vèrtex")
	assert_true(red_tris > 100 and yellow_tris > 100, "La bandera ha de tenir les tres franges (roig i groc)")
	assert_true(cloth_tris > 500, "La tela ha d'estar subdividida per al moviment suau (té %d tris)" % cloth_tris)
	assert_true(cloth_tris < 6000, "La bandera no ha de disparar el pressupost de triangles")
	assert_true(corner_clear, "La cantonada inferior del vol ha d'estar esquinçada")
	assert_true(hole_clear, "La bandera ha de tenir un forat esquinçat a la tela")
	# El drap ha de caure cap al terra mig envoltat al pal, no pas onejar de costat.
	var cloth_w := hi.x - lo.x
	var cloth_d := hi.z - lo.z
	var cloth_h := hi.y - lo.y
	assert_true(cloth_w < 0.40 and cloth_d < 0.40,
		"La tela ha d'anar enrotllada arran del pal, no estirada de costat (%.2f × %.2f m)" % [cloth_w, cloth_d])
	assert_true(cloth_h > 2.40, "La tela ha de penjar fins a prop del terra (%.2f m d'alt)" % cloth_h)
	assert_true(hi.y > 2.80, "La tela s'ha de subjectar a la part alta del pal (%.2f m)" % hi.y)
	assert_true(lo.y < 0.55, "La tela ha d'arribar caiguda fins a gairebé la base (%.2f m)" % lo.y)
	assert_true(min_radius > 0.032,
		"La tela no pot travessar el pal (radi mínim %.3f m)" % min_radius)
	assert_true(max_radius < 0.23,
		"La tela no ha de sobrepassar la base del banderí (radi màxim %.3f m)" % max_radius)
	assert_eq(covered_octants.size(), 8,
		"La tela ha de donar la volta al pal (mig envoltant el màstil)")
	inst.free()


func test_interior_flags_wave_only_cloth_and_keep_pole_rigid() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var world := Node3D.new()
	tree.root.add_child(world)
	track(world)
	var shell := AjuntamentShell.new(world, [], [])
	var props := AjuntamentProps.new(world, shell)
	var flag := props._flag(Vector3.ZERO, 0.0)
	assert_true(flag != null, "AjuntamentProps ha de poder crear un banderí animat")
	if flag == null:
		return
	assert_true(flag.get_script() != null, "El banderí ha de dur el script d'oneig")
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(flag, meshes)
	var waving := 0
	for mi in meshes:
		for s in range(mi.mesh.get_surface_count()):
			var mat := mi.get_surface_override_material(s)
			if mat == null:
				mat = mi.mesh.surface_get_material(s)
			if not (mat is ShaderMaterial):
				continue
			var sm := mat as ShaderMaterial
			var mat_name := String(sm.resource_name)
			if mat_name == "MAT_CivicRed" or mat_name == "MAT_CivicYellow":
				assert_eq(int(sm.get_shader_parameter("sway_mode")), 5,
					"La tela del banderí ha de fer el moviment suau de tela quieta (mode 5)")
				var strength := float(sm.get_shader_parameter("sway_strength"))
				assert_true(strength > 0.005 and strength < 0.08,
					"El moviment de la tela caiguda ha de ser lleuger (%.3f)" % strength)
				assert_true(float(sm.get_shader_parameter("sway_speed")) > 0.1
					and float(sm.get_shader_parameter("sway_speed")) < 1.5,
					"El moviment de la tela caiguda ha de ser lent")
				assert_true(absf(float(sm.get_shader_parameter("sway_length")) - 2.58) < 0.01,
					"L'ancoratge del drap ha de coincidir amb la caiguda de la tela interior")
				assert_true(absf(float(sm.get_shader_parameter("sway_anchor_y")) - 2.92) < 0.02,
					"El drap s'ha d'ancorar a la part superior del pal")
				waving += 1
			else:
				var raw_mode = sm.get_shader_parameter("sway_mode")
				assert_true(raw_mode == null or int(raw_mode) != 5,
					"El pal i la base del banderí no poden moure's (material %s)" % mat_name)
	assert_eq(waving, 2, "Les dues cares de la tela del banderí han de tenir moviment suau")


func _collect_flag_nodes(node: Node, out: Array) -> void:
	if node.has_meta(&"fib_wall_extinguisher"):
		out.append(node)
	for c in node.get_children():
		_collect_flag_nodes(c, out)


func test_wall_extinguishers_are_on_accessible_walls() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var world := Node3D.new()
	tree.root.add_child(world)
	track(world)
	var shell := AjuntamentShell.new(world, [], [])
	shell.build_wall_details()
	var extinguishers: Array = []
	_collect_flag_nodes(world, extinguishers)
	assert_eq(extinguishers.size(), 3, "L'Ajuntament ha de tenir tres extintors de paret")
	var upper_accessible := 0
	for raw in extinguishers:
		var node := raw as Node3D
		var center: Vector3 = node.global_transform * Vector3(0.0, 0.0, 0.2)
		var floor_index := roundi(center.y / AjuntamentShell.FLOOR_H)
		if floor_index >= 1:
			var in_void := center.x > AjuntamentShell.ATRIUM_X0 - 0.15 \
				and center.x < AjuntamentShell.ATRIUM_X1 + 0.15 \
				and center.z > AjuntamentShell.ATRIUM_Z0 - 0.15 \
				and center.z < AjuntamentShell.ATRIUM_Z1 + 0.15
			assert_false(in_void,
				"L'extintor de la planta %d no pot penjar sobre el buit de l'atri (%s)" % [floor_index, str(center)])
			if not in_void:
				upper_accessible += 1
	assert_true(upper_accessible >= 1,
		"Hi ha d'haver almenys un extintor accessible a les plantes altes")


func test_door_frames_do_not_zfight_with_walls_or_wainscot() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var world := Node3D.new()
	tree.root.add_child(world)
	track(world)
	var shell := AjuntamentShell.new(world, [], [])
	var gaps := [Vector2(-1.5, 1.5)]
	var root_x := Node3D.new()
	world.add_child(root_x)
	shell.wall_along_x(AjuntamentShell.ATRIUM_Z0, -4.0, 4.0, gaps, 0.0,
		AjuntamentShell.WALL_H, AjuntamentShell.WALL_T, AjuntamentShell.DOOR_H,
		shell._concrete_light_mat, root_x)
	shell.wainscot_x(AjuntamentShell.ATRIUM_Z0, -4.0, 4.0, gaps, 0.0, root_x)
	shell.formwork_x(AjuntamentShell.ATRIUM_Z0, -4.0, 4.0, gaps, 0.0, root_x)
	shell._door_frame_x(AjuntamentShell.ATRIUM_Z0, -1.5, 1.5, 0.0, root_x)
	var conflicts_x := _frame_conflicts(ZfightGuard.find_conflicts(root_x, {"max_conflicts": 1000}))
	assert_eq(conflicts_x.size(), 0,
		"El marc de porta X no ha de trepitjar el mur ni el sòcol")
	var root_z := Node3D.new()
	world.add_child(root_z)
	var gaps_z := [Vector2(-1.5, 1.5)]
	shell.wall_along_z(AjuntamentShell.ATRIUM_X1, -4.0, 4.0, gaps_z, 0.0,
		AjuntamentShell.WALL_H, AjuntamentShell.WALL_T, AjuntamentShell.DOOR_H,
		shell._concrete_light_mat, root_z)
	shell.wainscot_z(AjuntamentShell.ATRIUM_X1, -4.0, 4.0, gaps_z, 0.0, root_z)
	shell.formwork_z(AjuntamentShell.ATRIUM_X1, -4.0, 4.0, gaps_z, 0.0, root_z)
	shell._door_frame_z(AjuntamentShell.ATRIUM_X1, -1.5, 1.5, 0.0, root_z)
	var conflicts_z := _frame_conflicts(ZfightGuard.find_conflicts(root_z, {"max_conflicts": 1000}))
	assert_eq(conflicts_z.size(), 0,
		"El marc de porta Z no ha de trepitjar el mur ni el sòcol")


func _frame_conflicts(conflicts: Array) -> Array:
	var out: Array = []
	for raw in conflicts:
		var c: Dictionary = raw as Dictionary
		if String(c.get("a", "")).contains("MarcPorta") or String(c.get("b", "")).contains("MarcPorta"):
			out.append(c)
	return out


func test_town_hall_build_sources_exist() -> void:
	assert_true(FileAccess.file_exists("res://assets/models/ajuntament_brutalist_source/build_ajuntament_assets.py"),
		"Ha d'existir l'script de Blender dels assets de l'ajuntament")
	assert_true(FileAccess.file_exists("res://assets/models/ajuntament_brutalist_source/ajuntament_brutalist_source.blend"),
		"Ha d'existir el .blend font dels assets de l'ajuntament")
	var build_text := FileAccess.get_file_as_string("res://assets/models/ajuntament_brutalist_source/build_ajuntament_assets.py")
	assert_contains(build_text, "def build_and_save", "L'script ha de poder reconstruir i desar tots els GLB")
	assert_eq(MansionAssets.AJUNTAMENT_MODELS.size(), REQUIRED_ALIASES.size(),
		"Tots els àlies han d'estar registrats a AJUNTAMENT_MODELS")


func test_town_hall_rugs_rest_above_floor_tiles_without_zfight() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	assert_true(AjuntamentShell.FLOOR_TILE_TOP >= 0.024 - 0.0001,
		"La cara superior de les rajoles ha de ser d'almenys 0,024 m")
	assert_true(AjuntamentProps.RUG_FLOOR_CLEARANCE >= 0.002,
		"La catifa ha de quedar com a mínim 2 mm per sobre de les rajoles")
	var world := Node3D.new()
	tree.root.add_child(world)
	track(world)
	var shell := AjuntamentShell.new(world, [], [])
	var props := AjuntamentProps.new(world, shell)
	shell.build_tiles()
	shell.build_upper_slabs()
	# Les rajoles de terratzo han d'arribar exactament a y + FLOOR_TILE_TOP a cada planta
	# (les que falten no tapen la catifa perquè són més baixes).
	var tile_tops := {}
	_collect_tile_tops(world, tile_tops)
	for f in range(AjuntamentShell.FLOORS):
		var floor_y := float(f) * AjuntamentShell.FLOOR_H
		var expected := floor_y + AjuntamentShell.FLOOR_TILE_TOP
		assert_true(tile_tops.has(f), "Falten rajoles de terratzo a la planta %d" % f)
		if tile_tops.has(f):
			assert_true(absf(float(tile_tops[f]) - expected) < 0.001,
				"La cara superior de les rajoles de la planta %d ha de ser %.3f (%.3f)"
					% [f, expected, float(tile_tops[f])])
	# Les catifes col·locades per `AjuntamentProps` (totes les plantes) han de quedar
	# per sobre de la cara superior de les rajoles amb el marge visible.
	var props_text := FileAccess.get_file_as_string("res://scripts/ajuntament_props.gd")
	var expected_rugs := [
		[Vector3(0.0, 0.0, 6.4), 8.0, 4.2],
		[Vector3(0.0, 0.0, 1.3), 4.4, 4.0],
		[Vector3(0.0, AjuntamentShell.FLOOR_H, -6.3), 6.0, 3.4],
		[Vector3(0.0, AjuntamentShell.FLOOR_H * 2.0, -6.4), 6.0, 3.0],
		[Vector3(2.0, AjuntamentShell.FLOOR_H * 3.0, -6.5), 8.0, 4.2],
	]
	for spec in expected_rugs:
		var pos: Vector3 = spec[0]
		var w := float(spec[1])
		var d := float(spec[2])
		assert_contains(props_text, "_rug(Vector3(%.1f, y, %.1f), %.1f, %.1f)" % [pos.x, pos.z, w, d],
			"Les posicions de les catifes de l'Ajuntament no han de canviar")
		var before := world.get_child_count()
		props._rug(pos, w, d)
		assert_eq(world.get_child_count(), before + 1, "La catifa s'ha de col·locar a la planta")
		var rug := world.get_child(world.get_child_count() - 1) as Node3D
		assert_true(rug != null, "Falta la catifa col·locada")
		var box := _aabb(rug)
		var tile_top := pos.y + AjuntamentShell.FLOOR_TILE_TOP
		var min_expected := tile_top + AjuntamentProps.RUG_FLOOR_CLEARANCE
		assert_true(box.position.y >= min_expected - 0.0005,
			"La base de la catifa (%.4f) ha de superar la cara de les rajoles %.4f amb marge (esperat >= %.4f)"
				% [box.position.y, tile_top, min_expected])
		assert_true(box.position.y - tile_top >= 0.002,
			"La catifa ha de quedar clarament per sobre de les rajoles (%.4f m de marge)"
				% (box.position.y - tile_top))
		assert_true(absf(box.size.x - w) < 0.08 and absf(box.size.z - d) < 0.08,
			"La catifa ha de conservar les mides %.1f x %.1f (%.2f x %.2f)" % [w, d, box.size.x, box.size.z])
		# El despatx de l'Alcalde (planta tercera) cobreix l'Alcalde a (2.0, 11.4, -8.35).
		if pos.y > AjuntamentShell.FLOOR_H * 2.5:
			var alcalde := Vector3(2.0, AjuntamentShell.FLOOR_H * 3.0, -8.35)
			assert_true(box.position.x <= alcalde.x and box.end.x >= alcalde.x
					and box.position.z <= alcalde.z and box.end.z >= alcalde.z,
				"La catifa del despatx ha de cobrir la posició de l'Alcalde")
	# Cap cara coplanar entre una catifa i les rajoles (comprovació de z-fighting).
	var patch := Node3D.new()
	patch.name = "ProvaCatifaRajoles"
	world.add_child(patch)
	shell.tile_rect(-4.0, 8.0, -9.0, -4.0, 0.0, 11, patch)
	props._rug(Vector3(2.0, 0.0, -6.5), 8.0, 4.2)
	var prueba_rug := world.get_child(world.get_child_count() - 1) as Node3D
	world.remove_child(prueba_rug)
	patch.add_child(prueba_rug)
	var rug_vs_tiles := 0
	for raw in ZfightGuard.find_conflicts(patch, {"max_conflicts": 2000}):
		var c: Dictionary = raw as Dictionary
		var a := String(c.get("a", ""))
		var b := String(c.get("b", ""))
		if a.contains("AH_Rug") != b.contains("AH_Rug"):
			rug_vs_tiles += 1
	assert_eq(rug_vs_tiles, 0, "La catifa no pot tenir cares coplanars amb les rajoles de terratzo")


func _collect_tile_tops(node: Node, out: Dictionary) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh is BoxMesh:
			var size := (mi.mesh as BoxMesh).size
			if absf(size.y - AjuntamentShell.FLOOR_TILE_TOP) < 0.002 and size.x > 1.5 and size.z > 1.5:
				var top := mi.global_transform.origin.y + size.y * 0.5
				var f := roundi((top - AjuntamentShell.FLOOR_TILE_TOP) / AjuntamentShell.FLOOR_H)
				out[f] = maxf(float(out.get(f, -INF)), top)
	for c in node.get_children():
		_collect_tile_tops(c, out)


func _collect_meshes(node: Node, out: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append(node as MeshInstance3D)
	for c in node.get_children():
		_collect_meshes(c, out)
