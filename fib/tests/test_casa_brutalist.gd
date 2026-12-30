@tool
extends McpTestSuite
## Proves del kit Brutalista/Racionalista de les cases dels veïns de El Raso i
## de la substitució del pack PSX i l'antic estil daurat de `casa_raso.tscn`.

const CASA_SCENE := "res://scenes/casa_raso.tscn"
const CASA_WORLD := "res://scripts/casa_raso_world.gd"
const CASA_SHELL := "res://scripts/casa_raso_shell.gd"
const CASA_BUILDER := "res://scripts/casa_raso_builder.gd"
const CASA_PROPS := "res://scripts/casa_raso_props.gd"
const CASA_LAYOUT := "res://scripts/casa_raso_layout.gd"
const LOOT_CONTAINER := "res://scripts/loot_container.gd"

const CASA_MATERIALS := [
	"MAT_ConcreteRaw", "MAT_ConcreteDark", "MAT_HospitalWhite", "MAT_HospitalGreen",
	"MAT_LaminateTeal", "MAT_EnamelWhite", "MAT_Chrome", "MAT_Rust", "MAT_Plywood",
	"MAT_Mattress", "MAT_Curtain", "MAT_Paper", "MAT_Steel", "MAT_Iron", "MAT_Wood",
	"MAT_Linen", "MAT_Ceramic", "MAT_Mirror", "MAT_FormicaCream", "MAT_FormicaOchre",
	"MAT_LeafGreen", "MAT_BallOrange", "MAT_Cardboard", "MAT_Mold", "MAT_BrickRaw",
]
const CASA_SPECIALS := ["MAT_GlassDirty", "MAT_GlassWindow", "MAT_ColdLight", "MAT_Glow"]
const REQUIRED_DECOR := [
	"couch", "plant", "paintings", "clock", "books", "basketball",
	"tools", "boxes", "bottle", "net", "fridge",
]


func suite_name() -> String:
	return "casa_brutalist"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _load_casa(alias: StringName) -> Node3D:
	var path := MansionAssets.casa_path_for(String(alias))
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


func test_house_scene_uses_brutalist_shell_and_blender_kit() -> void:
	assert_true(ResourceLoader.exists(CASA_SCENE), "Ha d'existir scenes/casa_raso.tscn")
	assert_true(ResourceLoader.exists(CASA_SHELL), "Ha d'existir casa_raso_shell.gd")
	var world_text := _read_text(CASA_WORLD)
	assert_contains(world_text, "CasaRasoShellScript", "casa_raso_world ha de delegar la closca a CasaRasoShell")
	assert_contains(world_text, "CasaRasoBuilderScript", "casa_raso_world ha de fer servir els materials del builder")
	assert_contains(world_text, "bake_deferred(self)", "La casa ha de fusionar la geometria estàtica")
	assert_false(world_text.contains("wood_dark"), "Fora la fusteria daurada de l'antic interior")
	assert_false(world_text.contains("WINDOW_H"), "Les finestres vénen de la closca brutalista")
	var shell_text := _read_text(CASA_SHELL)
	assert_contains(shell_text, "formigó", "La closca ha de ser de formigó vist")
	assert_contains(shell_text, "TILE_STEP", "El terra de terrazzo ha de ser una graella de rajoles")
	assert_contains(shell_text, "conducte", "El sostre ha de tenir conductes exposats")
	assert_contains(shell_text, "wainscot", "Ha de tenir sòcol pintat escrostonat")
	var builder_text := _read_text(CASA_BUILDER)
	assert_contains(builder_text, "PBR_LIBRARY.make(&\"concrete\")", "Els murs han de ser PBR de formigó")
	assert_contains(builder_text, "lamp_cool", "Ha de tenir llum fluorescent freda")
	assert_contains(shell_text, "build_damage", "La closca ha de col·locar els danys de paret de Blender")
	assert_contains(shell_text, "CasaRasoWear", "La closca ha de llegir el perfil de desgast de cada casa")
	var props_text := _read_text(CASA_PROPS)
	assert_contains(props_text, "CasaRasoWear", "El mobiliari ha de triar variants segons el desgast de cada casa")
	assert_contains(props_text, "table_worn", "Ha d'existir la variant de taula gastada")
	assert_contains(props_text, "sofa_worn", "Ha d'existir la variant de sofà gastat")
	assert_contains(props_text, "stove_dirty", "Ha d'existir la variant de cuina bruta")
	assert_contains(props_text, "chair_broken", "Ha d'existir la cadira trencada")
	assert_contains(props_text, "spawn_casa", "El mobiliari ha de sortir de Blender via MansionAssets.spawn_casa")
	assert_false(props_text.contains("MHP +"), "No s'ha de carregar cap model del pack PSX")
	assert_false(props_text.contains(".glb\""), "Els GLB s'han de resoldre amb àlies del kit")
	for token in REQUIRED_DECOR:
		assert_contains(props_text, "\"%s\"" % token, "Falta el detall del propietari '%s'" % token)
	assert_contains(props_text, "container.hide_visual = true", "El botí de la casa ha d'amagar la malla Art Deco")
	var loot_text := _read_text(LOOT_CONTAINER)
	assert_contains(loot_text, "hide_visual", "LootContainer ha de suportar malla externa")
	# L'entorn de la casa ja no és daurat.
	var scene_text := _read_text(CASA_SCENE)
	assert_false(scene_text.contains("Color(0.58, 0.47, 0.34, 1)"), "Fora l'ambient daurat de l'antic interior")
	assert_contains(scene_text, "res://scripts/casa_raso_world.gd", "La casa ha de mantenir el constructor del món")


func test_all_casa_assets_exist_with_materials_and_vertex_masks() -> void:
	var aliases: Array = MansionAssets.CASA_MODELS.keys()
	assert_true(aliases.size() >= 30, "El kit de cases ha de tenir un catàleg ampli (%d)" % aliases.size())
	for raw_alias in aliases:
		var alias := StringName(String(raw_alias))
		var inst := _load_casa(alias)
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
		assert_gt(box.size.y, 0.015, "%s ha de tenir gruix real" % alias)
		inst.free()


func test_casa_assets_real_world_scale_and_origins() -> void:
	var checks := {
		&"table": {"size": Vector3(1.50, 1.00, 0.85), "tol": 0.15, "min_y": 0.0},
		&"bed": {"size": Vector3(0.99, 0.95, 1.96), "tol": 0.12, "min_y": 0.0},
		&"wardrobe": {"size": Vector3(1.33, 2.00, 0.63), "tol": 0.18, "min_y": 0.0},
		&"fridge": {"size": Vector3(0.66, 1.75, 0.71), "tol": 0.12, "min_y": 0.0},
		&"sofa": {"size": Vector3(2.04, 0.87, 0.84), "tol": 0.14, "min_y": 0.0},
		&"kitchen_sink": {"size": Vector3(1.24, 1.22, 0.65), "tol": 0.14, "min_y": 0.0},
		&"crate": {"size": Vector3(0.96, 0.51, 0.56), "tol": 0.14, "min_y": 0.0},
		&"plant": {"size": Vector3(0.44, 1.38, 0.53), "tol": 0.18, "min_y": 0.0},
		&"table_worn": {"size": Vector3(1.60, 0.76, 0.87), "tol": 0.16, "min_y": 0.0},
		&"chair_broken": {"size": Vector3(0.70, 0.43, 0.71), "tol": 0.14, "min_y": 0.0},
		&"sofa_worn": {"size": Vector3(2.04, 0.87, 0.90), "tol": 0.16, "min_y": 0.0},
		&"stove_dirty": {"size": Vector3(0.67, 0.97, 0.82), "tol": 0.16, "min_y": 0.0},
		&"kitchen_base_worn": {"size": Vector3(1.30, 0.91, 0.72), "tol": 0.16, "min_y": 0.0},
		&"fridge_broken": {"size": Vector3(0.69, 1.75, 0.97), "tol": 0.18, "min_y": 0.0},
		&"plaster_rubble": {"size": Vector3(0.75, 0.17, 0.65), "tol": 0.16, "min_y": 0.0},
		&"bottle_broken": {"size": Vector3(0.43, 0.15, 0.32), "tol": 0.14, "min_y": 0.0},
	}
	for raw_alias in checks.keys():
		var alias := StringName(String(raw_alias))
		var inst := _load_casa(alias)
		var box := _aabb(inst)
		var spec: Dictionary = checks[raw_alias]
		var exp: Vector3 = spec["size"]
		var tol: float = spec["tol"]
		assert_true(absf(box.size.x - exp.x) <= tol, "%s X %.2f vs %.2f" % [alias, box.size.x, exp.x])
		assert_true(absf(box.size.y - exp.y) <= tol, "%s Y %.2f vs %.2f" % [alias, box.size.y, exp.y])
		assert_true(absf(box.size.z - exp.z) <= tol, "%s Z %.2f vs %.2f" % [alias, box.size.z, exp.z])
		if spec["min_y"] != null:
			assert_true(absf(box.position.y - float(spec["min_y"])) <= 0.03,
				"%s ha de reposar a Y=0 (min_y=%.3f)" % [alias, box.position.y])
		inst.free()
	# Peces de paret: el pla d'origen és la paret (z=0 local) i el cos en surt cap endavant.
	for raw_alias in [&"painting_a", &"clock", &"mirror", &"wall_cabinet", &"wall_shelf",
			&"basket_hoop", &"wall_peel", &"wall_mold", &"wall_brick", &"wall_crack"]:
		var alias := StringName(String(raw_alias))
		var inst := _load_casa(alias)
		var box := _aabb(inst)
		assert_true(box.position.z >= -0.04 and box.position.z <= 0.05,
			"%s ha de tenir l'origen a la paret (min_z=%.3f)" % [alias, box.position.z])
		assert_true(box.end.z > 0.012, "%s ha de sobresortir cap a l'interior" % alias)
		inst.free()


func test_casa_materials_present() -> void:
	for mat_name in CASA_MATERIALS:
		assert_true(HeroMaterialLibrary.DEFS.has(mat_name), "Falta el material '%s'" % mat_name)
		var m := HeroMaterialLibrary.get_material(mat_name)
		assert_true(m is ShaderMaterial, "'%s' ha de ser ShaderMaterial" % mat_name)
		if m is ShaderMaterial:
			assert_true((m as ShaderMaterial).get_shader_parameter("albedo_tex") != null, "'%s' sense albedo" % mat_name)
	for mat_name in CASA_SPECIALS:
		var m2 := HeroMaterialLibrary.get_material(mat_name)
		if String(mat_name).begins_with("MAT_Glass"):
			assert_true(m2 is ShaderMaterial, "'%s' ha de ser de GlassMaterial" % mat_name)
		else:
			assert_true(m2 is StandardMaterial3D, "'%s' ha de ser StandardMaterial3D" % mat_name)
	for id in [&"concrete", &"concrete_dark", &"paint_white", &"paint_green", &"plywood", &"rust", &"steel"]:
		assert_true(PbrMaterialLibrary.has_textures(id), "Falta la textura PBR '%s'" % id)


func test_layout_anchors_fit_inside_the_house() -> void:
	var layout = load(CASA_LAYOUT)
	assert_true(layout != null, "casa_raso_layout.gd ha de carregar")
	if layout == null:
		return
	var constants: Dictionary = layout.get_script_constant_map()
	var bounds: Dictionary = constants.get("BOUNDS", {})
	var x0 := float(bounds.get("x0", 0.0)) + 0.4
	var x1 := float(bounds.get("x1", 0.0)) - 0.4
	var z0 := float(bounds.get("z0", 0.0)) + 0.4
	var z1 := float(bounds.get("z1", 0.0)) - 0.4
	for key in ["TABLE_POS", "RUG_POS", "COUCH_POS", "KITCHEN_POS", "BED_POS", "WARDROBE_POS", "CRATE_POS", "DOORMAT_POS"]:
		var anchor: Variant = constants.get(key, null)
		assert_true(anchor is Vector3, "Falta l'ancoratge %s" % key)
		if anchor is Vector3:
			var p: Vector3 = anchor
			assert_true(p.x > x0 and p.x < x1 and p.z > z0 and p.z < z1,
				"%s ha de quedar dins la casa (%s)" % [key, str(p)])
	# El pas central d'entrada ha de quedar lliure entre el tapís i el fons.
	assert_true(absf(CasaRasoLayout.ENTRANCE_POSITION.x) < 0.2,
		"El jugador apareix al centre del menjador")


func test_wear_profiles_cover_all_houses_and_vary() -> void:
	var ids: Array = HouseRegistry.house_ids()
	var seen_levels: Dictionary = {}
	var seen_tables: Dictionary = {}
	var seen_sofas: Dictionary = {}
	for raw_id in ids:
		var id := StringName(String(raw_id))
		var p: Dictionary = CasaRasoWear.profile(id)
		assert_false(p.is_empty(), "Falta el perfil de desgast de '%s'" % id)
		var lvl := CasaRasoWear.level(id)
		assert_true(lvl >= 0.0 and lvl <= 1.0, "El nivell de desgast de '%s' ha d'estar entre 0 i 1" % id)
		seen_levels[snappedf(lvl, 0.01)] = true
		seen_tables[CasaRasoWear.flag(id, "table_worn")] = true
		seen_sofas[CasaRasoWear.flag(id, "sofa_worn")] = true
		for key in ["peels", "cracks", "bricks", "molds", "rubble"]:
			var c := CasaRasoWear.count(id, key)
			assert_true(c >= 0 and c <= 3, "%s.%s ha d'estar entre 0 i 3" % [id, key])
		# La nevera trencada només té sentit si la casa té nevera.
		if CasaRasoWear.flag(id, "fridge_broken"):
			assert_true(HouseRegistry.has_decor(id, "fridge"),
				"'%s' no pot tenir la nevera trencada sense nevera" % id)
	assert_gt(seen_levels.size(), 3, "Les cases no poden compartir totes el mateix nivell de desgast")
	assert_eq(seen_tables.size(), 2, "Hi ha d'haver cases amb taula gastada i cases amb taula sencera")
	assert_eq(seen_sofas.size(), 2, "Hi ha d'haver cases amb sofà gastat i cases amb sofà sencer")
	# Decisió de façana: els blocs RB ja incorporen porta, finestres i balcó, així que
	# les quatre peces de façana antigues del kit de cases s'han retirat.
	for raw_alias in [&"facade_window", &"facade_window_tall", &"balcony", &"door_portal"]:
		assert_false(MansionAssets.CASA_MODELS.has(raw_alias),
			"El kit de cases no ha de registrar la peça de façana retirada '%s'" % raw_alias)


func test_casa_kit_performance_budget() -> void:
	var total_tris := 0
	var total_surfaces := 0
	var max_tris := 0
	var max_surfaces := 0
	for raw_alias in MansionAssets.CASA_MODELS.keys():
		var alias := StringName(String(raw_alias))
		var inst := _load_casa(alias)
		var meshes: Array[MeshInstance3D] = []
		_collect_meshes(inst, meshes)
		var tris := 0
		var surfaces := 0
		for mi in meshes:
			for s in range(mi.mesh.get_surface_count()):
				surfaces += 1
				var arrays := mi.mesh.surface_get_arrays(s)
				var idx = arrays[Mesh.ARRAY_INDEX]
				if idx != null and (idx as PackedInt32Array).size() > 0:
					tris += (idx as PackedInt32Array).size() / 3
				else:
					tris += (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
		total_tris += tris
		total_surfaces += surfaces
		max_tris = maxi(max_tris, tris)
		max_surfaces = maxi(max_surfaces, surfaces)
		if alias == &"shelf":
			assert_true(tris <= 5000, "CB_Shelf ha de quedar optimitzat (tris=%d)" % tris)
		if alias == &"rug":
			assert_true(tris <= 800, "CB_Rug ha de quedar optimitzat (tris=%d)" % tris)
		inst.free()
	assert_eq(MansionAssets.CASA_MODELS.size(), 51, "El kit de cases ha de tenir 51 models")
	assert_true(total_tris <= 90000, "El kit sencer no ha de superar 90.000 triangles (%d)" % total_tris)
	assert_true(total_surfaces <= 300, "El kit sencer no ha de superar 300 superfícies (%d)" % total_surfaces)
	assert_true(max_tris <= 12000, "Cap peça no ha de superar 12.000 triangles (%d)" % max_tris)
	assert_true(max_surfaces <= 10, "Cap peça no ha de superar 10 materials/superfícies (%d)" % max_surfaces)
