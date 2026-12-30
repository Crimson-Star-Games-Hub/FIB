@tool
extends McpTestSuite
## Proves del bosc perimetral realista d'El Raso i de la carretera que el
## travessa (`scripts/raso_forest.gd`, `assets/models/raso_forest/`).

const MODELS := ["RF_Pine", "RF_Oak", "RF_Cypress", "RF_Bush"]
const TEXTURES := [
	"RF_PineNeedles_Albedo.png", "RF_PineNeedles_Normal.jpg",
	"RF_OakLeaves_Albedo.png", "RF_OakLeaves_Normal.jpg",
	"RF_CypressTwigs_Albedo.png", "RF_CypressTwigs_Normal.jpg",
	"RF_PineBark_Albedo.jpg", "RF_PineBark_Normal.jpg", "RF_PineBark_ORM.jpg",
	"RF_OakBark_Albedo.jpg", "RF_OakBark_Normal.jpg", "RF_OakBark_ORM.jpg",
	"RF_CypressBark_Albedo.jpg", "RF_CypressBark_Normal.jpg", "RF_CypressBark_ORM.jpg",
]
const MODEL_HEIGHTS := {
	"RF_Pine": Vector2(7.5, 10.5),
	"RF_Oak": Vector2(6.0, 8.5),
	"RF_Cypress": Vector2(9.0, 11.5),
	"RF_Bush": Vector2(1.0, 2.2),
}
const MAX_MODEL_TRIS := 2500
const LOD_CHAINS := {
	"RF_Pine": ["RF_Pine_LOD1", "RF_Pine_LOD2"],
	"RF_Oak": ["RF_Oak_LOD1", "RF_Oak_LOD2"],
	"RF_Cypress": ["RF_Cypress_LOD1", "RF_Cypress_LOD2"],
	"RF_Bush": ["RF_Bush_LOD1"],
}


func suite_name() -> String:
	return "raso_forest"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _collect_meshes(node: Node, out: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append(node as MeshInstance3D)
	for c in node.get_children():
		_collect_meshes(c, out)


func _tree_tris(mesh: Mesh) -> int:
	var tris := 0
	for s in range(mesh.get_surface_count()):
		var arrays := mesh.surface_get_arrays(s)
		var idx = arrays[Mesh.ARRAY_INDEX]
		if idx != null and (idx as PackedInt32Array).size() > 0:
			tris += int((idx as PackedInt32Array).size() / 3)
		else:
			tris += int((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3)
	return tris


func test_forest_assets_exist_and_are_game_ready() -> void:
	for name in MODELS:
		var path := "res://assets/models/raso_forest/%s.glb" % name
		assert_true(ResourceLoader.exists(path), "Falta el model d'arbre %s" % name)
		var ps := load(path) as PackedScene
		assert_true(ps != null, "No es pot carregar %s" % path)
		if ps == null:
			continue
		var inst := ps.instantiate() as Node3D
		var meshes: Array[MeshInstance3D] = []
		_collect_meshes(inst, meshes)
		assert_eq(meshes.size(), 1, "%s ha de ser una sola malla amb escorça i fullatge" % name)
		if meshes.is_empty():
			inst.free()
			continue
		var mesh := meshes[0].mesh
		assert_eq(mesh.get_surface_count(), 2, "%s ha de tenir dues superfícies (escorça + fullatge)" % name)
		var tris := _tree_tris(mesh)
		assert_true(tris <= MAX_MODEL_TRIS,
			"%s ha de ser lleuger per instanciar en massa (%d tris)" % [name, tris])
		var box := mesh.get_aabb()
		assert_true(absf(box.position.y) <= 0.06,
			"%s ha de tenir la base a Y=0 (min_y=%.3f)" % [name, box.position.y])
		var hrange: Vector2 = MODEL_HEIGHTS[name]
		assert_true(box.size.y >= hrange.x and box.size.y <= hrange.y,
			"%s: alçada %.2f fora de %.1f..%.1f" % [name, box.size.y, hrange.x, hrange.y])
		assert_true(box.size.x >= 2.0 and box.size.z >= 2.0,
			"%s ha de tenir una copa d'amplada realista" % name)
		inst.free()
	for tex in TEXTURES:
		var tpath := "res://assets/models/raso_forest/textures/%s" % tex
		assert_true(ResourceLoader.exists(tpath), "Falta la textura %s" % tex)
		var tex_res := load(tpath) as Texture2D
		assert_true(tex_res != null, "No es pot carregar la textura %s" % tpath)
	for leaf in ["RF_PineNeedles_Albedo.png", "RF_OakLeaves_Albedo.png", "RF_CypressTwigs_Albedo.png"]:
		var img := (load("res://assets/models/raso_forest/textures/" + leaf) as Texture2D).get_image()
		# `detect_alpha()` no entén el format BPTC: cal descomprimir abans.
		if img != null and img.is_compressed():
			img.decompress()
		assert_true(img != null and img.detect_alpha() != Image.ALPHA_NONE,
			"%s ha de portar canal alfa per retallar les fulles" % leaf)


func test_forest_ground_and_road_materials_are_pbr() -> void:
	for id in [&"forest_floor", &"forest_asphalt", &"forest_gravel"]:
		assert_true(PbrMaterialLibrary.MATERIALS.has(id),
			"Falta el material PBR '%s' a PbrMaterialLibrary" % id)
		assert_true(PbrMaterialLibrary.has_textures(id),
			"Falten textures PBR per a '%s'" % id)
		var mat := PbrMaterialLibrary.make(id)
		assert_true(mat != null and mat.albedo_texture != null,
			"'%s' ha de tenir textura PBR" % id)


func _load_model_mesh(model_name: String) -> ArrayMesh:
	var path := "res://assets/models/raso_forest/%s.glb" % model_name
	if not ResourceLoader.exists(path):
		return null
	var ps := load(path) as PackedScene
	if ps == null:
		return null
	var inst := ps.instantiate() as Node3D
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(inst, meshes)
	var out: ArrayMesh = null
	if meshes.size() == 1:
		out = meshes[0].mesh as ArrayMesh
	inst.free()
	return out


func test_forest_lod_assets_reduce_triangles() -> void:
	for base in LOD_CHAINS.keys():
		var full := _load_model_mesh(String(base))
		assert_true(full != null, "Falta el model complet %s" % base)
		if full == null:
			continue
		var base_tris := _tree_tris(full)
		var previous := base_tris
		var step := 0
		for lod_name in LOD_CHAINS[base]:
			step += 1
			var mesh := _load_model_mesh(String(lod_name))
			assert_true(mesh != null, "Falta el model LOD %s" % lod_name)
			if mesh == null:
				continue
			assert_eq(mesh.get_surface_count(), 2,
				"%s ha de mantenir escorça i fullatge" % lod_name)
			var tris := _tree_tris(mesh)
			if step == 1:
				assert_true(tris <= int(float(base_tris) * 0.55),
					"%s ha de reduir els triangles almenys un 45%% (%d -> %d)" % [
						lod_name, base_tris, tris])
			else:
				assert_true(tris < previous,
					"%s ha de tenir menys triangles que el nivell anterior (%d vs %d)" % [
						lod_name, tris, previous])
				assert_true(tris <= int(float(base_tris) * 0.45),
					"%s ha de quedar-se per sota del 45%% del model complet (%d de %d)" % [
						lod_name, tris, base_tris])
			previous = tris
			var box := mesh.get_aabb()
			assert_true(absf(box.position.y) <= 0.06,
				"%s ha de tenir la base a Y=0" % lod_name)
			var hrange: Vector2 = MODEL_HEIGHTS[base]
			assert_true(box.size.y >= hrange.x and box.size.y <= hrange.y,
				"%s: alçada %.2f fora de %.1f..%.1f" % [
					lod_name, box.size.y, hrange.x, hrange.y])
			assert_true(box.size.x >= 2.0 and box.size.z >= 2.0,
				"%s ha de conservar la cobertura de la copa" % lod_name)


func test_forest_dense_realistic_instancing_and_materials() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var ps := load("res://scenes/raso.tscn") as PackedScene
	assert_true(ps != null, "No es pot carregar raso.tscn")
	if ps == null:
		return
	var inst := ps.instantiate()
	tree.root.add_child(inst)
	track(inst)
	var forest := inst.get_node_or_null("World/Perimetre/BoscPerimetral") as Node3D
	assert_true(forest != null, "El bosc perimetral ha d'existir sota el perímetre")
	if forest == null:
		return
	var forest_script = load("res://scripts/raso_forest.gd")
	var consts: Dictionary = forest_script.get_script_constant_map()
	var lod0_end := float(consts.get("TREE_LOD0_END", 0.0))
	var lod1_begin := float(consts.get("TREE_LOD1_BEGIN", 0.0))
	var lod1_end := float(consts.get("TREE_LOD1_END", 0.0))
	var lod2_begin := float(consts.get("TREE_LOD2_BEGIN", 0.0))
	assert_true(lod0_end > 20.0 and lod1_end > lod0_end
		and lod2_begin > lod1_begin and lod2_begin < lod1_end,
		"Els rangs de LOD han d'estar ordenats i en metres")
	var total_trees := 0
	var lod_tris := {"Proper": 0, "Mig": 0, "Llunya": 0, "Ombra": 0}
	var node_counts := {"Proper": 0, "Mig": 0, "Llunya": 0, "Ombra": 0}
	var species_seen := {}
	var checked_materials := {}
	var bush_total := 0
	var bush_tris := {"Proper": 0, "Llunya": 0}
	var bush_nodes := {"Proper": 0, "Llunya": 0}
	var tri_cache := {}
	for child in forest.get_children():
		if not (child is MultiMeshInstance3D):
			continue
		var mmi := child as MultiMeshInstance3D
		var mm := mmi.multimesh
		assert_true(mm != null and mm.mesh != null, "%s ha de tenir malla" % mmi.name)
		if mm == null or mm.mesh == null:
			continue
		var nm := String(mmi.name)
		var positions: PackedVector3Array = mmi.get_meta("instance_positions", PackedVector3Array())
		assert_eq(positions.size(), mm.instance_count,
			"%s ha de conservar les posicions de les instàncies" % nm)
		var mid := mm.mesh.get_instance_id()
		if not tri_cache.has(mid):
			tri_cache[mid] = _tree_tris(mm.mesh)
		var mesh_tris: int = int(tri_cache[mid])
		if nm.begins_with("Arbres_"):
			var parts := nm.split("_")
			assert_eq(parts.size(), 5,
				"%s ha de seguir Arbres_<espècie>_<cx>_<cz>_<nivell>" % nm)
			if parts.size() != 5:
				continue
			var species := parts[1]
			var suffix := parts[4]
			assert_true(lod_tris.has(suffix), "%s: nivell de LOD desconegut" % nm)
			if not lod_tris.has(suffix):
				continue
			species_seen[species] = true
			node_counts[suffix] = int(node_counts[suffix]) + 1
			lod_tris[suffix] = int(lod_tris[suffix]) + mesh_tris * mm.instance_count
			var checked_key := "%s_%s" % [species, suffix]
			if not checked_materials.has(checked_key):
				checked_materials[checked_key] = true
				var bark := mm.mesh.surface_get_material(0) as StandardMaterial3D
				var leaves := mm.mesh.surface_get_material(1) as ShaderMaterial
				assert_true(bark != null and bark.albedo_texture != null and bark.normal_enabled,
					"%s: l'escorça ha de ser PBR amb textura i normal" % nm)
				assert_true(bark != null and bark.roughness_texture != null and bark.ao_enabled,
					"%s: l'escorça ha de tenir ORM (rugositat i AO)" % nm)
				assert_true(leaves != null and leaves.shader == RasoForest.LEAF_SHADER,
					"%s: el fullatge ha de fer servir foliage.gdshader" % nm)
				if leaves != null:
					assert_true(leaves.get_shader_parameter("albedo_tex") is Texture2D,
						"%s: el fullatge ha de tenir textura alfa" % nm)
					var code := leaves.shader.code
					assert_contains(code, "cull_disabled", "Les targetes han de ser de doble cara")
					assert_contains(code, "discard", "El fullatge s'ha de retallar")
					assert_contains(code, "FRONT_FACING", "Les normals no s'han de girar al darrere")
					assert_false(code.contains("hint_normal"),
						"%s: el fullatge no ha de pagar normal map (rendiment del bosc)" % nm)
			match suffix:
				"Proper":
					total_trees += mm.instance_count
					assert_true(mmi.visibility_range_begin == 0.0
						and absf(mmi.visibility_range_end - lod0_end) < 0.01,
						"%s ha de ser visible de 0 a %.0f m" % [nm, lod0_end])
					assert_eq(mmi.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
						"%s delega l'ombra al lot Ombra (no ha de projectar ombra)" % nm)
				"Mig":
					assert_true(absf(mmi.visibility_range_begin - lod1_begin) < 0.01
						and absf(mmi.visibility_range_end - lod1_end) < 0.01,
						"%s ha de cobrir el tram mitjà" % nm)
					assert_eq(mmi.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
						"%s: el LOD1 no ha de projectar ombra" % nm)
				"Llunya":
					assert_true(absf(mmi.visibility_range_begin - lod2_begin) < 0.01
						and mmi.visibility_range_end == 0.0,
						"%s ha de començar a %.0f m i no tenir límit final" % [nm, lod2_begin])
					assert_eq(mmi.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
						"%s: el LOD2 no ha de projectar ombra" % nm)
				"Ombra":
					assert_true(mmi.visibility_range_begin == 0.0
						and absf(mmi.visibility_range_end - lod0_end) < 0.01,
						"%s ha de cobrir la mateixa distància que el LOD0" % nm)
					assert_eq(mmi.cast_shadow,
						GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY,
						"%s només ha de dibuixar-se a la passada d'ombres" % nm)
		elif nm.begins_with("Matolls_"):
			var parts := nm.split("_")
			var suffix := parts[parts.size() - 1]
			assert_true(bush_tris.has(suffix), "%s: nivell de matoll desconegut" % nm)
			if not bush_tris.has(suffix):
				continue
			bush_nodes[suffix] = int(bush_nodes[suffix]) + 1
			bush_tris[suffix] = int(bush_tris[suffix]) + mesh_tris * mm.instance_count
			if suffix == "Proper":
				bush_total += mm.instance_count
			assert_true(mm.mesh.surface_get_material(1) is ShaderMaterial,
				"Els matolls han de portar material de fullatge")
			assert_eq(mmi.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
				"Els matolls no han de projectar ombra")
	assert_true(total_trees >= 1200, "El bosc ha de tenir molts més arbres (n'hi ha %d)" % total_trees)
	assert_true(species_seen.size() >= 3, "Hi ha d'haver les tres espècies d'arbres")
	for suffix in ["Proper", "Mig", "Llunya", "Ombra"]:
		assert_gt(int(node_counts[suffix]), 3,
			"Els lots %s s'han de repartir en diverses cel·les espacials" % suffix)
	assert_eq(node_counts["Ombra"], node_counts["Proper"],
		"Cada cel·la d'arbres ha de tenir el seu lot d'ombra")
	assert_eq(node_counts["Llunya"], node_counts["Mig"],
		"Els dos nivells llunyans s'han de crear per a les mateixes cel·les")
	assert_true(int(lod_tris["Proper"]) <= 4300000,
		"El bosc ha de cabre en un pressupost raonable de triangles (%d)" % lod_tris["Proper"])
	assert_true(int(lod_tris["Mig"]) < int(lod_tris["Proper"]) * 0.5,
		"El LOD1 ha de reduir a la meitat els triangles del bosc (%d vs %d)" % [
			lod_tris["Mig"], lod_tris["Proper"]])
	assert_true(int(lod_tris["Llunya"]) < int(lod_tris["Proper"]) * 0.25,
		"El LOD2 ha de reduir a un quart els triangles del bosc (%d vs %d)" % [
			lod_tris["Llunya"], lod_tris["Proper"]])
	assert_eq(lod_tris["Ombra"], lod_tris["Llunya"],
		"El lot d'ombres ha de fer servir la malla LOD2 reduïda")
	assert_true(bush_total >= 1200, "El sotabosc ha de tenir molts matolls (n'hi ha %d)" % bush_total)
	assert_eq(bush_nodes["Proper"], bush_nodes["Llunya"],
		"Els matolls han de tenir lot espacial proper i llunyà")
	assert_true(int(bush_tris["Llunya"]) < int(bush_tris["Proper"]) * 0.5,
		"Els matolls llunyans han de reduir els triangles")
	# Comprovació d'alçades: cap arbre flotant ni enterrat (una vegada per arbre).
	var terrain = load("res://scripts/raso_terrain.gd")
	var checked := 0
	for child in forest.get_children():
		if not (child is MultiMeshInstance3D):
			continue
		var mmi := child as MultiMeshInstance3D
		if not String(mmi.name).begins_with("Arbres_") or not String(mmi.name).ends_with("_Proper"):
			continue
		var positions: PackedVector3Array = mmi.get_meta("instance_positions", PackedVector3Array())
		var step := maxi(1, positions.size() / 12)
		for i in range(0, positions.size(), step):
			var p := positions[i]
			var expect_y: float = terrain.ground_y(p.x, p.z)
			assert_true(absf(p.y - expect_y) < 0.04,
				"%s: arbre flotant o enterrat a (%.1f, %.1f): y=%.2f vs %.2f" % [
					mmi.name, p.x, p.z, p.y, expect_y])
			checked += 1
	assert_true(checked > 20, "S'han de comprovar prou arbres")


func _north_route_for_test(consts: Dictionary) -> Array[Vector2]:
	var pts: Array[Vector2] = []
	var line_x := float(consts.get("ROAD_LINE_X", 0.0))
	var start_z := float(consts.get("ROAD_START_Z", 0.0))
	var join_z := float(consts.get("ROAD_JOIN_Z", 0.0))
	var z := start_z
	while z < join_z - 0.001:
		pts.append(Vector2(line_x, z))
		z += 2.5
	pts.append(Vector2(line_x, join_z))
	return pts


func _south_x_for_test(z: float, curve_start: float, amp: float, freq: float) -> float:
	var south_x := 24.0
	if z <= curve_start:
		return south_x
	return south_x + amp * 0.5 * (1.0 - cos((z - curve_start) * freq))


func _south_route_for_test(consts: Dictionary) -> Array[Vector2]:
	var pts: Array[Vector2] = []
	var start_z := float(consts.get("SOUTH_ROAD_START_Z", 0.0))
	var end_z := float(consts.get("SOUTH_ROAD_END_Z", 0.0))
	var curve_start := float(consts.get("SOUTH_ROAD_CURVE_START_Z", 0.0))
	var amp := float(consts.get("SOUTH_ROAD_CURVE_AMP", 0.0))
	var freq := float(consts.get("SOUTH_ROAD_CURVE_FREQ", 0.0))
	var z := start_z
	while z < end_z - 0.001:
		pts.append(Vector2(_south_x_for_test(z, curve_start, amp, freq), z))
		z += 2.5
	pts.append(Vector2(_south_x_for_test(end_z, curve_start, amp, freq), end_z))
	return pts


func _min_dist_to_route(p: Vector2, route: Array[Vector2]) -> float:
	var best := INF
	for i in range(route.size() - 1):
		var a := route[i]
		var b := route[i + 1]
		var ab := b - a
		var len_sq := ab.length_squared()
		var t := 0.0 if len_sq < 0.000001 else clampf((p - a).dot(ab) / len_sq, 0.0, 1.0)
		best = minf(best, p.distance_to(a + ab * t))
	return best


func test_forest_surrounds_town_and_road_splits_it() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var ps := load("res://scenes/raso.tscn") as PackedScene
	if ps == null:
		assert_true(false, "No es pot carregar raso.tscn")
		return
	var world_script = load("res://scripts/raso_forest.gd")
	var consts: Dictionary = world_script.get_script_constant_map()
	var road_line_x := float(consts.get("ROAD_LINE_X", 0.0))
	var road_w := float(consts.get("ROAD_WIDTH", 0.0))
	var shoulder := float(consts.get("SHOULDER_WIDTH", 0.0))
	var road_start := float(consts.get("ROAD_START_Z", 0.0))
	var road_join := float(consts.get("ROAD_JOIN_Z", 0.0))
	var south_x := float(consts.get("SOUTH_ROAD_X", 0.0))
	var south_start := float(consts.get("SOUTH_ROAD_START_Z", 0.0))
	var south_end := float(consts.get("SOUTH_ROAD_END_Z", 0.0))
	var south_curve_start := float(consts.get("SOUTH_ROAD_CURVE_START_Z", 0.0))
	var south_amp := float(consts.get("SOUTH_ROAD_CURVE_AMP", 0.0))
	var south_freq := float(consts.get("SOUTH_ROAD_CURVE_FREQ", 0.0))
	assert_true(road_start <= -190.0,
		"La carretera del nord ha de venir de dins la boira (inici Z %.1f)" % road_start)
	assert_true(absf(road_line_x - (-70.0)) < 0.01,
		"La carretera del nord ha de baixar recta per ponent (X %.1f)" % road_line_x)
	assert_true(absf(road_join - (-62.5)) < 0.01,
		"La carretera del nord ha de connectar amb l'enllaç oest a Z -62,5 (Z %.1f)" % road_join)
	assert_true(road_w >= 7.0 and shoulder >= 1.0, "La carretera ha de tenir amplada i vorals")
	assert_true(south_start >= 103.9 and south_end >= 200.0,
		"La carretera del sud ha de sortir de l'esplanada de les fàbriques i arribar a la boira")
	assert_true(south_x > 15.0 and south_x < 29.0,
		"La carretera del sud ha de passar pel buit entre les fàbriques central i est")
	var north_route := _north_route_for_test(consts)
	var south_route := _south_route_for_test(consts)
	var inst := ps.instantiate()
	tree.root.add_child(inst)
	track(inst)
	var forest := inst.get_node_or_null("World/Perimetre/BoscPerimetral") as Node3D
	assert_true(forest != null, "Falta el bosc perimetral")
	if forest == null:
		return
	var road := inst.get_node_or_null("World/Perimetre/CarreteraDelBosc") as Node3D
	assert_true(road != null, "Falta la carretera del bosc")
	if road != null:
		assert_gt(road.get_child_count(), 30, "La carretera ha de tenir trams, vorals i marques")
	var north := 0
	var south := 0
	var west := 0
	var east := 0
	var south_of_town := 0
	var road_left := 0
	var road_right := 0
	var south_left := 0
	var south_right := 0
	var min_road_clear := INF
	for child in forest.get_children():
		if not (child is MultiMeshInstance3D):
			continue
		var mmi := child as MultiMeshInstance3D
		if not String(mmi.name).begins_with("Arbres_"):
			continue
		var positions: PackedVector3Array = mmi.get_meta("instance_positions", PackedVector3Array())
		for p in positions:
			if p.z < -112.0:
				north += 1
			if p.z > 115.0:
				south += 1
			if p.x < -90.0:
				west += 1
			if p.x > 90.0:
				east += 1
			var inside_town := absf(p.x) < 83.0 and p.z > -103.0 and p.z < 105.0
			var accent_gate := p.z > -43.0 and p.z < -19.0 and p.x > 47.0 and p.x < 80.0
			assert_false(inside_town and not accent_gate,
				"Hi ha un arbre del bosc dins la zona transitable a (%.1f, %.1f)" % [p.x, p.z])
			var dist := minf(_min_dist_to_route(Vector2(p.x, p.z), north_route),
				_min_dist_to_route(Vector2(p.x, p.z), south_route))
			min_road_clear = minf(min_road_clear, dist)
			if p.z < -108.0:
				if p.x < road_line_x:
					road_left += 1
				else:
					road_right += 1
			var sx := _south_x_for_test(p.z, south_curve_start, south_amp, south_freq)
			if p.z > south_start + 6.0 and p.z < south_end - 4.0:
				if p.x < sx:
					south_left += 1
				else:
					south_right += 1
			if p.z > 110.0 and p.z < 200.0:
				south_of_town += 1
	assert_gt(north, 40, "El bosc ha d'envoltar el nord")
	assert_gt(south, 40, "El bosc ha d'envoltar el sud")
	assert_gt(west, 40, "El bosc ha d'envoltar l'oest")
	assert_gt(east, 40, "El bosc ha d'envoltar l'est")
	assert_gt(road_left, 30, "Hi ha d'haver bosc a l'oest de la carretera del nord")
	assert_gt(road_right, 60, "Hi ha d'haver bosc a l'est de la carretera del nord")
	assert_gt(south_left, 30, "Hi ha d'haver bosc a l'oest de la carretera del sud")
	assert_gt(south_right, 30, "Hi ha d'haver bosc a l'est de la carretera del sud")
	assert_gt(south_of_town, 200, "El bosc del sud ha de ser abundant")
	assert_true(min_road_clear >= road_w * 0.5 + shoulder + 1.0,
		"Cap arbre no pot envair cap de les dues carreteres (distància mínima %.2f)" % min_road_clear)
	# La calçada del nord ha d'arribar fins a la vora del pàrquing i la del sud
	# ha de recórrer el bosc del sud fins a la boira.
	var asphalt := inst.get_node_or_null("World/Perimetre/AsfaltDelBosc") as MeshInstance3D
	var south_asphalt := inst.get_node_or_null("World/Perimetre/AsfaltDelSud") as MeshInstance3D
	assert_true(asphalt != null, "Falta la calçada del nord")
	assert_true(south_asphalt != null, "Falta la calçada del sud")
	if asphalt != null:
		var verts: PackedVector3Array = asphalt.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var has_far_north := false
		var has_west_run := false
		var has_town_join := false
		for v in verts:
			if v.z <= road_start + 5.0 and absf(v.x - road_line_x) <= road_w:
				has_far_north = true
			if v.z < road_join + 2.0 and v.z > road_join - 35.0 and absf(v.x - road_line_x) <= road_w:
				has_west_run = true
			if absf(v.z - road_join) <= 0.3 and absf(v.x - road_line_x) <= road_w * 0.5 + 0.3:
				has_town_join = true
		assert_true(has_far_north, "La carretera del nord ha de començar més enllà del bosc")
		assert_true(has_west_run, "La carretera del nord ha de baixar recta per ponent fins al poble")
		assert_true(has_town_join,
			"La carretera del nord ha d'enllaçar amb l'enllaç oest a Z -62,5")
	if south_asphalt != null:
		var sabox := south_asphalt.mesh.get_aabb()
		assert_true(sabox.position.z <= south_start + 0.5 and sabox.end.z >= south_end - 1.0,
			"La calçada del sud ha d'arribar fins a la boira (Z %.1f..%.1f)" % [
				sabox.position.z, sabox.end.z])
		assert_true(absf(sabox.position.x - (south_x - road_w * 0.5)) < 0.6,
			"La carretera del sud ha de començar centrada al buit de les fàbriques (X %.1f)" % sabox.position.x)
	# Totes les calçades comparteixen el mateix material PBR amb triplanar de món.
	for mesh_node in [asphalt, south_asphalt]:
		if mesh_node == null:
			continue
		var m := (mesh_node as MeshInstance3D).material_override
		assert_true(m == RasoRoadBuilder.asphalt_material(),
			"Les carreteres del bosc han de portar l'asfalt PBR unificat")


func test_terrain_and_road_materials_and_ribbons() -> void:
	var terrain = load("res://scripts/raso_terrain.gd")
	assert_true(absf(float(terrain.ground_y(0.0, 0.0)) - float(terrain.height(0.0, 0.0))) < 0.001,
		"Dins la malla de terreny s'ha de trepitjar la mateixa cota")
	assert_true(absf(float(terrain.ground_y(150.0, 150.0)) - float(terrain.FOREST_EDGE_Y)) < 0.001,
		"Fora la malla de terreny el terra de bosc ha de coincidir amb el faldó")
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var ps := load("res://scenes/raso.tscn") as PackedScene
	if ps == null:
		assert_true(false, "No es pot carregar raso.tscn")
		return
	var inst := ps.instantiate()
	tree.root.add_child(inst)
	track(inst)
	var terr_mi := inst.get_node_or_null("World/Terra/Terreny") as MeshInstance3D
	assert_true(terr_mi != null, "La malla de terreny ha d'existir abans del fusionat")
	if terr_mi != null:
		var ground := terr_mi.mesh.surface_get_material(0) as ShaderMaterial
		assert_true(ground != null and ground.shader == GroundMaterial.SHADER,
			"El terreny ha de barrejar les capes amb ground_blend")
		if ground != null:
			assert_contains((ground.get_shader_parameter("albedo_a") as Texture2D).resource_path,
				"ground080", "El centre del poble ha de ser terra seca")
			assert_contains((ground.get_shader_parameter("albedo_b") as Texture2D).resource_path,
				"ground054", "La corona exterior ha de ser terra de bosc")
		# El color de vèrtex decideix la capa: dins el poble A, a la vora B.
		var arrays := terr_mi.mesh.surface_get_arrays(0)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		assert_eq(colors.size(), points.size(), "Tots els vèrtexs han de tenir màscara")
		var wrong := 0
		for i in points.size():
			var centre := absf(points[i].x) < 60.0 and absf(points[i].z) < 80.0
			var rim := absf(points[i].x) > 86.0
			if (centre and colors[i].r < 0.5) or (rim and colors[i].r > 0.5):
				wrong += 1
		assert_eq(wrong, 0, "La màscara ha de seguir el límit del poble")
	var asphalt := inst.get_node_or_null("World/Perimetre/AsfaltDelBosc") as MeshInstance3D
	var south_asphalt := inst.get_node_or_null("World/Perimetre/AsfaltDelSud") as MeshInstance3D
	var sh_l := inst.get_node_or_null("World/Perimetre/VoralOest") as MeshInstance3D
	var sh_r := inst.get_node_or_null("World/Perimetre/VoralEst") as MeshInstance3D
	var sh_sl := inst.get_node_or_null("World/Perimetre/VoralOestSud") as MeshInstance3D
	var sh_sr := inst.get_node_or_null("World/Perimetre/VoralEstSud") as MeshInstance3D
	assert_true(asphalt != null and south_asphalt != null and sh_l != null and sh_r != null
		and sh_sl != null and sh_sr != null,
		"Les calçades i els vorals del nord i del sud han de ser cintes contínues")
	if asphalt != null:
		var amat := asphalt.material_override as ShaderMaterial
		assert_true(amat != null and amat.get_shader_parameter("albedo_tex") is Texture2D,
			"L'asfalt del bosc ha de ser PBR")
		assert_true(amat != null and amat.shader.code.contains("world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz"),
			"L'asfalt del bosc ha de projectar-se en espai de món per enllaçar amb els carrers")
		var abox := asphalt.mesh.get_aabb()
		assert_true(abox.position.z <= -194.0 and abox.end.z >= -62.6,
			"La calçada del nord ha de recórrer tot el trajecte fins al creuament del poble (Z %.1f..%.1f)" % [
				abox.position.z, abox.end.z])
		assert_true(abox.position.x <= -73.0 and abox.end.x >= -67.0,
			"La calçada del nord ha de baixar per ponent (X %.1f..%.1f)" % [
				abox.position.x, abox.end.x])
		var road := inst.get_node_or_null("World/Perimetre/CarreteraDelBosc") as Node3D
		assert_true(road != null, "El node de la carretera ha d'existir")
		if road != null:
			for c in road.get_children():
				if c is MeshInstance3D:
					var mi := c as MeshInstance3D
					assert_true(mi.material_override != RasoRoadBuilder.asphalt_material(),
						"Els trams d'asfalt no poden ser caixes superposades (z-fighting)")
	# Enllaç oest i branca de les fàbriques: calçades contínues amb el mateix material.
	var oest := inst.get_node_or_null("World/Carreteres/AsfaltEnllacOest") as MeshInstance3D
	var fabrica := inst.get_node_or_null("World/Carreteres/AsfaltEnllacFabricas") as MeshInstance3D
	assert_true(oest != null and fabrica != null,
		"Falten els enllaços viaris oest i de les fàbriques")
	if oest != null:
		var omat := oest.material_override
		assert_true(omat == RasoRoadBuilder.asphalt_material(),
			"L'enllaç oest ha de fer servir l'asfalt PBR unificat")
		if asphalt != null:
			assert_true(omat == asphalt.material_override,
				"L'enllaç oest i la carretera del nord han de compartir el mateix material")
		var oa := oest.mesh.get_aabb()
		assert_true(oa.position.x <= -73.5 and absf(oa.end.x - (-7.5)) < 0.25
			and oa.position.z <= -62.0 and oa.end.z >= 50.0,
			"L'enllaç oest ha d'anar de la carretera del nord fins al Carrer Major (X %.1f..%.1f, Z %.1f..%.1f)" % [
				oa.position.x, oa.end.x, oa.position.z, oa.end.z])
	if fabrica != null:
		var fmat := fabrica.material_override
		assert_true(fmat == RasoRoadBuilder.asphalt_material(),
			"La branca de les fàbriques ha de fer servir l'asfalt PBR unificat")
		if asphalt != null:
			assert_true(fmat == asphalt.material_override,
				"La branca de les fàbriques i la carretera del nord han de compartir el mateix material")
		var fa := fabrica.mesh.get_aabb()
		assert_true(absf(fa.position.x - 7.5) < 0.25 and absf(fa.end.x - 28.0) < 0.3
			and absf(fa.position.z - 68.0) < 0.3 and absf(fa.end.z - 104.0) < 0.3,
			"La branca de les fàbriques ha d'anar del Carrer Major fins a l'esplanada sud (X %.1f..%.1f, Z %.1f..%.1f)" % [
				fa.position.x, fa.end.x, fa.position.z, fa.end.z])
	# Les llosanes de formigó del polígon queden retallades al pas de la branca.
	assert_true(inst.get_node_or_null("World/PoligonIndustrial/EsplanadaIndustrial") is MeshInstance3D,
		"L'esplanada industrial ha de ser una llosana retallada")
	assert_true(inst.get_node_or_null("World/PoligonIndustrial/LlosanaPoligon") is MeshInstance3D,
		"La llosana del polígon ha de quedar retallada al pas de la carretera")
	# El pàrquing de l'hospital comparteix el mateix asfalt i cota que els carrers.
	var lot := inst.get_node_or_null("World/HospitalGeneral/AparcamentHospital") as Node3D
	assert_true(lot != null, "Falta el pàrquing de l'hospital")
	if lot != null:
		var lot_mi: MeshInstance3D = null
		for c in lot.get_children():
			if c is MeshInstance3D:
				lot_mi = c as MeshInstance3D
				break
		assert_true(lot_mi != null, "El pàrquing ha de tenir la llosa d'asfalt")
		if lot_mi != null and asphalt != null:
			assert_true(lot_mi.material_override == asphalt.material_override,
				"El pàrquing ha de fer servir el mateix material que les carreteres")
	if sh_l != null:
		var gmat := sh_l.material_override as StandardMaterial3D
		assert_true(gmat != null and gmat.albedo_texture != null
			and gmat.albedo_texture.resource_path.contains("gravel043"),
			"Els vorals han de portar grava PBR")
		assert_true(sh_l.mesh.get_aabb().end.z <= -103.0,
			"Els vorals del nord han d'aturar-se abans d'entrar al poble")
	if sh_sl != null:
		assert_true(sh_sl.mesh.get_aabb().end.z >= 205.0,
			"Els vorals del sud han d'arribar fins a la boira")


func test_old_lowpoly_forest_pack_removed_from_raso() -> void:
	for path in ["res://scripts/raso_perimeter.gd", "res://scripts/raso_beach_gate.gd",
			"res://scripts/raso_forest.gd"]:
		var text := _read_text(path)
		assert_true(not text.is_empty(), "Falta %s" % path)
		assert_false(text.contains("Forest Model Pack"),
			"%s no ha de carregar el pack low-poly de bosc" % path)
		assert_false(text.contains("TREE_ASSET"),
			"%s no ha de fer servir TreeAsset" % path)
	var forest_script := _read_text("res://scripts/raso_forest.gd")
	for expected in ["RF_Pine", "RF_Oak", "RF_Cypress", "RF_Bush", "CarreteraDelBosc",
			"chunked_multimesh.gd", "CHUNKED_MULTIMESH", "RF_PineNeedles", "RF_OakLeaves",
			"RF_CypressTwigs"]:
		assert_contains(forest_script, expected, "raso_forest.gd ha de contenir '%s'" % expected)
	var chunked_script := _read_text("res://scripts/chunked_multimesh.gd")
	assert_contains(chunked_script, "MultiMeshInstance3D",
		"El mòdul de lots ha de construir MultiMeshInstance3D")
	assert_contains(chunked_script, "visibility_range",
		"Els lots han de tenir rangs de visibilitat per LOD")
