@tool
extends McpTestSuite
## Proves del kit Brutalista/Racionalista de les Catacumbes de l'Església
## de El Raso: 15 models GLB fets a Blender, materials PBR, escales, orígens,
## reutilització de l'equipament de l'església i del clavegueram, i muntatge.

const SCENE := "res://scenes/catacumbes.tscn"
const WORLD := "res://scripts/catacumbes_world.gd"
const SHELL := "res://scripts/catacumbes_shell.gd"
const PROPS := "res://scripts/catacumbes_props.gd"
const MULTIMEDIA_ASSETS := "res://scripts/catacumbes_assets.gd"
const MATERIAL_LIB := "res://scripts/catacumbes_material_library.gd"
const BUILD_PY := "res://assets/models/catacumbes_brutalist_source/build_catacumbes_assets.py"
const BUILD_BLEND := "res://assets/models/catacumbes_brutalist_source/catacumbes_brutalist_source.blend"

const REQUIRED_ALIASES := [
	&"loculus", &"loculus_broken", &"bone_stack", &"ossuary_pile",
	&"sarcophagus", &"sarcophagus_open", &"sarcophagus_worn",
	&"altar_reliquary", &"reliquary_box", &"candle_cluster", &"candle_stubs",
	&"bone_scatter", &"oil_lamp", &"stone_bench", &"plaque", &"urn",
	&"urn_broken", &"grille", &"grille_bent", &"rubble",
]

const OWN_MATERIALS := ["MAT_CryptBone", "MAT_CryptCavity", "MAT_CryptWetConcrete", "MAT_CryptMoss"]
const SPECIAL_MATERIALS := ["MAT_ChurchFlame", "MAT_ChurchLampWarm", "MAT_GlassDirty"]


func suite_name() -> String:
	return "catacumbes_brutalist"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _load_asset(alias: StringName) -> Node3D:
	var path := CatacumbesAssets.path_for(String(alias))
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


func test_catacombs_use_brutalist_shell_and_blender_assets() -> void:
	var scene_text := _read_text(SCENE)
	assert_false(scene_text.contains("pack_prop_dresser.gd"),
		"catacumbes.tscn no ha de portar PackPropDresser")
	assert_contains(scene_text, "res://scripts/catacumbes_world.gd", "catacumbes.tscn ha de tenir el món")
	assert_contains(scene_text, "sdfgi_enabled", "L'escena ha de tenir entorn 3D complet")
	var world_text := _read_text(WORLD)
	assert_contains(world_text, "Brutalista", "Les catacumbes han de ser Brutalista/Racionalista")
	assert_contains(world_text, "catacumbes_shell.gd", "El món ha de delegar l'arquitectura a CatacumbesShell")
	assert_contains(world_text, "catacumbes_props.gd", "El món ha de delegar el mobiliari a CatacumbesProps")
	assert_contains(world_text, "catacumbes_wear.gd", "El món ha de muntar el mòdul de desgast CatacumbesWear")
	assert_contains(world_text, "static_batcher.gd", "El món ha d'usar el fusionador")
	assert_false(world_text.contains("barrel_vault"), "Fora la volta de canó antiga")
	assert_false(world_text.contains("_b.skull"), "Fora les calaveres procedurals antigues")
	var shell_text := _read_text(SHELL)
	assert_contains(shell_text, "formigó", "L'arquitectura ha de ser de formigó vist")
	assert_contains(shell_text, "_wall_face_x", "Falten les juntes d'encofrat i els forats de tirant")
	assert_contains(shell_text, "build_ceilings", "Falten els sostres de cassetons")
	assert_contains(shell_text, "_lime_mat", "Falten els materials de desgast (calç, floridura, rovell i cera)")
	var props_text := _read_text(PROPS)
	assert_contains(props_text, "catacumbes_assets.gd", "Els props han d'instanciar el kit de les catacumbes")
	assert_contains(props_text, "spawn_church", "Cal reutilitzar el crucifix, els canelobres i els aplics de l'església")
	assert_contains(props_text, "loculus", "Falten els nínxols")
	assert_contains(props_text, "sarcophagus", "Falten els sarcòfags")
	assert_contains(props_text, "sarcophagus_worn", "Falta la variant desgastada del sarcòfag")
	assert_contains(props_text, "altar_reliquary", "Falta l'altar-reliquari")
	assert_contains(props_text, "oil_lamp", "Falten els llums d'oli")
	assert_contains(props_text, "candle_cluster", "Falten els conjunts d'espelmes")
	assert_contains(props_text, "candle_stubs", "Falten les espelmes consumides")
	assert_contains(props_text, "bone_scatter", "Falten els ossos escampats")
	assert_contains(props_text, "urn_broken", "Falta l'urna trencada")
	assert_contains(props_text, "grille_bent", "Falta la reixa deformada")
	var wear_text := _read_text("res://scripts/catacumbes_wear.gd")
	assert_contains(wear_text, "class_name CatacumbesWear", "Ha d'existir el mòdul CatacumbesWear")
	assert_contains(wear_text, "_streak", "Falten els regalims de calç i aigua")
	assert_contains(wear_text, "_wax_drips", "Falten els bassals de cera")


func test_all_catacomb_assets_exist_with_materials_and_masks() -> void:
	assert_eq(CatacumbesAssets.MODELS.size(), REQUIRED_ALIASES.size(),
		"Tots els àlies del kit han d'estar registrats a CatacumbesAssets.MODELS")
	for alias in REQUIRED_ALIASES:
		assert_true(CatacumbesAssets.MODELS.has(alias), "Àlies de catacumbes '%s' registrat" % alias)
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
				assert_true(CatacumbaMaterialLibrary.get_material(mat_name) != null,
					"%s: material '%s' inexistent" % [alias, mat_name])
				var arrays := mi.mesh.surface_get_arrays(s)
				var colors = arrays[Mesh.ARRAY_COLOR]
				assert_true(colors != null and (colors as PackedColorArray).size() > 0,
					"%s superfície %d sense color de vèrtex de desgast" % [alias, s])
		assert_gt(surfaces, 0, "%s ha de tenir superfícies" % alias)
		var box := _aabb(inst)
		assert_gt(box.size.y, 0.012, "%s ha de tenir gruix real" % alias)
		inst.free()


func test_catacomb_assets_real_world_scale_and_origins() -> void:
	var checks := {
		&"sarcophagus": {"size": Vector3(2.52, 0.99, 1.22), "tol": 0.10, "min_y": 0.0},
		&"sarcophagus_open": {"size": Vector3(2.87, 1.05, 1.49), "tol": 0.12, "min_y": 0.0},
		&"sarcophagus_worn": {"size": Vector3(3.00, 0.99, 1.28), "tol": 0.15, "min_y": 0.0},
		&"candle_stubs": {"size": Vector3(0.74, 0.25, 0.67), "tol": 0.10, "min_y": 0.0},
		&"bone_scatter": {"size": Vector3(0.83, 0.24, 0.75), "tol": 0.12, "min_y": 0.0},
		&"urn_broken": {"size": Vector3(0.95, 0.36, 0.79), "tol": 0.12, "min_y": 0.0},
		&"altar_reliquary": {"size": Vector3(2.96, 1.26, 1.46), "tol": 0.10, "min_y": 0.0},
		&"reliquary_box": {"size": Vector3(0.56, 0.36, 0.38), "tol": 0.08, "min_y": 0.0},
		&"candle_cluster": {"size": Vector3(0.86, 0.68, 0.62), "tol": 0.10, "min_y": 0.0},
		&"stone_bench": {"size": Vector3(2.24, 0.56, 0.64), "tol": 0.08, "min_y": 0.0},
		&"urn": {"size": Vector3(0.42, 0.64, 0.42), "tol": 0.08, "min_y": 0.0},
		&"bone_stack": {"size": Vector3(0.77, 0.58, 0.55), "tol": 0.14, "min_y": 0.0},
		&"ossuary_pile": {"size": Vector3(1.90, 0.96, 1.32), "tol": 0.15, "min_y": 0.0},
		&"rubble": {"size": Vector3(2.03, 1.23, 1.82), "tol": 0.25, "min_y": 0.0},
		&"loculus": {"size": Vector3(1.06, 0.82, 0.32), "tol": 0.08, "min_y": null},
		&"plaque": {"size": Vector3(1.18, 0.72, 0.10), "tol": 0.08, "min_y": null},
		&"grille": {"size": Vector3(1.08, 0.75, 0.10), "tol": 0.08, "min_y": null},
		&"grille_bent": {"size": Vector3(1.07, 0.76, 0.11), "tol": 0.10, "min_y": null},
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
			# Peces de paret: origen al pla del darrere (z=0) i dins la paret.
			assert_true(absf(box.position.z) <= 0.03,
				"%s ha de tenir el darrere a z=0 (min_z=%.3f)" % [alias, box.position.z])
		inst.free()
	# El llum d'oli penja del sostre: origen a dalt (Y=0) i baixa 1,5 m.
	var lamp := _load_asset(&"oil_lamp")
	var lb := _aabb(lamp)
	assert_true(absf(lb.end.y) <= 0.04, "El llum d'oli ha de tenir el ganxo a Y=0 (max_y=%.3f)" % lb.end.y)
	assert_true(absf(lb.size.y - 1.57) <= 0.12, "El llum d'oli ha de baixar ~1,57 m (%.2f)" % lb.size.y)
	lamp.free()


func test_catacomb_material_library_and_reuse() -> void:
	for mat_name in OWN_MATERIALS:
		assert_true(CatacumbaMaterialLibrary.DEFS.has(mat_name), "Falta el material '%s'" % mat_name)
		var m := CatacumbaMaterialLibrary.get_material(mat_name)
		assert_true(m is ShaderMaterial, "'%s' ha de ser ShaderMaterial" % mat_name)
		if m is ShaderMaterial:
			assert_true((m as ShaderMaterial).get_shader_parameter("albedo_tex") != null,
				"'%s' sense albedo" % mat_name)
	for mat_name in SPECIAL_MATERIALS:
		if mat_name == "MAT_GlassDirty":
			assert_true(CatacumbaMaterialLibrary.get_material(mat_name) is ShaderMaterial, "El vidre ha de ser de GlassMaterial")
			continue
		var m2 := CatacumbaMaterialLibrary.get_material(mat_name)
		assert_true(m2 is StandardMaterial3D, "'%s' ha de ser StandardMaterial3D" % mat_name)
		if m2 is StandardMaterial3D:
			var sm := m2 as StandardMaterial3D
			assert_true(sm.emission_enabled or mat_name == "MAT_GlassDirty",
				"'%s' ha de tenir emissió o vidre" % mat_name)
	# Materials compartits: es resolen amb BrutalistMaterialLibrary/Hero.
	var shared := CatacumbaMaterialLibrary.get_material("MAT_BlackPaint")
	assert_true(shared != null, "MAT_BlackPaint s'ha de resoldre via BrutalistMaterialLibrary")
	assert_true(CatacumbaMaterialLibrary.get_material("MAT_ChurchBronze") != null,
		"MAT_ChurchBronze s'ha de resoldre via HeroMaterialLibrary")
	for alias in [&"crucifix", &"candelabra", &"wall_sconce", &"votive_rack", &"altar_candlestick"]:
		assert_true(MansionAssets.CHURCH_MODELS.has(alias), "Falta la peça reutilitzada de l'església '%s'" % alias)


func test_build_sources_exist() -> void:
	assert_true(FileAccess.file_exists(BUILD_PY), "Ha d'existir l'script de Blender de les catacumbes")
	assert_true(FileAccess.file_exists(BUILD_BLEND), "Ha d'existir el .blend font de les catacumbes")
	var build_text := _read_text(BUILD_PY)
	assert_contains(build_text, "def build_and_save", "L'script ha de poder reconstruir i desar tots els GLB")
	assert_contains(build_text, "def validate", "L'script ha de validar les malles")
	assert_contains(build_text, "brutalist_asset_lib", "Cal reutilitzar la llibreria comuna brutalista")


func test_catacombs_scene_builds_with_assets_and_exit_door() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	var ps := load(SCENE) as PackedScene
	assert_true(ps != null, "No es pot carregar %s" % SCENE)
	if ps == null:
		return
	var inst := ps.instantiate()
	tree.root.add_child(inst)
	track(inst)
	var world := inst.get_node_or_null("World")
	assert_true(world != null, "catacumbes.tscn ha de tenir World")
	var door := inst.find_child("PortaSortidaEsglesia", true, false)
	assert_true(door != null, "Falta la porta de tornada a l'església")
	var heroes := _count_hero_nodes(inst)
	assert_gt(heroes, 40, "Les catacumbes han d'instanciar els assets hero de Blender")
	assert_true(inst.find_child("CriptaCapellans", true, false) != null, "Falta la cripta")
	assert_true(inst.find_child("Osari", true, false) != null, "Falta l'osari")
	assert_true(inst.find_child("CambraMartirs", true, false) != null, "Falta la cambra dels màrtirs")
	assert_true(inst.find_child("Desgast", true, false) != null, "Falten els decals de desgast de les catacumbes")
	assert_true(inst.find_child("Hero_CT_SarcophagusWorn", true, false) != null,
		"Falta el sarcòfag desgastat a l'escena")


func test_catacomb_models_redone_in_blender_with_anatomical_skulls() -> void:
	var build_text := _read_text(BUILD_PY)
	assert_contains(build_text, "def _ct_cavity_cup", "La calavera ha de tenir cavitats còncaves tancades")
	assert_contains(build_text, "Remesh", "La calavera s'ha de fondre amb Remesh Voxel a Blender")
	assert_contains(build_text, "MAT_CryptCavity", "Les conques oculars i nasals han de fer servir MAT_CryptCavity")
	for alias in [&"ossuary_pile", &"bone_stack", &"bone_scatter", &"sarcophagus_open", &"reliquary_box"]:
		var inst := _load_asset(alias)
		var meshes: Array[MeshInstance3D] = []
		_collect_meshes(inst, meshes)
		var has_cavity := false
		for mi in meshes:
			for s in range(mi.mesh.get_surface_count()):
				var mat := mi.mesh.surface_get_material(s)
				if mat != null and String(mat.resource_name) == "MAT_CryptCavity":
					has_cavity = true
		assert_true(has_cavity, "%s ha d'incloure les cavitats fosques de la calavera nova" % alias)
		inst.free()
	var cavities := CatacumbaMaterialLibrary.get_material("MAT_CryptCavity")
	assert_true(cavities is ShaderMaterial, "MAT_CryptCavity ha de ser un material PBR propi")


func _find_collision_box(node: Node, target_name: String) -> Array:
	if node is StaticBody3D and node.name == target_name:
		for child in node.get_children():
			if child is CollisionShape3D and (child as CollisionShape3D).shape is BoxShape3D:
				return [node as StaticBody3D, child as CollisionShape3D]
	for child in node.get_children():
		var found := _find_collision_box(child, target_name)
		if not found.is_empty():
			return found
	return []


func _blocked_at(node: Node, point: Vector3) -> String:
	if node is CollisionShape3D:
		var shape := (node as CollisionShape3D).shape
		var body := node.get_parent() as Node3D
		if shape is BoxShape3D and body != null and body.is_inside_tree():
			var local := body.global_transform.affine_inverse() * point - (node as CollisionShape3D).position
			var half := (shape as BoxShape3D).size * 0.5
			if absf(local.x) < half.x - 0.001 and absf(local.y) < half.y - 0.001 \
					and absf(local.z) < half.z - 0.001:
				return str(node.get_path())
	for child in node.get_children():
		var hit := _blocked_at(child, point)
		if hit != "":
			return hit
	return ""


func test_catacumbes_entry_stairs_floor_and_open_passages() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	var ps := load(SCENE) as PackedScene
	assert_true(ps != null, "No es pot carregar %s" % SCENE)
	if ps == null:
		return
	var inst := ps.instantiate() as Node3D
	tree.root.add_child(inst)
	track(inst)
	var world := inst.get_node_or_null("World")
	assert_true(world != null, "catacumbes.tscn ha de tenir World")
	if world == null:
		return
	# La llosa del terra ha de cobrir tota l'entrada fins a la porta (sense forat).
	var floor_nodes := _find_collision_box(world, "Llosa")
	assert_true(not floor_nodes.is_empty(), "Falta la llosa del terra")
	if not floor_nodes.is_empty():
		var floor_body := floor_nodes[0] as StaticBody3D
		var floor_size := (floor_nodes[1] as CollisionShape3D).shape as BoxShape3D
		var floor_z0 := floor_body.position.z - floor_size.size.z * 0.5
		var floor_z1 := floor_body.position.z + floor_size.size.z * 0.5
		assert_true(floor_z0 <= CatacumbesShell.Z0, "La llosa ha de començar a Z0 (%.2f)" % floor_z0)
		assert_true(floor_z1 >= CatacumbesShell.ENTRY_Z1 + 0.3,
			"La llosa ha d'arribar fins a la paret de la porta (%.2f)" % floor_z1)
	# L'escala puja cap a la porta: graons més alts i més al sud, replà a dalt.
	var step_nodes: Array = []
	for step_name in ["Grao_0", "Grao_1", "Grao_2", "Repla"]:
		var found := _find_collision_box(world, step_name)
		assert_true(not found.is_empty(), "Falta el graó '%s'" % step_name)
		step_nodes.append(found)
	if step_nodes.size() == 4:
		var prev_top := -1.0
		var prev_z := -1e9
		for entry in step_nodes:
			var body := entry[0] as StaticBody3D
			var size := ((entry[1] as CollisionShape3D).shape as BoxShape3D).size
			var top := body.position.y + size.y * 0.5
			assert_true(top > prev_top + 0.05,
				"Els graons han de pujar cap a la porta (%.2f <= %.2f)" % [top, prev_top])
			assert_true(body.position.z > prev_z,
				"Els graons han d'avançar cap al sud, cap a la porta")
			prev_top = top
			prev_z = body.position.z
		var landing := step_nodes[3][0] as StaticBody3D
		var landing_size := ((step_nodes[3][1] as CollisionShape3D).shape as BoxShape3D).size
		assert_true(absf(landing.position.y + landing_size.y * 0.5 - CatacumbesShell.ENTRY_TOP_H) < 0.03,
			"El replà de la porta ha de quedar a l'alçada del llindar")
	var door := inst.find_child("PortaSortidaEsglesia", true, false) as Node3D
	assert_true(door != null, "Falta la porta de sortida")
	if door != null:
		assert_true(absf(door.position.y - (CatacumbesShell.ENTRY_TOP_H + CatacumbesShell.ENTRY_DOOR_H * 0.5)) < 0.03,
			"La porta ha de recolzar sobre el replà elevat (y=%.2f)" % door.position.y)
	# Totes les obertures cap a les cambres han de ser transitables a baix i a dalt.
	var paths := [
		["cripta", Vector3(0.0, 0.0, 6.0), Vector3(-7.5, 0.0, 6.0)],
		["osari", Vector3(0.0, 0.0, 6.0), Vector3(7.0, 0.0, 6.0)],
		["màrtirs", Vector3(0.0, 0.0, -1.0), Vector3(0.0, 0.0, -11.0)],
	]
	for h in [0.5, 1.5]:
		for entry in paths:
			var a: Vector3 = entry[1]
			var b: Vector3 = entry[2]
			var steps := int(ceil(a.distance_to(b) / 0.25))
			for i in range(steps + 1):
				var p := a.lerp(b, float(i) / float(maxi(1, steps))) + Vector3(0.0, float(h), 0.0)
				var blocker := _blocked_at(world, p)
				assert_true(blocker == "",
					"Pas tapat cap a %s a y=%.1f (%s): %s" % [entry[0], float(h), p, blocker])


func _count_hero_nodes(node: Node) -> int:
	var total := 0
	if node is Node3D and String(node.name).begins_with("Hero_"):
		total += 1
	for child in node.get_children():
		total += _count_hero_nodes(child)
	return total
