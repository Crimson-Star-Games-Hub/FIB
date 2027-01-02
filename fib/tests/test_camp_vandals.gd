@tool
extends McpTestSuite
## Proves del **Camp dels Vàndalos**: escena, mòduls, kit de Blender, terreny
## i camí de terra, bosc amb LODs, perímetre de filferro i torre, interior
## (tugurio de la droga, clos i tron del líder), quatre vàndalos sense diàlegs,
## càscares de drogues, transicions amb El Raso, mapa i registres de zona.

const SCENE := "res://scenes/camp_vandals.tscn"
const SCENE_SCRIPT := "res://scripts/camp_vandals_scene.gd"
const WORLD := "res://scripts/camp_vandals_world.gd"
const BUILDER := "res://scripts/camp_builder.gd"
const TERRAIN := "res://scripts/camp_terrain.gd"
const FOREST := "res://scripts/camp_forest.gd"
const PERIMETER := "res://scripts/camp_perimeter.gd"
const INTERIOR := "res://scripts/camp_interior.gd"
const DRESSER := "res://scripts/camp_dresser.gd"
const SPAWNER := "res://scripts/camp_spawner.gd"
const CAMP_GATE := "res://scripts/camp_gate.gd"
const CAMP_GATE_MESH := "res://scripts/camp_gate_mesh.gd"
const CAMP_ASSETS := "res://scripts/camp_assets.gd"
const FIRE := "res://scripts/camp_fire.gd"
const FLAME := "res://scripts/camp_flame.gd"
const FLAME_SHADER := "res://shaders/camp_flame.gdshader"
const HERO_SHADER := "res://shaders/hero_pbr.gdshader"
const RASO_GATE := "res://scripts/raso_vandal_gate.gd"
const RASO_WORLD := "res://scripts/raso_world.gd"
const RASO_FOREST := "res://scripts/raso_forest.gd"
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const CampTerrainScript := preload("res://scripts/camp_terrain.gd")
const CampInteriorScript := preload("res://scripts/camp_interior.gd")
const CampForestScript := preload("res://scripts/camp_forest.gd")
const CampPerimeterScript := preload("res://scripts/camp_perimeter.gd")

const MAX_ASSET_TRIS := 40000
const MAX_KIT_TRIS := 310000
const MAX_TREE_ASSETS_RATIO := 0.62


func suite_name() -> String:
	return "camp_vandals"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _consts(path: String) -> Dictionary:
	var script = load(path)
	if script == null:
		return {}
	return script.get_script_constant_map()


func _collect_nodes(node: Node, out: Array[Node]) -> void:
	out.append(node)
	for c in node.get_children():
		_collect_nodes(c, out)


func _collect_wrappers(node: Node, prefix: String, out: Array[Node3D]) -> void:
	if node is Node3D and node.has_meta("fib_asset") and String(node.name).begins_with(prefix):
		out.append(node as Node3D)
	for c in node.get_children():
		_collect_wrappers(c, prefix, out)


func _collect_meshes(node: Node, out: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append(node as MeshInstance3D)
	for c in node.get_children():
		_collect_meshes(c, out)


func _collect_label_texts(node: Node, out: Array[String]) -> void:
	if node is Label3D:
		var t := String((node as Label3D).text)
		if not t.is_empty():
			out.append(t)
	for c in node.get_children():
		_collect_label_texts(c, out)


func _tris(mesh: Mesh) -> int:
	var total := 0
	for s in range(mesh.get_surface_count()):
		var arrays := mesh.surface_get_arrays(s)
		var idx = arrays[Mesh.ARRAY_INDEX]
		if idx != null and (idx as PackedInt32Array).size() > 0:
			total += int((idx as PackedInt32Array).size() / 3)
		else:
			total += int((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3)
	return total


func _load_scene(tree: SceneTree) -> Node:
	var ps := load(SCENE) as PackedScene
	if ps == null:
		return null
	var inst := ps.instantiate()
	# Les proves inspeccionen l'escena abans del primer `process_frame`; marcar
	# el batcher evita que el seu diferit quedi penjat amb un node alliberat.
	inst.set_meta(&"static_batcher_done", true)
	tree.root.add_child(inst)
	track(inst)
	return inst


# ============================================================================
#  Escena, estàndards visuals i modularitat
# ============================================================================

func test_scene_exists_and_follows_visual_standard() -> void:
	for path in [SCENE, SCENE_SCRIPT, WORLD, BUILDER, TERRAIN, FOREST, PERIMETER,
			INTERIOR, DRESSER, SPAWNER, CAMP_GATE, CAMP_GATE_MESH, CAMP_ASSETS, FIRE, FLAME,
			FLAME_SHADER, HERO_SHADER, RASO_GATE]:
		assert_true(ResourceLoader.exists(path), "Ha d'existir %s" % path)
	var text := _read_text(SCENE)
	assert_contains(text, "res://scripts/camp_vandals_scene.gd", "Falta el director de l'escena")
	assert_contains(text, "res://scripts/camp_vandals_world.gd", "Falta el generador del món")
	assert_contains(text, "res://scripts/camp_spawner.gd", "Falta el spawner dels quatre vàndalos")
	assert_contains(text, "res://scripts/hud.gd", "Falta el HUD")
	assert_contains(text, "res://scenes/post_process.tscn", "Falta la vinyeta")
	assert_contains(text, "post_process.tscn", "Falta el post-processat")
	assert_contains(text, "[node name=\"PostProcess\"", "Falta el node PostProcess")
	assert_contains(text, "sky_dusk.tres", "La posta de sol ha de tenir el cel HDRI de capvespre")
	assert_contains(text, "[node name=\"ProbeCamp\" type=\"ReflectionProbe\"", "Falta la sonda de reflexos")
	assert_contains(text, "box_projection = true", "La sonda ha de projectar caixa")
	assert_contains(text, "tonemap_mode = 3", "Ha d'usar ACES")
	assert_contains(text, "glow_enabled = true", "Ha de tenir glow")
	assert_contains(text, "ssao_enabled = true", "Ha de tenir SSAO")
	assert_contains(text, "ssil_enabled = true", "Ha de tenir SSIL")
	assert_contains(text, "fog_enabled = true", "Ha de tenir boira horitzontal")
	assert_contains(text, "volumetric_fog_enabled = true", "Ha de tenir boira volumètrica")
	assert_contains(text, "shadow_enabled = true", "El sol ha de projectar ombres")
	assert_contains(text, "directional_shadow_mode = 0", "Ha de fer servir una sola cascada d'ombra")
	assert_contains(text, "directional_shadow_max_distance = 48.0", "Ha de limitar l'abast de les ombres")
	assert_contains(text, "[node name=\"DecalPass\" type=\"Node3D\" parent=\".\"]", "Falta DecalPass")
	assert_contains(text, "zone = \"camp_vandals\"", "Les passades han de declarar la zona camp_vandals")
	assert_contains(text, "[node name=\"HeroDressing\"", "Falta HeroDressing")
	assert_contains(text, "[node name=\"AmbientLife\"", "Falta AmbientLife")
	assert_contains(text, "[node name=\"VandalSpawner\"", "Falta VandalSpawner")
	assert_contains(text, "[node name=\"Player\"", "Falta el jugador")


func test_world_is_split_into_modules_and_uses_static_batcher() -> void:
	var world := _read_text(WORLD)
	for expected in ["camp_builder.gd", "camp_terrain.gd", "camp_forest.gd",
			"camp_perimeter.gd", "camp_interior.gd", "camp_dresser.gd", "camp_gate.gd",
			"static_batcher.gd", "bake_deferred(self)", "_build_exit", "_build_bounds"]:
		assert_contains(world, expected, "El món ha d'orquestrar '%s'" % expected)
	for entry in [[WORLD, 320], [SCENE_SCRIPT, 120], [BUILDER, 360], [TERRAIN, 420],
			[FOREST, 440], [PERIMETER, 470], [INTERIOR, 500], [DRESSER, 430],
			[SPAWNER, 300], [CAMP_GATE, 430], [CAMP_GATE_MESH, 260], [CAMP_ASSETS, 260],
			[FIRE, 320], [RASO_GATE, 470]]:
		var lines := _read_text(String(entry[0])).split("\n").size()
		assert_true(lines <= int(entry[1]),
			"%s té %d línies (màxim recomanat %d)" % [entry[0], lines, int(entry[1])])
	# Cap script del camp no ha d'escampar rutes literals d'escena: tot passa
	# pel registre `SceneTransitions` / `MapScreen`.
	for path in [SCENE_SCRIPT, WORLD, BUILDER, TERRAIN, FOREST, PERIMETER, INTERIOR,
			DRESSER, SPAWNER, CAMP_GATE, CAMP_ASSETS, FIRE, RASO_GATE]:
		var src := _read_text(path)
		assert_false(src.contains("res://scenes/"), "%s no pot escampar rutes res://scenes/" % path)
		assert_false(src.contains("change_scene_to_file"), "%s ha de passar per LoadingScreen" % path)


func test_scripts_reuse_existing_building_blocks() -> void:
	var assets := _read_text(CAMP_ASSETS)
	assert_contains(assets, "HeroMaterialLibrary.get_material", "CampAssets ha d'aplicar HeroMaterialLibrary")
	assert_contains(assets, "MansionAssets.local_aabb", "CampAssets ha de reutilitzar l'AABB de MansionAssets")
	var forest := _read_text(FOREST)
	for expected in ["raso_forest.gd", "chunked_multimesh.gd", "forest_lod_meshes()",
			"RasoAssets.spawn", "\"dead_tree\""]:
		assert_contains(forest, expected, "El bosc del camp ha de reutilitzar '%s'" % expected)
	assert_contains(_read_text(RASO_FOREST), "func forest_lod_meshes", "RasoForest ha d'exposar els LODs")
	var builder := _read_text(BUILDER)
	for expected in ["extends FactoryBuilder", "CAMP_ASSETS.spawn", "MansionAssets.spawn_platja",
			"RasoAssets.spawn", "DecalDresser.make_floor"]:
		assert_contains(builder, expected, "CampBuilder ha de reutilitzar '%s'" % expected)
	var interior := _read_text(INTERIOR)
	for expected in ["FIRE_SCRIPT.add_light", "FIRE_SCRIPT.add_particles", "b.platja(",
			"b.add_box_collision"]:
		assert_contains(interior, expected, "L'interior ha de reutilitzar '%s'" % expected)
	var fire := _read_text(FIRE)
	assert_contains(fire, "flickering_omni.gd", "Les flames han de reutilitzar FlickeringOmni")
	assert_contains(_read_text("res://scripts/flickering_omni.gd"), "FlickerPattern.factor",
		"FlickeringOmni ha de continuar venint de FlickerPattern")
	var spawner := _read_text(SPAWNER)
	for expected in ["NpcFactoryScript.spawn(", "TERRAIN_SCRIPT.height(", "preload(\"res://scripts/camp_terrain.gd\")",
			"preload(\"res://scripts/camp_interior.gd\")", "EXPECTED_COUNT := 4"]:
		assert_contains(spawner, expected, "El spawner ha de reutilitzar '%s'" % expected)


# ============================================================================
#  Kit de Blender i materials
# ============================================================================

func test_camp_assets_exist_grounded_and_bounded() -> void:
	var models: Dictionary = CampAssets.MODELS
	assert_eq(models.size(), 23, "El kit del camp ha de tenir 23 models")
	var total_tris := 0
	for alias in models.keys():
		var path := CampAssets.path_for(String(alias))
		assert_true(ResourceLoader.exists(path), "Falta el model %s" % path)
		var ps := load(path) as PackedScene
		assert_true(ps != null, "No es pot carregar %s" % path)
		if ps == null:
			continue
		var inst := ps.instantiate() as Node3D
		var meshes: Array[MeshInstance3D] = []
		_collect_meshes(inst, meshes)
		assert_eq(meshes.size(), 1, "%s ha de ser una sola malla amb diverses superfícies" % alias)
		if meshes.is_empty():
			inst.free()
			continue
		var mesh := meshes[0].mesh
		var tris := _tris(mesh)
		total_tris += tris
		assert_true(tris <= MAX_ASSET_TRIS,
			"%s té %d triangles (màxim %d)" % [alias, tris, MAX_ASSET_TRIS])
		var box := mesh.get_aabb()
		assert_true(box.size.x > 0.2 and box.size.y > 0.10 and box.size.z > 0.2,
			"%s ha de tenir volum real" % alias)
		assert_true(absf(box.position.y) <= 0.08,
			"%s ha de tenir la base a Y=0 (min_y=%.3f)" % [alias, box.position.y])
		var center := box.get_center()
		# La tarima es centra sense comptar l'esglaó, que surt pel davant.
		var front := 0.3 if String(alias) == "dais" else 0.12
		assert_true(absf(center.x) <= 0.12 and absf(center.z) <= front,
			"%s ha d'estar centrat a l'origen (centre %.2f, %.2f)" % [alias, center.x, center.z])
		# Totes les superfícies tenen material del projecte i el vèrtex porta AO.
		var has_vertex_color := false
		for s in range(mesh.get_surface_count()):
			var mat := mesh.surface_get_material(s)
			assert_true(mat != null, "%s: superfície %d sense material" % [alias, s])
			if mat != null:
				var mname := String(mat.resource_name)
				assert_true(mname.begins_with("MAT_"), "%s: material '%s' fora del conveni MAT_*" % [alias, mname])
				assert_true(HeroMaterialLibrary.get_material(mname) != null,
					"%s: HeroMaterialLibrary no coneix '%s'" % [alias, mname])
			var arrays := mesh.surface_get_arrays(s)
			var cols = arrays[Mesh.ARRAY_COLOR]
			if cols != null and (cols as PackedColorArray).size() > 0:
				has_vertex_color = true
		assert_true(has_vertex_color, "%s ha de portar color de vèrtex amb AO cuita" % alias)
		inst.free()
	assert_true(total_tris <= MAX_KIT_TRIS,
		"El kit sencer ha de cabre en un pressupost raonable (%d triangles, màxim %d)" % [
			total_tris, MAX_KIT_TRIS])
	# Les peces clau han de ser prou riques per donar qualitat AA.
	for key in [&"watchtower", &"trophy_rack", &"drug_shack", &"pit_ring", &"hanging_cage"]:
		var ps := load(CampAssets.path_for(String(key))) as PackedScene
		assert_true(ps != null, "Falta la peça hero %s" % key)


func test_camp_materials_are_pbr_or_emissive() -> void:
	var hero_defs: Dictionary = HeroMaterialLibrary.DEFS
	for mname in ["MAT_ScrapCorrugated", "MAT_CampWood", "MAT_CampWoodDark", "MAT_CampTarp",
			"MAT_CampTarpPatch", "MAT_CampTarpDark", "MAT_CampClothRed", "MAT_CampClothDark",
			"MAT_VandalPaint", "MAT_VandalBone", "MAT_VandalTeeth", "MAT_CampIron",
			"MAT_CampBark", "MAT_CampHorn", "MAT_RubberTire", "MAT_VandalPlastic",
			"MAT_FuelBlue", "MAT_CampDark"]:
		assert_true(hero_defs.has(mname), "HeroMaterialLibrary.DEFS ha de tenir %s" % mname)
		var mat = HeroMaterialLibrary.get_material(mname)
		assert_true(mat is ShaderMaterial, "%s ha de ser PBR amb hero_pbr.gdshader" % mname)
		if mat is ShaderMaterial:
			var sm := mat as ShaderMaterial
			assert_true(sm.get_shader_parameter("orm_tex") != null, "%s ha de llegir l'ORM" % mname)
			assert_true(float(sm.get_shader_parameter("detail_mix")) > 0.0, "%s ha de tenir detall" % mname)
			if String(mname) in ["MAT_CampWood", "MAT_CampWoodDark", "MAT_CampTarp",
					"MAT_CampTarpPatch", "MAT_CampTarpDark", "MAT_CampClothRed", "MAT_CampClothDark",
					"MAT_VandalTeeth", "MAT_CampIron", "MAT_CampHorn", "MAT_CampBark"]:
				assert_true(float(sm.get_shader_parameter("uv_scale")) >= 0.8,
					"%s ha de tenir textura de gra fi (uv_scale alt)" % mname)
	assert_true(float(hero_defs["MAT_ScrapCorrugated"].get("uv_scale", 0.0)) >= 1.0,
		"La xapa ondulada ha de mostrar les ondulacions de prop")
	assert_true(float(hero_defs["MAT_VandalBone"].get("uv_scale", 0.0)) >= 1.2,
		"L'os ha de tenir porus i gra fi de prop")
	assert_contains(String(hero_defs["MAT_VandalBone"].get("folder", "")), "plaster",
		"L'os ha de fer servir una textura de guix porós")
	for special in ["MAT_DrugGlass", "MAT_DrugResidue"]:
		var smat = HeroMaterialLibrary.get_material(special)
		assert_true(smat is StandardMaterial3D, "%s ha de ser un material especial" % special)
		if smat is StandardMaterial3D:
			var std := smat as StandardMaterial3D
			assert_true(std.emission_enabled and std.emission_energy_multiplier > 0.0,
				"%s ha de brillar suaument" % special)
	var pbr_ids := [&"camp_forest_soil", &"camp_clearing", &"camp_path", &"camp_mud"]
	for id in pbr_ids:
		assert_true(PbrMaterialLibrary.MATERIALS.has(id), "Falta el material PBR '%s'" % id)
		assert_true(PbrMaterialLibrary.has_textures(id), "Falten textures per a '%s'" % id)
		var pbr := PbrMaterialLibrary.make(id)
		assert_true(pbr.albedo_texture != null and pbr.normal_texture != null,
			"'%s' ha de tenir albedo i normal reals" % id)
		assert_true(pbr.roughness_texture != null and pbr.ao_enabled, "'%s' ha de llegir l'ORM" % id)


# ============================================================================
#  Terreny, camí de terra i bosc
# ============================================================================

func test_terrain_path_and_clearing_are_organic_and_connected() -> void:
	var pts: Array = CampTerrainScript.PATH_POINTS
	assert_true(pts.size() >= 12, "El camí de terra ha de tenir prou punts per serpentir")
	var first: Vector2 = pts[0]
	var last: Vector2 = pts[pts.size() - 1]
	assert_true(first.y >= 54.5, "El camí ha de néixer al sud del bosc (z=%.1f)" % first.y)
	assert_true(last.y <= -19.0, "El camí ha d'arribar fins al clos del líder (z=%.1f)" % last.y)
	assert_true(CampTerrainScript.PATH_HALF_WIDTH >= 2.0, "El camí ha de tenir amplada de pista")
	assert_true(absf(CampTerrainScript.path_point_at(14.0).x) < 0.4,
		"El camí ha de creuar la porta pel centre (x≈0)")
	assert_true(CampTerrainScript.clearing_weight(0.0, -9.0) > 0.99, "El centre de la clariana ha de ser net")
	assert_true(CampTerrainScript.clearing_weight(40.0, 0.0) <= 0.0, "Fora de la clariana comença el bosc")
	assert_true(absf(CampTerrainScript.height(0.0, 14.0)) < 0.4, "La porta ha de ser en terreny pla")
	assert_true(absf(CampTerrainScript.height(0.0, -9.0)) < 0.3, "La clariana ha de ser majoritàriament plana")
	assert_true(CampTerrainScript.height(-43.0, 0.0) > 1.0, "Els turons baixos han de tancar el límit del món")
	assert_true(CampTerrainScript.height(-2.4, 55.0) < 1.2, "El passadís sud del camí no ha de quedar tancat")
	# Les roderes són relleu de debò, no una cinta de textura.
	var mid := CampTerrainScript.path_point_at(34.0)
	var centre_y := CampTerrainScript.height(mid.x, 34.0)
	var rut_y := INF
	for k in range(-12, 13):
		rut_y = minf(rut_y, CampTerrainScript.height(mid.x + float(k) * 0.12, 34.0))
	assert_true(centre_y - rut_y > 0.02, "El camí ha de tenir roderes enfonsades (%.3f m)" % (centre_y - rut_y))

	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var inst := _load_scene(tree)
	if inst == null:
		assert_true(false, "No s'ha pogut instanciar el camp")
		return
	var terrain := inst.get_node_or_null("World/Terreny") as Node3D
	assert_true(terrain != null, "Falta el node World/Terreny")
	if terrain == null:
		return
	var mi := terrain.get_node_or_null("MallaTerreny") as MeshInstance3D
	assert_true(mi != null and mi.mesh != null, "Falta la malla del terreny")
	if mi != null and mi.mesh != null:
		var mesh := mi.mesh
		assert_eq(mesh.get_surface_count(), 1, "El terreny ha de ser una sola superfície")
		var mat := (mi.material_override if mi.material_override != null \
			else mesh.surface_get_material(0)) as ShaderMaterial
		assert_true(mat != null and mat.shader.resource_path.ends_with("ground_blend.gdshader"),
			"Bosc, clariana i camí s'han de fondre amb ground_blend")
		var cols: PackedColorArray = mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		var soft := 0
		for c in cols:
			if c.r > 0.1 and c.r < 0.9:
				soft += 1
		assert_true(soft > 300, "La vora de la clariana ha de ser gradual (%d vèrtexs)" % soft)
		assert_true(_tris(mesh) > 18000, "El terreny ha de tenir prou triangles per a la corona de turons")
	assert_true(terrain.get_node_or_null("CamiDeTerra") == null, "El camí ja no pot ser una cinta sobreposada")
	var body := terrain.get_node_or_null("ColisioTerreny") as StaticBody3D
	assert_true(body != null, "El terreny ha de tenir col·lisió")
	if body != null:
		var cs := body.get_child(0) as CollisionShape3D
		assert_true(cs != null and cs.shape is ConcavePolygonShape3D, "La col·lisió ha de ser trimesh")
		if cs != null and cs.shape is ConcavePolygonShape3D:
			assert_true((cs.shape as ConcavePolygonShape3D).get_faces().size() > 50000,
				"La col·lisió trimesh ha de cobrir tota la graella")


func test_forest_uses_reused_raso_lods_and_keeps_corridors_clear() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var inst := _load_scene(tree)
	if inst == null:
		return
	var forest := inst.get_node_or_null("World/Bosc") as Node3D
	assert_true(forest != null, "Falta el bosc del camp")
	if forest == null:
		return
	var trees := 0
	var bushes := 0
	var species_seen := {}
	var proper_per_species := {}
	var shadow_per_species := {}
	var lod_suffix_seen := {}
	for child in forest.get_children():
		if not (child is MultiMeshInstance3D):
			continue
		var mmi := child as MultiMeshInstance3D
		var mm := mmi.multimesh
		if mm == null or mm.mesh == null:
			continue
		var nm := String(mmi.name)
		var parts := nm.split("_")
		var suffix := parts[parts.size() - 1]
		lod_suffix_seen[suffix] = true
		if nm.begins_with("Arbres_"):
			var species := parts[1]
			species_seen[species] = true
			if suffix == "Proper":
				trees += mm.instance_count
				proper_per_species[species] = int(proper_per_species.get(species, 0)) + 1
			elif suffix == "Ombra":
				shadow_per_species[species] = int(shadow_per_species.get(species, 0)) + 1
				assert_eq(mmi.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY,
					"%s ha de ser només d'ombra" % nm)
			var positions: PackedVector3Array = mmi.get_meta("instance_positions", PackedVector3Array())
			assert_eq(positions.size(), mm.instance_count, "%s ha de conservar les posicions" % nm)
			if suffix == "Proper":
				for p in positions:
					var gy: float = CampTerrainScript.height(p.x, p.z)
					assert_true(absf(p.y - gy) < 0.05, "Arbre flotant o enterrat a (%.1f, %.1f)" % [p.x, p.z])
					assert_true(CampTerrainScript.clearing_weight(p.x, p.z) <= 0.0,
						"Hi ha un arbre dins la clariana a (%.1f, %.1f)" % [p.x, p.z])
					assert_true(CampTerrainScript.distance_to_path(p.x, p.z)
						>= CampTerrainScript.PATH_HALF_WIDTH + CampForestScript.TREE_PATH_CLEAR - 0.05,
						"Hi ha un arbre dins el passadís del camí a (%.1f, %.1f)" % [p.x, p.z])
					var dx := (p.x - CampForestScript.RING_CENTER.x) / CampForestScript.RING_PAD_RX
					var dz := (p.z - CampForestScript.RING_CENTER.y) / CampForestScript.RING_PAD_RZ
					assert_true(dx * dx + dz * dz >= 0.999,
						"Hi ha un arbre dins l'anell del perímetre a (%.1f, %.1f)" % [p.x, p.z])
		elif nm.begins_with("Matolls_") and suffix == "Proper":
			bushes += mm.instance_count
	assert_true(trees >= 200, "El bosc del camp ha de tenir prou arbres (n'hi ha %d)" % trees)
	assert_true(bushes >= 240, "El sotabosc ha de tenir prou matolls (n'hi ha %d)" % bushes)
	assert_true(species_seen.size() >= 3, "Hi han de conviure pi, alzina i xiprer")
	for suffix in ["Proper", "Mig", "Llunya", "Ombra"]:
		assert_true(lod_suffix_seen.has(suffix), "Falta el nivell de LOD '%s' al bosc del camp" % suffix)
	for species in proper_per_species.keys():
		assert_eq(int(proper_per_species[species]), int(shadow_per_species.get(species, -1)),
			"Cada cel·la de '%s' ha de tenir el seu lot d'ombra" % species)
	var collisions := forest.get_node_or_null("ColisionsTroncs")
	assert_true(collisions != null and collisions.get_child_count() >= trees,
		"Cada arbre del camp ha de tenir col·lisió de tronc")
	var dead := forest.get_node_or_null("ArbresMorts")
	assert_true(dead != null and dead.get_child_count() >= 6, "Hi ha d'haver arbres morts al bosc del camp")


# ============================================================================
#  Perímetre, torre, porta i rètols
# ============================================================================

func test_perimeter_has_palisade_barbed_wire_and_watchtower() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var inst := _load_scene(tree)
	if inst == null:
		return
	var per := inst.get_node_or_null("World/PortaIPerimetre") as Node3D
	assert_true(per != null, "Falta el perímetre del camp")
	if per == null:
		return
	var palisade := per.get_node_or_null("Palissada") as Node3D
	var fence := per.get_node_or_null("FilferroPerimetral") as Node3D
	var tower := per.get_node_or_null("TorreDeGuaita") as Node3D
	var gate := per.get_node_or_null("Porta") as Node3D
	assert_true(palisade != null and fence != null and tower != null and gate != null,
		"Falten la palissada, el filferro, la torre o la porta")
	if palisade == null or fence == null or tower == null or gate == null:
		return
	var walls: Array[Node3D] = []
	var posts: Array[Node3D] = []
	var fences: Array[Node3D] = []
	var coils: Array[Node3D] = []
	_collect_wrappers(palisade, "Palissada", walls)
	_collect_wrappers(palisade, "PalPorta", posts)
	_collect_wrappers(fence, "Filferro", fences)
	_collect_wrappers(fence, "Espiral", coils)
	assert_true(walls.size() >= 30, "La palissada ha d'envoltar la clariana (%d trams)" % walls.size())
	assert_eq(posts.size(), 2, "La porta ha de tenir dos pals grossos de palissada")
	assert_true(fences.size() >= 32, "El filferro exterior ha de donar la volta al camp (%d trams)" % fences.size())
	assert_true(coils.size() >= 10, "Hi ha d'haver espirals de filferro punxós (%d)" % coils.size())
	for w in walls:
		assert_true(not (w.position.z > 8.0 and absf(w.position.x) < 3.2),
			"Cap tram de palissada no pot tapar la porta (x=%.1f, z=%.1f)" % [w.position.x, w.position.z])
		assert_true(not (absf(w.position.x - 6.1) < 2.6 and absf(w.position.z - 13.0) < 2.6),
			"Cap tram de palissada no pot quedar dins la torre")
	for f in fences:
		assert_true(not (f.position.z > 8.0 and absf(f.position.x) < 5.4),
			"Cap tros de filferro no pot tapar l'entrada (x=%.1f, z=%.1f)" % [f.position.x, f.position.z])
	var tower_assets: Array[Node3D] = []
	_collect_wrappers(tower, "Torre", tower_assets)
	assert_eq(tower_assets.size(), 1, "La torre de guaita ha de ser un únic asset CV_Watchtower")
	if not tower_assets.is_empty():
		var box := MansionAssets.local_aabb(tower_assets[0])
		assert_true(box.size.y >= 7.0, "La torre ha de superar els 7 m d'alçada (%.2f)" % box.size.y)
	assert_true(tower.get_child_count() >= 6, "La torre ha de tenir col·lisions de potes, pis i baranes")
	var torches: Array[Node3D] = []
	_collect_wrappers(per, "Torxa", torches)
	assert_true(torches.size() >= 5, "El camí i la porta han de tenir torxes (%d)" % torches.size())
	# La porta no és una `Door` accionable amb [E]: és la porta automàtica de
	# fusta `PortaCamp` (`camp_gate.gd`), que s'obre amb el permís del vigilant.
	var all: Array[Node] = []
	_collect_nodes(inst, all)
	var doors := 0
	for n in all:
		if n is Door:
			doors += 1
	assert_eq(doors, 0, "El camp no ha de tenir portes accionables amb [E]")
	# Les barricades de ferralla flanquegen la porta sense tapar el camí.
	assert_contains(_read_text(PERIMETER), "BARRIER_EAST_POS", "Falta la barricada est")
	assert_contains(_read_text(PERIMETER), "BARRIER_WEST_POS", "Falta la barricada oest")


func test_gate_side_wings_seal_the_palisade_opening() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var inst := _load_scene(tree)
	if inst == null:
		return
	var per := inst.get_node_or_null("World/PortaIPerimetre") as Node3D
	assert_true(per != null, "Falta el perímetre del camp")
	if per == null:
		return
	var porta := per.get_node_or_null("Porta") as Node3D
	assert_true(porta != null, "Falta el grup Porta del perímetre")
	if porta == null:
		return
	var gap_ends: Array = porta.get_meta("gate_gap_ends", [])
	assert_eq(gap_ends.size(), 2, "La porta ha de conèixer els dos extrems de l'obertura")
	if gap_ends.size() < 2:
		return
	for idx in range(2):
		var side := -1.0 if idx == 0 else 1.0
		var suffix := "Oest" if side < 0.0 else "Est"
		var post := Vector2(side * float(CampPerimeterScript.GATE_POST_SEP),
			float(CampPerimeterScript.GATE_Z))
		var gap_end: Vector2 = gap_ends[idx]
		var expected_len := post.distance_to(gap_end)
		var wing := porta.get_node_or_null("AlaPorta" + suffix) as Node3D
		assert_true(wing != null and wing.has_meta("fib_asset"),
			"Falta el braç lateral de palissada '%s' de la porta" % suffix)
		if wing != null:
			var box := MansionAssets.local_aabb(wing)
			assert_true(box.grow(0.35).has_point(Vector3(post.x, box.get_center().y, post.y)),
				"El braç '%s' ha de tocar el pal de la porta" % suffix)
			assert_true(box.grow(0.35).has_point(Vector3(gap_end.x, box.get_center().y, gap_end.y)),
				"El braç '%s' ha d'enllaçar amb la palissada" % suffix)
		var body := porta.get_node_or_null("ColisioAlaPorta" + suffix) as StaticBody3D
		assert_true(body != null, "Falta la col·lisió del braç lateral '%s'" % suffix)
		if body != null:
			var box_shape: BoxShape3D = null
			for c in body.get_children():
				if c is CollisionShape3D and (c as CollisionShape3D).shape is BoxShape3D:
					box_shape = (c as CollisionShape3D).shape as BoxShape3D
			assert_true(box_shape != null, "El braç '%s' ha de tenir una col·lisió de caixa" % suffix)
			if box_shape != null:
				assert_true(box_shape.size.z >= expected_len - 0.02,
					"La col·lisió del braç '%s' ha de cobrir el buit lateral (%.2f < %.2f)" % [
						suffix, box_shape.size.z, expected_len])


func test_gate_is_a_wooden_double_door_with_automatic_guard_dialogue() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var dm: Node = tree.root.get_node_or_null("DialogueManager")
	if dm == null:
		skip("No hi ha DialogueManager")
		return
	# Estat net de flags i diàleg perquè la porta comenci tancada.
	var old_flags := {}
	for flag in ["camp_permis_pas", "assalt_camp_en_curs", "assalt_camp_guanyat"]:
		old_flags[flag] = bool(dm.get_flag(flag, false))
		dm.set_flag(flag, false)
	var old_modal := GameState.modal_open
	if String(dm.current_npc_id) != "":
		dm.end_dialogue()
	GameState.modal_open = false
	var inst := _load_scene(tree)
	if inst == null:
		for flag in old_flags:
			dm.set_flag(String(flag), bool(old_flags[flag]))
		return
	var gate := inst.get_node_or_null("World/PortaCamp") as StaticBody3D
	assert_true(gate != null, "Falta la porta de fusta PortaCamp al món")
	if gate != null:
		assert_true(gate.is_in_group("camp_gate"), "La porta ha de ser al grup camp_gate")
		assert_true(gate.is_closed(), "Sense permisos la porta ha de començar tancada")
		var script := gate.get_script() as Script
		assert_true(script != null and String(script.resource_path).ends_with("camp_gate.gd"),
			"La porta ha de dur camp_gate.gd")
		var col := gate.get_node_or_null("ColisioPorta") as CollisionShape3D
		assert_true(col != null and not col.disabled,
			"La porta tancada ha de tenir la col·lisió activa")
		var total_meshes := 0
		for hinge_name in ["FrontissaOest", "FrontissaEst"]:
			var hinge := gate.get_node_or_null(hinge_name) as Node3D
			assert_true(hinge != null, "Falta la frontissa %s" % hinge_name)
			if hinge == null:
				continue
			assert_true(absf(hinge.rotation.y) < 0.01, "%s ha de començar tancada" % hinge_name)
			var meshes: Array[MeshInstance3D] = []
			_collect_meshes(hinge, meshes)
			assert_true(meshes.size() >= 25,
				"%s ha de tenir taulons, travessers i ferramenta reals (%d peces)" % [
					hinge_name, meshes.size()])
			for mi in meshes:
				assert_true(mi.mesh != null and mi.material_override != null,
					"Cada peça de la porta ha de tenir malla i material PBR")
			total_meshes += meshes.size()
		assert_true(total_meshes >= 50, "La porta ha de ser una doble fulla de fusta completa")
		var zone := gate.get_node_or_null("ZonaDialegGuarda") as Area3D
		assert_true(zone != null, "Falta l'àrea de diàleg automàtic a la porta")
		if zone != null:
			assert_true(zone.get_signal_connection_list("body_entered").size() > 0,
				"L'àrea de la porta ha d'escoltar l'entrada del jugador")
		# Acostar-se a la porta tancada ha de disparar el diàleg del vigilant.
		var started: bool = gate.call("try_start_guard_dialogue")
		assert_true(started, "El diàleg del vigilant s'ha d'iniciar automàticament a la porta")
		if started:
			assert_eq(String(dm.current_npc_id), "vandal_guarda",
				"El diàleg automàtic ha de ser el del vigilant de la torre")
			dm.end_dialogue()
		# Amb el permís de pas la porta s'obre, deixa passar i ja no crida el vigilant.
		dm.set_flag("camp_permis_pas", true)
		assert_true(gate.is_open(), "Amb camp_permis_pas la porta s'ha d'obrir")
		assert_true(col != null and col.disabled,
			"La col·lisió de la porta s'ha de desactivar en obrir-la")
		gate.call("_animate_leaves", true)
		var left := gate.get_node_or_null("FrontissaOest") as Node3D
		var right := gate.get_node_or_null("FrontissaEst") as Node3D
		if left != null and right != null:
			assert_true(left.rotation.y > deg_to_rad(60.0),
				"La fulla oest ha de girar cap a l'interior del camp")
			assert_true(right.rotation.y < -deg_to_rad(60.0),
				"La fulla est ha de girar cap a l'interior del camp")
		assert_false(bool(gate.call("try_start_guard_dialogue")),
			"Amb la porta oberta no s'ha de tornar a disparar el diàleg")
	for flag in old_flags:
		dm.set_flag(String(flag), bool(old_flags[flag]))
	GameState.modal_open = old_modal


func test_no_signs_announce_the_hidden_camp() -> void:
	# Els vàndalos no anuncien la seva presència: cap rètol amb el nom del
	# campament ni avisos d'alto al camí, ni al portal de ponent d'El Raso.
	var per := _read_text(PERIMETER)
	var gate := _read_text(RASO_GATE)
	var builder := _read_text(BUILDER)
	for src in [per, gate, builder]:
		for forbidden in ["CAMPAMENTO VÁNDALO", "CAMPAMENTO VANDALO", "¡ALTO!", "ALTO!",
				"PROHIBIDO EL PASO", "wood_sign", "Label3D", "fit_text_pixel_size"]:
			assert_false(src.contains(forbidden),
				"No pot quedar '%s' a la retolació del camp" % forbidden)
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var inst := _load_scene(tree)
	if inst == null:
		return
	var per_node := inst.get_node_or_null("World/PortaIPerimetre")
	if per_node == null:
		assert_true(false, "Falta el perímetre")
		return
	var texts: Array[String] = []
	_collect_label_texts(per_node, texts)
	assert_eq(texts.size(), 0, "El perímetre del camp no pot tenir cap text de cartell: %s" % str(texts))
	# A l'escena només queden els Label3D dels NPCs (prompt i nom, ocults).
	var all: Array[Node] = []
	_collect_nodes(inst, all)
	for n in all:
		if n is Label3D:
			assert_true(n.get_parent() is NPC or (n.get_parent() != null and n.get_parent().get_parent() is NPC),
				"Label3D inesperat fora dels NPCs: %s" % n.name)


# ============================================================================
#  Interior: tugurio, clos, líder i càscares de drogues
# ============================================================================

func test_interior_has_drug_lab_fight_pit_and_leader_throne() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var inst := _load_scene(tree)
	if inst == null:
		return
	var inner := inst.get_node_or_null("World/InteriorCamp") as Node3D
	assert_true(inner != null, "Falta World/InteriorCamp")
	if inner == null:
		return
	for prefix in ["TaulaDroga", "AlambíDroga", "CaixaDroga", "Tugurio", "ClosDeBaralles",
			"RellotgeDeTrofeus", "GabiaPresos", "MuntFerralla", "FogueraCentral",
			"TendaOest", "TendaEst", "TendaSaquejadors", "TarimaLider"]:
		var found: Array[Node3D] = []
		_collect_wrappers(inner, prefix, found)
		var plain := inner.find_child(prefix, true, false)
		assert_true(not found.is_empty() or plain != null, "Falta '%s' a l'interior del camp" % prefix)
	# Quatre punts de violència narrativa: clos, trofeus, gàbia i foguera amb llum pròpia.
	var lights := 0
	var all: Array[Node] = []
	_collect_nodes(inner, all)
	for n in all:
		if n is OmniLight3D:
			lights += 1
	assert_true(lights >= 6, "L'interior ha de tenir llums pròpies (foguera, torxes, droga, clos): %d" % lights)
	var green_found := false
	var blood_found := false
	var fire_found := false
	for n in all:
		if n is OmniLight3D:
			var c := (n as OmniLight3D).light_color
			if c.g > c.r * 1.3 and c.g > c.b * 1.3:
				green_found = true
			if c.r > 0.8 and c.g < 0.35:
				blood_found = true
		if n is GPUParticles3D:
			var nm := String((n as Node).name)
			if nm == "Fum":
				fire_found = true
	assert_true(green_found, "El tugurio ha de tenir la llum verda de la droga")
	assert_true(blood_found, "El clos ha de tenir el fanal vermell")
	assert_true(fire_found, "La foguera i les torxes han de tenir fum i brases")
	# El clos té una obertura oest per entrar-hi.
	var colliders := 0
	for n in all:
		if n is StaticBody3D and String(n.name).begins_with("ColisioClos"):
			colliders += 1
	assert_eq(colliders, CampInteriorScript.PIT_SEGMENTS - 1, "El clos ha de tenir una obertura per entrar-hi")


func test_drug_shells_are_scattered_on_the_ground() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var inst := _load_scene(tree)
	if inst == null:
		return
	var dresser := inst.get_node_or_null("World/BruticiaIDroga") as Node3D
	assert_true(dresser != null, "Falta el node de brutícia i droga")
	if dresser == null:
		return
	var scatters: Array[Node3D] = []
	_collect_wrappers(dresser, "Cascares", scatters)
	assert_true(scatters.size() >= 13, "Hi ha d'haver prou escampalls de càscares (%d)" % scatters.size())
	var lab_yaw := float(CampInteriorScript.DRUG_SHACK_YAW)
	var lab_cos := cos(deg_to_rad(lab_yaw))
	var lab_sin := sin(deg_to_rad(lab_yaw))
	var shack: Vector3 = CampInteriorScript.DRUG_SHACK_POS
	var lab_count := 0
	for s in scatters:
		var gy: float = CampTerrainScript.height(s.position.x, s.position.z)
		assert_true(s.position.y >= gy + 0.01 and s.position.y <= gy + 0.06,
			"Les càscares de %s han de ser a terra (y=%.3f, terra=%.3f)" % [s.name, s.position.y, gy])
		var mesh_nodes: Array[MeshInstance3D] = []
		_collect_meshes(s, mesh_nodes)
		assert_eq(mesh_nodes.size(), 1, "%s ha de ser un CV_DrugScatter" % s.name)
		if mesh_nodes.is_empty():
			continue
		var mat_names := []
		for k in range(mesh_nodes[0].mesh.get_surface_count()):
			var sm := mesh_nodes[0].get_surface_override_material(k)
			if sm == null:
				sm = mesh_nodes[0].mesh.surface_get_material(k)
			if sm != null:
				mat_names.append(String(sm.resource_name))
		assert_true("MAT_DrugGlass" in mat_names or "MAT_DrugResidue" in mat_names,
			"%s ha de portar vidre o residu de droga" % s.name)
		var dx := s.position.x - shack.x
		var dz := s.position.z - shack.z
		var local_x := dx * lab_cos - dz * lab_sin
		var local_z := dx * lab_sin + dz * lab_cos
		if local_z > 2.0 and absf(local_x) < 6.0:
			lab_count += 1
			# No pot quedar dins l'AABB de la taula (1,2, 4,5) ni de l'alambí.
			var in_table := absf(local_x - CampInteriorScript.DRUG_TABLE_LOCAL.x) < 1.2 \
				and absf(local_z - CampInteriorScript.DRUG_TABLE_LOCAL.z) < 0.66
			assert_false(in_table, "%s no pot quedar dins la taula del laboratori" % s.name)
	assert_true(lab_count >= 6, "Hi ha d'haver càscares al voltant del tugurio (%d)" % lab_count)
	# Les taques de sang, oli i humitat són al món.
	var decals := 0
	var all: Array[Node] = []
	_collect_nodes(dresser, all)
	for n in all:
		if n is Decal:
			decals += 1
	assert_true(decals >= 7, "Hi ha d'haver prou decals de brutícia (%d)" % decals)
	# Cap diàleg nou creat per al camp.
	for role in ["vandalo_guarda", "vandalo_lider", "vandalo_bruto", "vandalo_quimic"]:
		assert_false(FileAccess.file_exists("res://dialogues/%s.json" % role),
			"Encara no hi ha d'haver diàleg per a %s" % role)


# ============================================================================
#  Teles amb vent, calaveres noves i foc animat
# ============================================================================

func _mesh_material_names(mesh: Mesh) -> Array[String]:
	var out: Array[String] = []
	for s in range(mesh.get_surface_count()):
		var mat := mesh.surface_get_material(s)
		if mat != null:
			out.append(String(mat.resource_name))
	return out


func test_tents_have_no_protruding_red_cloth_and_skulls_are_refined() -> void:
	# Les dues tendes pròpies ja no porten draps vermells ni res que surti
	# del perfil de la coberta.
	var tent := (load(CampAssets.path_for("tent")) as PackedScene).instantiate() as Node3D
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(tent, meshes)
	assert_eq(meshes.size(), 1, "La tenda ha de ser una sola malla")
	if not meshes.is_empty():
		var names := _mesh_material_names(meshes[0].mesh)
		for forbidden in ["MAT_CampClothRed", "MAT_CampClothDark", "MAT_VandalPaint",
				"MAT_VandalRed", "MAT_TarpRed"]:
			assert_false(names.has(forbidden),
				"La tenda no pot portar tela vermella ni pintura vermella (%s)" % forbidden)
		for expected in ["MAT_CampTarp", "MAT_CampTarpPatch", "MAT_CampTarpDark", "MAT_CampWood"]:
			assert_true(names.has(expected), "La tenda ha de fer servir '%s'" % expected)
		var box := meshes[0].mesh.get_aabb()
		assert_true(box.size.x <= 6.6 and box.size.z <= 5.4,
			"La tenda no pot tenir draps que sobresurtin del perfil (%.2f x %.2f)" % [box.size.x, box.size.z])
	tent.free()
	# Calaveres redesnyades: os amb textura porosa propia, no el guix llis antic.
	var bone_def: Dictionary = HeroMaterialLibrary.DEFS["MAT_VandalBone"]
	assert_contains(String(bone_def.get("folder", "")), "plaster007", "L'os ha de fer servir el set brut i clivellat plaster007")
	var bone_mat := HeroMaterialLibrary.get_material("MAT_VandalBone") as ShaderMaterial
	assert_true(bone_mat != null and float(bone_mat.get_shader_parameter("uv_scale")) >= 1.5,
		"L'os ha de tenir gra fi i porus de prop")
	var pike := (load(CampAssets.path_for("skull_pike")) as PackedScene).instantiate() as Node3D
	var pike_meshes: Array[MeshInstance3D] = []
	_collect_meshes(pike, pike_meshes)
	assert_true(not pike_meshes.is_empty(), "L'estaca amb calavera ha de tenir malla")
	if not pike_meshes.is_empty():
		var box := pike_meshes[0].mesh.get_aabb()
		# La calavera nova és més anatòmica i no engreixada: l'estaca fa < 0,95 m de fons.
		assert_true(box.size.z <= 1.0 and box.size.x <= 0.95,
			"La calavera de l'estaca ha de tenir proporcions de crani humà (%.2f x %.2f)" % [box.size.x, box.size.z])
	pike.free()
	# La caixa de xapa ondulada i la fusta tenen textures més fines.
	var corr_def: Dictionary = HeroMaterialLibrary.DEFS["MAT_ScrapCorrugated"]
	assert_true(float(corr_def.get("uv_scale", 0.0)) >= 1.0 and float(corr_def.get("normal", 0.0)) >= 1.5,
		"La xapa ondulada ha de mostrar les ondulacions i el rovell de prop")
	var wood_def: Dictionary = HeroMaterialLibrary.DEFS["MAT_CampWood"]
	assert_true(float(wood_def.get("uv_scale", 0.0)) >= 0.8 and float(wood_def.get("normal", 0.0)) >= 1.2,
		"La fusta del camp ha de tenir gra visible")


func test_gritty_skulls_walls_cage_cloths_and_gate_mesh() -> void:
	var src := _read_text("res://assets/models/furniture_source/furn_camp.py")
	# Troncs amb escorça, draps amb corda, xapa ondulada i pedres de debò.
	for expected in ["def log(", "def rag(", "def tin(", "def rock(", "def tyre(", "def lash("]:
		assert_contains(src, expected, "El generador del camp ha de tenir '%s'" % expected)
	# Calaveres: os sense el material antic i dents pr?pies.
	var pike := (load(CampAssets.path_for("skull_pike")) as PackedScene).instantiate() as Node3D
	var pike_meshes: Array[MeshInstance3D] = []
	_collect_meshes(pike, pike_meshes)
	assert_true(not pike_meshes.is_empty(), "L'estaca ha de tenir malla")
	if not pike_meshes.is_empty():
		var names := _mesh_material_names(pike_meshes[0].mesh)
		for expected in ["MAT_VandalBone", "MAT_VandalTeeth", "MAT_CampBark", "MAT_CampIron",
				"MAT_CampClothRed", "MAT_CampClothDark"]:
			assert_true(names.has(expected), "L'estaca ha de fer servir '%s'" % expected)
	pike.free()
	# Palissada: troncs d'escor?a i xapes ondulades amb draps subdividits.
	var wall := (load(CampAssets.path_for("palisade_wall")) as PackedScene).instantiate() as Node3D
	var wall_meshes: Array[MeshInstance3D] = []
	_collect_meshes(wall, wall_meshes)
	assert_true(not wall_meshes.is_empty(), "La palissada ha de tenir malla")
	if not wall_meshes.is_empty():
		var wnames := _mesh_material_names(wall_meshes[0].mesh)
		for expected in ["MAT_CampBark", "MAT_CampWood", "MAT_CampClothRed", "MAT_CampClothDark",
				"MAT_MooringRope", "MAT_CampIron"]:
			assert_true(wnames.has(expected), "La palissada ha de fer servir '%s'" % expected)
		var cloth_verts := 0
		var mesh := wall_meshes[0].mesh
		for surf in range(mesh.get_surface_count()):
			var mat := mesh.surface_get_material(surf)
			if mat != null and String(mat.resource_name) == "MAT_CampClothRed":
				cloth_verts += (mesh.surface_get_arrays(surf)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		assert_true(cloth_verts >= 120,
			"Els draps vermells han de ser malles subdividides amb plecs i m?niga (%d v?rtexs)" % cloth_verts)
		assert_true(_tris(mesh) >= 6000, "La palissada ha de ser prou rica en geometria (%d tris)" % _tris(mesh))
	wall.free()
	# G?bia: ferro forjat propi, esquelet amb os i dents, i malla rica.
	var cage := (load(CampAssets.path_for("hanging_cage")) as PackedScene).instantiate() as Node3D
	var cage_meshes: Array[MeshInstance3D] = []
	_collect_meshes(cage, cage_meshes)
	assert_true(not cage_meshes.is_empty(), "La g?bia ha de tenir malla")
	if not cage_meshes.is_empty():
		var cnames := _mesh_material_names(cage_meshes[0].mesh)
		for expected in ["MAT_CampIron", "MAT_VandalBone", "MAT_VandalTeeth",
				"MAT_CampClothRed", "MAT_CampClothDark", "MAT_CampBark"]:
			assert_true(cnames.has(expected), "La g?bia ha de fer servir '%s'" % expected)
		assert_true(_tris(cage_meshes[0].mesh) >= 15000,
			"La g?bia ha de tenir barrots, c?rcols, esquelet i cadenes reals (%d tris)" % _tris(cage_meshes[0].mesh))
	cage.free()
	# Trofeus: banyes de material propi i estendards amb corda.
	var rack := (load(CampAssets.path_for("trophy_rack")) as PackedScene).instantiate() as Node3D
	var rack_meshes: Array[MeshInstance3D] = []
	_collect_meshes(rack, rack_meshes)
	assert_true(not rack_meshes.is_empty(), "El rellotge de trofeus ha de tenir malla")
	if not rack_meshes.is_empty():
		var rnames := _mesh_material_names(rack_meshes[0].mesh)
		for expected in ["MAT_CampHorn", "MAT_CampClothRed", "MAT_CampClothDark", "MAT_CampIron"]:
			assert_true(rnames.has(expected), "Els trofeus han de fer servir '%s'" % expected)
	rack.free()
	# Porta: taulons i xapes ondulades amb color de v?rtex (no caixes llises).
	assert_true(ResourceLoader.exists(CAMP_GATE_MESH), "Falta el m?dul de malles de la porta")
	var gate_src := _read_text(CAMP_GATE)
	for expected in ["CampGateMesh.plank_mesh", "CampGateMesh.corrugated_patch_mesh",
			"CampGateMesh.vertex_colored", "MAT_CampBark", "MAT_CampIron"]:
		assert_contains(gate_src, expected, "La porta ha de fer servir '%s'" % expected)
	var plank := CampGateMesh.plank_mesh(0.4, 2.8, 0.13, 7)
	assert_true(plank != null and plank.get_surface_count() == 1, "El taul? ha de generar una malla")
	var parr := plank.surface_get_arrays(0)
	assert_true(parr[Mesh.ARRAY_VERTEX] != null and (parr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() > 30,
		"El taul? ha de ser una malla deformada i no un cub")
	assert_true(parr[Mesh.ARRAY_COLOR] != null and (parr[Mesh.ARRAY_COLOR] as PackedColorArray).size() > 0,
		"El taul? ha de portar color de v?rtex per al desgast PBR")
	var patch := CampGateMesh.corrugated_patch_mesh(1.2, 0.8, 9, 3)
	assert_true(patch != null and _tris(patch) >= 150, "La xapa de la porta ha de tenir ones reals")


func test_cloth_sways_in_the_wind() -> void:
	var shader_text := _read_text("res://shaders/hero_pbr_body.gdshaderinc")
	assert_contains(shader_text, "sway_mode == 3", "El shader ha de tenir un mode d'oneig per a les teles del camp")
	assert_contains(shader_text, "camp_wp", "L'oneig de les teles ha de dependre de la posició de món (lots fusionats)")
	assert_contains(shader_text, "float camp_ph = camp_wp.x * 0.55 + camp_wp.z * 0.47 + camp_wp.y * 0.38;",
		"El camp d'oneig del mode 3 no pot dependre de l'origen del lot (els pegats es desfarien de la lona)")
	assert_contains(shader_text, "VERTEX.y += lift * sway_strength * 0.35 * weight",
		"Les teles han de pujar i baixar suaument amb el vent")
	var assets_src := _read_text(CAMP_ASSETS)
	for expected in ["SWAY_CLOTH", "sway_mode", "sway_strength", "duplicate() as ShaderMaterial"]:
		assert_contains(assets_src, expected, "CampAssets ha de configurar l'oneig de les teles (%s)" % expected)
	var tarp := CampAssets.material_for("MAT_CampTarp") as ShaderMaterial
	assert_true(tarp != null, "MAT_CampTarp ha de ser un shader amb vent")
	if tarp != null:
		assert_eq(int(tarp.get_shader_parameter("sway_mode")), 3, "La lona de la tenda ha d'onejar en mode 3")
		assert_true(float(tarp.get_shader_parameter("sway_strength")) >= 0.05,
			"L'oneig ha de ser prou visible")
		assert_true(float(tarp.get_shader_parameter("sway_speed")) > 1.0, "L'oneig ha de ser viu")
	assert_true(CampAssets.material_for("MAT_CampTarp") == tarp, "El material d'oneig ha de ser compartit (cau)")
	# Totes les teles del camp (lona, pegats i tons foscos) comparteixen la
	# mateixa amplitud i velocitat perquè les capes superposades no se separin.
	var cloth_strength := -1.0
	var cloth_speed := -1.0
	for cloth_name in CampAssets.SWAY_CLOTH.keys():
		var cm := CampAssets.material_for(String(cloth_name)) as ShaderMaterial
		assert_true(cm != null, "%s ha de tenir material d'oneig" % cloth_name)
		if cm == null:
			continue
		var cs := float(cm.get_shader_parameter("sway_strength"))
		var cv := float(cm.get_shader_parameter("sway_speed"))
		if cloth_strength < 0.0:
			cloth_strength = cs
			cloth_speed = cv
		assert_true(absf(cs - cloth_strength) < 1e-5 and absf(cv - cloth_speed) < 1e-5,
			"%s ha de compartir amplitud i velocitat amb la resta de teles" % cloth_name)
	var wood := CampAssets.material_for("MAT_CampWood") as ShaderMaterial
	var wood_mode = wood.get_shader_parameter("sway_mode") if wood != null else null
	assert_true(wood != null and (wood_mode == null or int(wood_mode) == 0),
		"La fusta no ha d'onejar com la roba")
	assert_true(wood != tarp, "Fusta i tela han de tenir materials diferents")
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var inst := _load_scene(tree)
	if inst == null:
		return
	# A l'escena, les teles de les tendes ja porten l'override amb sway_mode 3.
	var cloth_surfaces := 0
	var all: Array[Node] = []
	_collect_nodes(inst, all)
	for n in all:
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			var mi := n as MeshInstance3D
			var mesh := mi.mesh
			for s in range(mesh.get_surface_count()):
				var sm := mi.get_surface_override_material(s) as ShaderMaterial
				if sm != null and ("CampTarp" in String(sm.resource_name) or "CampCloth" in String(sm.resource_name)):
					if int(sm.get_shader_parameter("sway_mode")) == 3:
						cloth_surfaces += 1
	assert_true(cloth_surfaces >= 6, "Les teles del camp han de portar l'oneig aplicat (%d superfícies)" % cloth_surfaces)


func test_fire_flames_are_animated() -> void:
	var shader_text := _read_text(FLAME_SHADER)
	for expected in ["TIME", "INV_VIEW_MATRIX", "fbm", "ALPHA", "blend_premul_alpha", "instance uniform float seed", "discard", "flicker * ALPHA"]:
		assert_contains(shader_text, expected, "El shader de flama ha de tenir '%s'" % expected)
	var flame_src := _read_text(FLAME)
	for expected in ["camp_flame.gdshader", "set_instance_shader_parameter", "material_override"]:
		assert_contains(flame_src, expected, "camp_flame.gd ha de tenir '%s'" % expected)
	var fire_src := _read_text(FIRE)
	for expected in ["CAMP_FLAME", "func add_flame", "Llagmes", "camp_flame"]:
		assert_contains(fire_src, expected, "camp_fire.gd ha de tenir '%s'" % expected)
	# Les flames ja no són geometria estàtica dins els GLB: es generen animades.
	for alias in ["fire_pit", "torch_post"]:
		var ps := load(CampAssets.path_for(alias)) as PackedScene
		assert_true(ps != null, "Falta el model %s" % alias)
		if ps == null:
			continue
		var a := ps.instantiate() as Node3D
		var meshes: Array[MeshInstance3D] = []
		_collect_meshes(a, meshes)
		if not meshes.is_empty():
			assert_false(_mesh_material_names(meshes[0].mesh).has("MAT_CampfireFlame"),
				"%s no pot portar flames estàtiques al GLB" % alias)
		a.free()
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var inst := _load_scene(tree)
	if inst == null:
		return
	var central := inst.get_node_or_null("World/InteriorCamp/FlamaFogueraCentral") as Node3D
	assert_true(central != null, "Falta la flama animada de la foguera central")
	if central != null:
		var script := central.get_script() as Script
		assert_true(script != null and String(script.resource_path).ends_with("camp_flame.gd"),
			"La flama central ha de dur camp_flame.gd")
		var foc := central.get_node_or_null("Foc") as MeshInstance3D
		assert_true(foc != null and foc.material_override is ShaderMaterial, "La flama ha de dur el shader de foc")
	var flames := inst.find_children("Flama*", "Node3D", true, false)
	assert_true(flames.size() >= 8, "Hi ha d'haver flames animades a la foguera, el líder i les torxes (%d)" % flames.size())
	var particles: Array[Node] = []
	_collect_nodes(inst, particles)
	var live_tongues := 0
	for n in particles:
		if n is GPUParticles3D and String(n.name).begins_with("Llagmes"):
			live_tongues += 1
	assert_true(live_tongues >= 6, "Les fogueres i torxes han de tenir partícules de flama viva (%d)" % live_tongues)


# ============================================================================
#  Els quatre vàndalos
# ============================================================================

func test_exactly_four_vandals_with_zero_dialogues() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var inst := _load_scene(tree)
	if inst == null:
		return
	var spawner := inst.get_node_or_null("VandalSpawner") as Node3D
	assert_true(spawner != null, "Falta el node VandalSpawner")
	if spawner == null:
		return
	assert_eq(int(spawner.call("spawned_count")), 4, "Hi ha d'haver exactament 4 vàndalos vius")
	var group := tree.get_nodes_in_group("vandals")
	assert_eq(group.size(), 4, "El grup 'vandals' ha de tenir 4 NPCs")
	var all: Array[Node] = []
	_collect_nodes(inst, all)
	var enemies := 0
	var npcs: Array[NPC] = []
	for n in all:
		if n is Enemy:
			enemies += 1
		if n is NPC and n.is_in_group("vandals"):
			npcs.append(n as NPC)
	assert_eq(enemies, 0, "El camp no ha de tenir enemics: només els 4 vàndalos vius")
	assert_eq(npcs.size(), 4, "El camp ha de tenir 4 NPCs vàndals")
	var roles := {}
	var guards := 0
	var leaders := 0
	var names := {}
	for npc in npcs:
		var expected_dialogue := &""
		if String(npc.model_id) == "vandalo_guarda":
			expected_dialogue = &"vandal_guarda"
		elif String(npc.model_id) == "vandalo_lider":
			expected_dialogue = &"vandal_lider"
		assert_eq(npc.dialogue_id, expected_dialogue,
			"%s ha de tenir el diàleg de Successió corresponent" % npc.name)
		assert_eq(npc.faction, &"vandalo", "%s ha de pertànyer a la facció vandalo" % npc.name)
		assert_true(npc.faction_guard, "%s s'ha de defensar si l'ataquen" % npc.name)
		assert_false(npc.sleeps_at_night, "%s no ha de desaparèixer de nit" % npc.name)
		assert_true(npc.patrol_route.is_empty(), "%s ha de romandre al seu lloc" % npc.name)
		assert_false(npc.display_name.is_empty(), "El rol ha de tenir un nom provisional")
		names[npc.display_name] = true
		var role := String(npc.model_id)
		assert_true(NPC.MODELS.has(role), "Falta el model '%s' a NPC.MODELS" % role)
		assert_true(CharacterStyleLibrary.ROLE_PROFILES.has(role),
			"Falta el perfil d'aspecte '%s' a CharacterStyleLibrary" % role)
		assert_true(ClothingLibrary.ROLE_OUTFITS.has(role),
			"Falta el conjunt de roba '%s' a ClothingLibrary" % role)
		var profile := CharacterStyleLibrary.profile_for(role, "camp_vandals", false)
		assert_eq(String(profile.get("gender", "")), "home", "%s ha de tenir gènere propi" % role)
		assert_true(ClothingLibrary.ITEMS.has(profile.get("top", &"")), "%s: peça de dalt invàlida" % role)
		assert_true(ClothingLibrary.ITEMS.has(profile.get("bottom", &"")), "%s: peça de baix invàlida" % role)
		if expected_dialogue != &"":
			assert_true(ResourceLoader.exists("res://dialogues/%s.json" % expected_dialogue),
				"Falta el diàleg de %s" % role)
		else:
			assert_true(not ResourceLoader.exists("res://dialogues/%s.json" % role),
				"No ha d'existir encara el diàleg de %s" % role)
		var prompt := npc.get("_prompt") as Label3D
		assert_true(prompt != null and not prompt.visible,
			"%s no ha de mostrar el prompt de parlar fins que el jugador s'hi acosti" % npc.name)
		roles[role] = true
		if bool(npc.get_meta(&"tower_guard", false)):
			guards += 1
			# El vigilant és dalt la plataforma de la torre (≈4,58 m sobre el terra).
			var rel := npc.position.y - CampTerrainScript.height(npc.position.x, npc.position.z)
			assert_true(absf(rel - CampPerimeterScript.TOWER_PLATFORM_Y) < 0.12,
				"El vigilant ha de ser a la plataforma de la torre (alçada relativa %.2f)" % rel)
			assert_true(Vector2(npc.position.x, npc.position.z).distance_to(
				CampPerimeterScript.TOWER_GUARD_XZ) < 0.3,
				"El vigilant ha de ser dins la torre")
			assert_true(absf(npc.rotation.y - PI) < 0.15, "El vigilant ha de mirar cap al sud (l'arribada)")
			assert_true(prompt != null and not prompt.visible,
				"El vigilant no ha de mostrar el prompt fins que el jugador sigui a prop")
		if bool(npc.get_meta(&"leader", false)):
			leaders += 1
			var rel := npc.position.y - CampTerrainScript.height(npc.position.x, npc.position.z)
			assert_true(absf(rel - CampInteriorScript.LEADER_PLATFORM_HEIGHT) < 0.12,
				"El líder ha de ser sobre la tarima")
			assert_true(Vector2(npc.position.x, npc.position.z).distance_to(
				Vector2(CampInteriorScript.LEADER_PLATFORM_POS.x, CampInteriorScript.LEADER_PLATFORM_POS.z)) < 1.8,
				"El líder ha de ser al tron")
	assert_eq(guards, 1, "Hi ha d'haver exactament un vigilant a la torre")
	assert_eq(leaders, 1, "Hi ha d'haver exactament un líder")
	assert_eq(roles.size(), 4, "Els quatre vàndalos han de tenir perfils diferents")
	assert_eq(names.size(), 4, "Els quatre vàndalos han de tenir noms provisionals diferents")
	assert_true(roles.has("vandalo_guarda") and roles.has("vandalo_lider")
		and roles.has("vandalo_bruto") and roles.has("vandalo_quimic"),
		"Els rols han de ser vigilant, líder, brètol i químic")


# ============================================================================
#  Transicions, mapa, zona i portal de ponent d'El Raso
# ============================================================================

func test_transitions_are_declared_both_ways_and_map_matches() -> void:
	assert_eq(SceneTransitionsScript.scene_path("camp_vandals"), SCENE,
		"Falta l'escena del camp a SceneTransitions")
	var inside := SceneTransitionsScript.arrival(&"camp_vandals_from_raso")
	assert_false(inside.is_empty(), "Falta l'arribada al camp des d'El Raso")
	assert_eq(String(inside.get("scene", "")), "camp_vandals", "L'arribada ha d'anar al camp")
	var p: Vector3 = inside.get("position", Vector3.ZERO)
	assert_true(absf(p.x - CampTerrainScript.PATH_POINTS[1].x) < 1.2 and p.z > 49.0 and p.z < 53.0,
		"El jugador ha d'aparèixer al sud del camí del bosc (%.1f, %.1f)" % [p.x, p.z])
	assert_true(absf(float(inside.get("yaw", 1.0))) < 0.05, "Ha de mirar cap al camp (nord)")
	var outside := SceneTransitionsScript.arrival(&"raso_from_camp_vandals")
	assert_false(outside.is_empty(), "Falta la tornada a El Raso")
	assert_eq(String(outside.get("scene", "")), "raso", "La tornada ha d'anar a El Raso")
	var r: Vector3 = outside.get("position", Vector3.ZERO)
	assert_true(r.x < -74.0 and r.x > -80.0, "La tornada ha de quedar darrere del portal de ponent")
	assert_true(absf(r.z - 64.5) < 0.8, "La tornada ha de ser a l'altura del camí de ponent")
	assert_true(absf(float(outside.get("yaw", 0.0)) + PI * 0.5) < 0.05,
		"En tornar, el jugador ha de mirar cap a l'est (cap al poble)")
	var link_found := false
	for link in SceneTransitionsScript.PORTAL_LINKS:
		if String(link.get("id", "")) == "raso_camp_vandals":
			link_found = true
			assert_eq(String((link["a"] as Dictionary).get("map", "")), "raso", "El portal ha de sortir d'El Raso")
			assert_eq(String((link["b"] as Dictionary).get("map", "")), "camp_vandals",
				"El portal ha d'arribar al camp")
			assert_true(float((link["a"] as Dictionary).get("x", 0.0)) < -75.0,
				"El portal de ponent ha de ser a l'oest d'El Raso")
	assert_true(link_found, "Falta l'enllaç raso_camp_vandals a PORTAL_LINKS")

	# Mapa del camp.
	assert_eq(MapScreen.map_id_for_scene(SCENE), "camp_vandals", "El mapa ha de reconèixer l'escena del camp")
	assert_eq(MapScreen.floor_names_for_map("camp_vandals").size(), 1, "El camp ha de ser d'una sola planta")
	var bounds := MapScreen.bounds_for_map("camp_vandals")
	assert_eq(float(bounds.x0), -44.0, "Límit oest del mapa del camp")
	assert_eq(float(bounds.x1), 44.0, "Límit est del mapa del camp")
	assert_eq(float(bounds.z0), -55.0, "Límit nord del mapa del camp")
	assert_eq(float(bounds.z1), 56.0, "Límit sud del mapa del camp")
	var names: Array = []
	for room in MapScreen.rooms_in_map("camp_vandals"):
		names.append(String(room.name))
		var bx0 := float(room.get("x0", 0.0))
		var bx1 := float(room.get("x1", 0.0))
		var bz0 := float(room.get("z0", 0.0))
		var bz1 := float(room.get("z1", 0.0))
		assert_true(bx0 >= float(bounds.x0) and bx1 <= float(bounds.x1)
			and bz0 >= float(bounds.z0) and bz1 <= float(bounds.z1),
			"La zona '%s' ha de quedar dins els límits del mapa" % room.get("name", "?"))
	for expected in ["Camp dels Vàndalos", "Camí del bosc", "Torre de guaita",
			"Tugurio de la droga", "Clos de baralles", "Tron del líder"]:
		assert_true(names.has(expected), "Falta la zona '%s' al mapa del camp" % expected)

	# El mapa d'El Raso inclou el camí i el portal de ponent.
	var raso_names: Array = []
	for room in MapScreen.rooms_in_map("raso"):
		raso_names.append(String(room.name))
	assert_true(raso_names.has("Camí del camp"), "El mapa d'El Raso ha de mostrar el camí del camp")
	var raso_bounds := MapScreen.bounds_for_map("raso")
	assert_true(float(raso_bounds.x0) <= -84.0, "El mapa d'El Raso ha d'arribar fins al portal de ponent")

	# Les etiquetes del mapa del camp no es poden solapar.
	var canvas := MapScreen.MapCanvas.new()
	Engine.get_main_loop().root.add_child(canvas)
	track(canvas)
	var view := Vector2(680, 430)
	canvas.size = view
	canvas.set_bounds(MapScreen.bounds_for_map("camp_vandals"))
	canvas.rooms = MapScreen.rooms_for_map("camp_vandals", 0)
	canvas.floor = 0
	canvas.has_player = false
	var layouts := canvas.label_layouts(view, 1.0)
	assert_true(layouts.size() >= 3, "El mapa del camp ha de mostrar les etiquetes principals")
	for i in range(layouts.size()):
		for j in range(i + 1, layouts.size()):
			var a: Rect2 = layouts[i]["rect"]
			var b: Rect2 = layouts[j]["rect"]
			assert_false(a.intersects(b),
				"Les etiquetes '%s' i '%s' no es poden solapar" % [
					String(layouts[i]["text"]), String(layouts[j]["text"])])


func test_raso_west_portal_and_forest_corridor_connect_to_camp() -> void:
	var raso := _read_text(RASO_WORLD)
	assert_contains(raso, "raso_vandal_gate.gd", "El portal de ponent ha de viure al seu mòdul")
	assert_contains(raso, "VANDAL_GATE_SCRIPT.new(self).build()",
		"El món d'El Raso ha de muntar el portal del camp")
	var gate := _read_text(RASO_GATE)
	for expected in ["scene_exit_trigger.gd", "SceneTransitionsScript.scene_path(\"camp_vandals\")",
			"&\"camp_vandals_from_raso\"", "_add_ribbon", "_add_ruts"]:
		assert_contains(gate, expected, "Falta '%s' al portal de ponent" % expected)
	assert_false(gate.contains("Door"), "El portal de ponent no ha de tenir cap porta accionable")
	assert_false(gate.contains("Label3D"), "El portal de ponent no ha de portar cap rètol")
	var gate_consts := _consts(RASO_GATE)
	var trigger_x := float(gate_consts.get("TRIGGER_X", 0.0))
	assert_true(trigger_x > -82.0, "El trigger ha de quedar dins el límit invisible d'El Raso")
	var pts: Array = gate_consts.get("PATH_POINTS", [])
	assert_true(pts.size() >= 5, "El camí de terra de ponent ha de tenir prou punts")
	if pts.size() >= 2:
		var first: Vector2 = pts[0]
		var last: Vector2 = pts[pts.size() - 1]
		assert_true(first.x > -20.0 and first.y > 64.0, "El camí ha de néixer vora l'esplanada")
		assert_true(last.x <= trigger_x, "El camí ha d'arribar més enllà del trigger")

	var forest_consts := _consts(RASO_FOREST)
	assert_true(absf(float(forest_consts.get("VANDAL_GATE_Z", 0.0)) - 64.5) < 0.6,
		"El passadís del bosc ha de coincidir amb el camí de ponent")
	assert_true(float(forest_consts.get("VANDAL_GATE_CLEAR", 0.0)) >= 6.0,
		"El passadís del bosc ha de ser prou ample per al camí")
	var rf = load(RASO_FOREST).new(null)
	assert_true(rf._gate_clear(-90.0, 64.5), "El bosc ha de deixar lliure el passadís de ponent")
	assert_true(rf._gate_clear(-105.0, 69.0), "El passadís ha de continuar fins a la boira")
	assert_false(rf._gate_clear(-90.0, 45.0), "Fora del passadís de ponent el bosc ha de ser ple")
	assert_true(rf._gate_clear(90.0, -31.0), "El passadís de la platja ha de continuar funcionant")
	assert_true(rf._gate_clear(130.0, -31.0),
		"El passadís del camí de la platja ha d'arribar fins a la boira")
	assert_false(rf._gate_clear(130.0, -45.0),
		"Fora del passadís del camí de la platja el bosc ha de ser ple")
	assert_contains(_read_text(RASO_FOREST), "func forest_lod_meshes", "RasoForest ha d'exposar els LODs")
	assert_contains(gate, "palisade_post", "La porta de ponent ha de reutilitzar els pals del camp")
	assert_contains(gate, "skull_pike", "La porta de ponent ha de conservar les estanques amb calavera")
	# El camí de ponent d'El Raso ja no porta les torxes amb calavera ni flames.
	assert_false(gate.contains("torch_post"), "El portal de ponent no pot tenir torxes torch_post")
	assert_false(gate.contains("add_flame"), "El portal de ponent no pot tenir flames")
	assert_false(gate.contains("CAMP_FIRE"), "El portal de ponent no ha de fer servir camp_fire.gd")
	assert_false(gate.contains("TORCHES"), "El portal de ponent no ha de definir torxes")


func test_zone_registries_include_camp_vandals() -> void:
	assert_true(ZonePalette.ZONES.has("camp_vandals"), "ZonePalette ha de tenir la zona camp_vandals")
	assert_eq(ZonePalette.normalize_zone("camp"), "camp_vandals", "L'àlies 'camp' ha d'apuntar al camp")
	var pal := ZonePalette.palette("camp_vandals")
	assert_eq(pal.size(), 6, "La paleta del camp ha de tenir 6 colors")
	assert_true((pal["accent"] as Color).r > (pal["accent"] as Color).g,
		"L'accent del camp ha de ser vermell sang")
	assert_eq(ZonePalette.zone_names().size(), 44, "Hi ha d'haver 44 paletes de zona")
	var decal_script = load("res://scripts/decal_pass.gd")
	var decal_cfg: Dictionary = decal_script.get("ZONE_CONFIG") if decal_script != null else {}
	assert_true(decal_cfg.has("camp_vandals"), "DecalPass.ZONE_CONFIG ha de tenir camp_vandals")
	if decal_cfg.has("camp_vandals"):
		assert_true(bool((decal_cfg["camp_vandals"] as Dictionary).get("exterior", false)),
			"El camp és exterior")
		assert_gt(((decal_cfg["camp_vandals"] as Dictionary).get("floor_rects", []) as Array).size(), 0,
			"El camp ha de tenir floor_rects per als decals")
		assert_gt(int((decal_cfg["camp_vandals"] as Dictionary).get("floors", 0)), 3,
			"El camp ha de repartir prou decals")
	assert_eq(DecalPass.rooms_for("camp_vandals"), MapScreen.rooms_in_map("camp_vandals"),
		"Els decals del camp han de sortir del registre del mapa")
	var dressing_script = load("res://scripts/hero_dressing.gd")
	var dressing_cfg: Dictionary = dressing_script.get("ZONE_CONFIG") if dressing_script != null else {}
	assert_true(dressing_cfg.has("camp_vandals"), "HeroDressing.ZONE_CONFIG ha de tenir camp_vandals")
	if dressing_cfg.has("camp_vandals"):
		assert_true(bool((dressing_cfg["camp_vandals"] as Dictionary).get("exterior", false)),
			"El farciment del camp és exterior")
		assert_eq(int((dressing_cfg["camp_vandals"] as Dictionary).get("tarps", -1)), 0,
			"El camp no ha de rebre teles clares del farciment genèric")
	var ambient_script = load("res://scripts/ambient_life.gd")
	var ambient_cfg: Dictionary = ambient_script.get("ZONE_CONFIG") if ambient_script != null else {}
	assert_true(ambient_cfg.has("camp_vandals"), "AmbientLife.ZONE_CONFIG ha de tenir camp_vandals")
	if ambient_cfg.has("camp_vandals"):
		var acfg: Dictionary = ambient_cfg["camp_vandals"]
		assert_true(bool(acfg.get("exterior", false)), "L'ambient del camp és exterior")
		assert_gt((acfg.get("dust_centers", []) as Array).size(), 0, "El camp ha de tenir pols suspès")
		var has_fire_audio := false
		for entry in acfg.get("audio_focus", []):
			if String((entry as Array)[0]) == "fire":
				has_fire_audio = true
		assert_true(has_fire_audio, "El camp ha de tenir el crepitar del foc com a àudio posicional")
	assert_eq(FootstepAudio.surface_for_scene(SCENE), &"sand",
		"Els passos del camí de terra han de sonar com a sorra")
	assert_true(FileAccess.file_exists("res://assets/models/furniture_source/furn_camp_life.py"),
		"Ha d'existir el generador de Blender del kit del camp")
	assert_true(FileAccess.file_exists("res://assets/models/camp_vandals_source/.gdignore"),
		"La carpeta font del kit ha d'estar fora de la importació de Godot")


func test_player_arrives_at_the_forest_path_and_can_exit_to_raso() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	GameState.modal_open = true
	GameState.first_mission = true
	GameState.set_pending_arrival(&"camp_vandals_from_raso")
	var inst := _load_scene(tree)
	assert_true(inst != null, "No s'ha pogut instanciar el camp")
	if inst == null:
		return
	assert_false(GameState.modal_open, "L'escena ha de desbloquejar els modals en entrar")
	assert_false(GameState.first_mission, "El camp no és la primera missió")
	assert_eq(GameState.take_pending_arrival(), &"", "L'arribada pendent s'ha d'haver consumit")
	var player := tree.get_first_node_in_group("player") as Node3D
	assert_true(player != null, "Falta el jugador a l'escena")
	if player != null:
		var expected: Vector3 = (SceneTransitionsScript.arrival(&"camp_vandals_from_raso") as Dictionary)["position"]
		assert_true(Vector2(player.global_position.x, player.global_position.z).distance_to(
			Vector2(expected.x, expected.z)) < 0.2,
			"El jugador ha d'aparèixer al sud del bosc (%.1f, %.1f)" % [player.global_position.x, player.global_position.z])
		assert_true(absf(player.global_position.y - (CampTerrainScript.height(expected.x, expected.z) + 0.25)) < 0.08,
			"El jugador ha de quedar encarat a l'alçada del camí")
		assert_true(absf(player.rotation.y) < 0.05, "El jugador ha de mirar cap al camp (nord)")
	var trigger := inst.get_node_or_null("World/SortidaElRaso") as Area3D
	assert_true(trigger != null, "Falta el trigger de sortida cap a El Raso")
	if trigger != null:
		assert_eq(trigger.scene_path, SceneTransitionsScript.scene_path("raso"),
			"El trigger ha de carregar l'escena registrada d'El Raso")
		assert_eq(trigger.arrival_id, &"raso_from_camp_vandals", "El trigger ha de tornar a El Raso per l'arribada correcta")
		assert_true(trigger.position.z > 53.5, "El trigger ha de ser al sud del camí, darrere l'arribada")
		assert_true(trigger.position.z < CampTerrainScript.Z1, "El trigger ha de quedar dins els límits del món")
	# El portal de tornada a El Raso és automàtic.
	var gate_src := _read_text(RASO_GATE)
	assert_contains(gate_src, "EXIT_TRIGGER_SCRIPT.new()", "El portal de ponent ha de ser una àrea automàtica")
	assert_contains(gate_src, "ARRIVAL_ID := &\"camp_vandals_from_raso\"", "Falta l'id d'arribada del portal")
	# Els límits del món existeixen però queden darrere el bosc.
	var limits := inst.get_node_or_null("World/Limits")
	assert_true(limits != null and limits.get_child_count() == 4, "El camp ha de tenir quatre límits invisibles")


## El davant del tugurio (+Z local) ha de ser obert i les tres parets, tancades:
## abans les col·lisions estaven mirallades i no s'hi podia entrar.
func test_drug_shack_is_open_in_front_and_closed_behind() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var inst := _load_scene(tree)
	if inst == null:
		return
	var interior := inst.get_node_or_null("World/InteriorCamp") as Node3D
	assert_true(interior != null, "Falta World/InteriorCamp")
	if interior == null:
		return
	var shack := interior.get_node_or_null("TugurioDroga/Tugurio") as Node3D
	assert_true(shack != null, "Falta el model del tugurio")
	if shack == null:
		return
	var walls := {"darrere": Vector3(0.0, 1.2, -1.85), "dreta": Vector3(2.86, 1.2, 0.4),
		"esquerra": Vector3(-2.86, 1.2, -1.1), "davant": Vector3(0.0, 1.2, 1.75)}
	var hits := {}
	var bodies: Array[Node] = []
	_collect_nodes(interior, bodies)
	for n in bodies:
		var cs := n as CollisionShape3D
		if cs == null or not cs.shape is BoxShape3D:
			continue
		var half := (cs.shape as BoxShape3D).size * 0.5
		var box_from := cs.global_transform.affine_inverse() * shack.global_transform.orthonormalized()
		for key in walls:
			var p: Vector3 = (box_from * (walls[key] as Vector3)).abs()
			if p.x <= half.x and p.y <= half.y and p.z <= half.z:
				hits[key] = true
	for key in ["darrere", "dreta", "esquerra"]:
		assert_true(hits.has(key), "La paret %s del tugurio ha de tenir col·lisió" % key)
	assert_false(hits.has("davant"), "L'entrada del tugurio ha de quedar lliure")


## Godot dibuixa els triangles horaris: amb l'ordre contrari es veia l'interior
## de les posts, pàl·lides per dins i fosques per fora.
func test_gate_boards_and_sheets_face_outwards() -> void:
	for mesh: ArrayMesh in [CampGateMesh.plank_mesh(0.4, 2.8, 0.13, 7),
			CampGateMesh.corrugated_patch_mesh(1.2, 0.8, 9, 3)]:
		var arrays := mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var wrong := 0
		for i in range(0, indices.size(), 3):
			var a := verts[indices[i]]
			var face := (verts[indices[i + 2]] - a).cross(verts[indices[i + 1]] - a)
			var normal := normals[indices[i]]
			# Els cantells tenen les dues cares; aquí només compten davant i darrere.
			if absf(normal.z) > 0.1 and face.dot(normal) < 0.0:
				wrong += 1
		assert_eq(wrong, 0, "Hi ha triangles girats cap endins")
