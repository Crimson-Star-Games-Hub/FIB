@tool
extends McpTestSuite
## Proves dels kits Brutalista/Racionalista del clavegueram i del búnker fets
## a Blender (`assets/models/clavegueram_brutalist/` i `bunker_brutalist/`),
## dels seus materials PBR i de la migració de les escenes fora dels packs.

const CLAVEGUERAM_ALIASES := [
	&"sluice_gate", &"pump", &"valve_stand", &"pipe_manifold", &"floor_grate",
	&"ladder", &"hatch_cover", &"bulkhead_light", &"hanging_lamp",
	&"control_cabinet", &"junction_box", &"tool_cart", &"barrier", &"barrel",
	&"crate", &"rubble", &"depth_gauge", &"chain_hoist", &"fan", &"beacon",
	&"cable_tray", &"pipe_run",
]
const BUNKER_ALIASES := [
	&"security_desk", &"locker", &"weapon_rack", &"console", &"operator_chair",
	&"server_rack", &"status_board", &"inhibitor", &"generator", &"fuel_tank",
	&"fuel_barrel", &"storage_rack", &"supply_crate", &"ammo_crate", &"bench",
	&"radio", &"power_box", &"ceiling_lamp", &"emergency_light", &"vent_fan",
	&"vent_duct", &"ladder", &"cable_tray", &"wall_pipe", &"rubble",
	&"terminal", &"sign_plate",
]
const NEW_MATERIALS := [
	"MAT_WetConcrete", "MAT_SewerGreen", "MAT_Slime", "MAT_HazardYellow",
	"MAT_BlackPaint", "MAT_MilitaryGreen", "MAT_Gunmetal", "MAT_Rubber",
	"MAT_Canvas",
]
const SPECIAL_MATERIALS := [
	"MAT_AmberLight", "MAT_GreenLight", "MAT_ScreenAmber",
	"MAT_TerminalScreen", "MAT_TerminalLamp", "MAT_InhibitorBand",
	"MAT_InhibitorPanel", "MAT_InhibitorCore",
]


func suite_name() -> String:
	return "brutalist_sewer_bunker"


func _load_glb(path: String) -> Node3D:
	assert_true(ResourceLoader.exists(path), "Falta el GLB %s" % path)
	var ps := load(path) as PackedScene
	assert_true(ps != null, "No es pot carregar %s" % path)
	if ps == null:
		return null
	var inst := ps.instantiate() as Node3D
	assert_true(inst != null, "No s'ha pogut instanciar %s" % path)
	return inst


func _aabb(node: Node3D) -> AABB:
	var boxes: Array[AABB] = []
	MansionAssets._collect_aabbs(node, Transform3D.IDENTITY, boxes)
	assert_gt(boxes.size(), 0, "L'asset %s ha de tenir malla" % node.name)
	if boxes.is_empty():
		return AABB()
	var out := boxes[0]
	for i in range(1, boxes.size()):
		out = out.merge(boxes[i])
	return out


func _collect_meshes(node: Node, out: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append(node as MeshInstance3D)
	for c in node.get_children():
		_collect_meshes(c, out)


func test_scenes_use_brutalist_shells_and_props_without_packs() -> void:
	for scene_path in ["res://scenes/clavegueram.tscn", "res://scenes/bunker.tscn"]:
		var text := FileAccess.get_file_as_string(scene_path)
		assert_false(text.contains("pack_prop_dresser.gd"),
			"%s no ha de portar PackPropDresser" % scene_path)
		assert_contains(text, "post_process.tscn", "%s ha de complir l'estàndard visual" % scene_path)
	var sewer_world := FileAccess.get_file_as_string("res://scripts/clavegueram_world.gd")
	assert_contains(sewer_world, "ClavegueramShellScript", "El clavegueram ha de delegar l'arquitectura")
	assert_contains(sewer_world, "ClavegueramPropsScript", "El clavegueram ha de delegar els props")
	assert_contains(sewer_world, "PortaBunker", "Falta la porta del túnel de ventilació")
	assert_contains(sewer_world, "bunker_entry_from_clavegueram", "Falta el flag d'entrada al búnker")
	assert_contains(sewer_world, "Entrar al túnel de ventilació [E]", "Falta el prompt del túnel")
	assert_contains(sewer_world, "GaleriaBombes", "Ha de conservar la galeria de bombes")
	assert_contains(sewer_world, "static_batcher.gd", "El clavegueram ha de fusionar la geometria")
	assert_contains(sewer_world, "bake_deferred(self)", "El clavegueram ha d'usar el fusionador")
	var sewer_shell := FileAccess.get_file_as_string("res://scripts/clavegueram_shell.gd")
	assert_contains(sewer_shell, "formigó", "El clavegueram ha de ser de formigó vist")
	assert_false(sewer_shell.contains("barrel_vault"), "Fora la volta de canó de totxo antiga")
	assert_false(sewer_shell.contains("make_gold"), "Fora l'or Art Deco al clavegueram")
	var sewer_props := FileAccess.get_file_as_string("res://scripts/clavegueram_props.gd")
	assert_contains(sewer_props, "BrutalistAssets", "Els props del clavegueram han de ser assets hero")
	assert_contains(sewer_props, "spawn_clavegueram", "Els props han d'instanciar el kit del clavegueram")
	var bunker_world := FileAccess.get_file_as_string("res://scripts/bunker_world.gd")
	assert_contains(bunker_world, "BunkerShellScript", "El búnker ha de delegar l'arquitectura")
	assert_contains(bunker_world, "BunkerPropsScript", "El búnker ha de delegar els props")
	assert_contains(bunker_world, "inhibitor_machine", "Falta la màquina de l'Inhibidor")
	assert_false(bunker_world.contains("_build_inhibitor_label"),
		"El rètol de la màquina de l'Inhibidor s'ha eliminat")
	assert_contains(bunker_world, "TERMINAL_SCRIPT", "Falta l'ordinador de control")
	assert_contains(bunker_world, "res://scenes/clavegueram.tscn", "La porta ha de tornar al clavegueram")
	assert_contains(bunker_world, "clavegueram_entry_from_bunker", "Falta el flag de tornada")
	assert_contains(bunker_world, "metal_door = true", "La porta del túnel ha de ser metàl·lica")
	assert_contains(bunker_world, "_build_buzz_audio()", "El búnker ha de mantenir el brunzit")
	assert_contains(bunker_world, "bunker_buzz_stream()", "El brunzit ha de venir del registre d'àudio")
	var bunker_shell := FileAccess.get_file_as_string("res://scripts/bunker_shell.gd")
	assert_contains(bunker_shell, "formigó", "El búnker ha de ser de formigó vist")
	assert_false(bunker_shell.contains("make_gold"), "Fora l'or Art Deco al búnker")
	assert_eq(PackPropTables.for_zone(&"clavegueram").size(), 0, "Taula de packs del clavegueram buida")
	assert_eq(PackPropTables.for_zone(&"bunker").size(), 0, "Taula de packs del búnker buida")
	assert_eq(MapScreen.map_id_for_scene("res://scenes/clavegueram.tscn"), "clavegueram",
		"El mapa ha de continuar sent el del clavegueram")
	assert_eq(MapScreen.map_id_for_scene("res://scenes/bunker.tscn"), "bunker",
		"El mapa ha de continuar sent el del búnker")


func test_all_sewer_assets_exist_with_materials_and_masks() -> void:
	assert_eq(BrutalistAssets.CLAVEGUERAM_MODELS.size(), CLAVEGUERAM_ALIASES.size(),
		"El catàleg del clavegueram ha de tenir %d àlies" % CLAVEGUERAM_ALIASES.size())
	for alias in CLAVEGUERAM_ALIASES:
		assert_true(BrutalistAssets.CLAVEGUERAM_MODELS.has(alias),
			"Àlies del clavegueram '%s' no registrat" % alias)
		_check_asset(BrutalistAssets.clavegueram_path_for(String(alias)), "clavegueram/%s" % alias)


func test_all_bunker_assets_exist_with_materials_and_masks() -> void:
	assert_eq(BrutalistAssets.BUNKER_MODELS.size(), BUNKER_ALIASES.size(),
		"El catàleg del búnker ha de tenir %d àlies" % BUNKER_ALIASES.size())
	for alias in BUNKER_ALIASES:
		assert_true(BrutalistAssets.BUNKER_MODELS.has(alias),
			"Àlies del búnker '%s' no registrat" % alias)
		_check_asset(BrutalistAssets.bunker_path_for(String(alias)), "bunker/%s" % alias)


func _check_asset(path: String, label: String) -> void:
	var inst := _load_glb(path)
	if inst == null:
		return
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(inst, meshes)
	assert_gt(meshes.size(), 0, "%s ha de tenir alguna malla" % label)
	var surfaces := 0
	for mi in meshes:
		for s in range(mi.mesh.get_surface_count()):
			surfaces += 1
			var mat := mi.mesh.surface_get_material(s)
			assert_true(mat != null, "%s superfície %d sense material" % [label, s])
			if mat == null:
				continue
			var mat_name := String(mat.resource_name)
			assert_true(mat_name.begins_with("MAT_"), "%s: material MAT_* (trobat %s)" % [label, mat_name])
			assert_true(BrutalistMaterialLibrary.get_material(mat_name) != null,
				"%s: material inexistent '%s'" % [label, mat_name])
			var arrays := mi.mesh.surface_get_arrays(s)
			var colors = arrays[Mesh.ARRAY_COLOR]
			assert_true(colors != null and (colors as PackedColorArray).size() > 0,
				"%s superfície %d sense color de vèrtex de desgast" % [label, s])
	assert_gt(surfaces, 0, "%s ha de tenir superfícies" % label)
	var box := _aabb(inst)
	assert_gt(box.size.y, 0.03, "%s ha de tenir gruix real" % label)
	inst.free()


func test_assets_real_world_scale_and_origins() -> void:
	var checks := {
		&"clavegueram": {
			&"pump": {"size": Vector3(2.38, 1.86, 1.35), "tol": 0.18, "min_y": 0.0},
			&"barrel": {"size": Vector3(0.63, 0.93, 0.63), "tol": 0.08, "min_y": 0.0},
			&"crate": {"size": Vector3(0.93, 0.72, 0.75), "tol": 0.1, "min_y": 0.0},
			&"ladder": {"size": Vector3(0.58, 4.40, 0.41), "tol": 0.12, "min_y": 0.0},
			&"hatch_cover": {"size": Vector3(1.67, 0.30, 1.57), "tol": 0.15, "min_y": null},
			&"hanging_lamp": {"size": Vector3(0.76, 1.06, 0.76), "tol": 0.12, "min_y": null},
		},
		&"bunker": {
			&"security_desk": {"size": Vector3(3.16, 1.86, 1.00), "tol": 0.18, "min_y": 0.0},
			&"console": {"size": Vector3(2.59, 1.50, 1.01), "tol": 0.18, "min_y": 0.0},
			&"locker": {"size": Vector3(0.56, 2.10, 0.64), "tol": 0.12, "min_y": 0.0},
			&"inhibitor": {"size": Vector3(5.20, 3.07, 2.25), "tol": 0.25, "min_y": 0.0},
			&"generator": {"size": Vector3(3.04, 2.70, 1.30), "tol": 0.2, "min_y": 0.0},
			&"fuel_tank": {"size": Vector3(2.66, 1.58, 1.57), "tol": 0.2, "min_y": 0.0},
			&"terminal": {"size": Vector3(1.66, 1.61, 0.95), "tol": 0.15, "min_y": 0.0},
			&"ceiling_lamp": {"size": Vector3(1.40, 0.43, 0.36), "tol": 0.12, "min_y": null},
		},
	}
	for kit in checks.keys():
		var table: Dictionary = checks[kit]
		for alias in table.keys():
			var path := BrutalistAssets.clavegueram_path_for(String(alias)) if kit == &"clavegueram" \
				else BrutalistAssets.bunker_path_for(String(alias))
			var inst := _load_glb(path)
			if inst == null:
				continue
			var box := _aabb(inst)
			var spec: Dictionary = table[alias]
			var exp: Vector3 = spec["size"]
			var tol: float = spec["tol"]
			assert_true(absf(box.size.x - exp.x) <= tol, "%s/%s X %.2f vs %.2f" % [kit, alias, box.size.x, exp.x])
			assert_true(absf(box.size.y - exp.y) <= tol, "%s/%s Y %.2f vs %.2f" % [kit, alias, box.size.y, exp.y])
			assert_true(absf(box.size.z - exp.z) <= tol, "%s/%s Z %.2f vs %.2f" % [kit, alias, box.size.z, exp.z])
			if spec["min_y"] != null:
				assert_true(absf(box.position.y - float(spec["min_y"])) <= 0.04,
					"%s/%s ha de reposar a Y=0 (min_y=%.3f)" % [kit, alias, box.position.y])
			inst.free()
	# La tapa i el llum penjat tenen l'origen a dalt (sostre).
	var hatch := _load_glb(BrutalistAssets.clavegueram_path_for("hatch_cover"))
	if hatch != null:
		var hb := _aabb(hatch)
		assert_true(absf(hb.end.y) <= 0.05, "La tapa ha de tenir l'origen a dalt (max_y=%.3f)" % hb.end.y)
		assert_true(hb.position.y <= -0.12, "La tapa ha de baixar del sostre (min_y=%.3f)" % hb.position.y)
		hatch.free()
	for lamp_path in [BrutalistAssets.clavegueram_path_for("hanging_lamp"),
			BrutalistAssets.bunker_path_for("ceiling_lamp")]:
		var lamp := _load_glb(lamp_path)
		if lamp != null:
			var lb := _aabb(lamp)
			assert_true(lb.position.y <= -0.22, "El llum %s ha de baixar del sostre (min_y=%.3f)" % [lamp_path, lb.position.y])
			lamp.free()


func test_material_libraries_complete_and_reused() -> void:
	for mat_name in NEW_MATERIALS:
		assert_true(BrutalistMaterialLibrary.DEFS.has(mat_name), "Falta el material '%s'" % mat_name)
		var m := BrutalistMaterialLibrary.get_material(mat_name)
		assert_true(m is ShaderMaterial, "'%s' ha de ser ShaderMaterial PBR" % mat_name)
		if m is ShaderMaterial:
			var sm := m as ShaderMaterial
			assert_true(sm.shader != null, "'%s' sense shader" % mat_name)
			assert_true(sm.get_shader_parameter("albedo_tex") != null, "'%s' sense albedo" % mat_name)
			assert_true(sm.get_shader_parameter("normal_tex") != null, "'%s' sense normal" % mat_name)
			assert_true(sm.get_shader_parameter("rough_tex") != null, "'%s' sense rugositat" % mat_name)
	for mat_name in SPECIAL_MATERIALS:
		assert_true(BrutalistMaterialLibrary.SPECIALS.has(mat_name), "Falta el material especial '%s'" % mat_name)
		var sp := BrutalistMaterialLibrary.get_material(mat_name)
		assert_true(sp is StandardMaterial3D, "'%s' ha de ser StandardMaterial3D" % mat_name)
		if sp is StandardMaterial3D:
			assert_true((sp as StandardMaterial3D).emission_enabled, "'%s' ha de brillar" % mat_name)
	# Els noms compartits amb l'hospital surten del mateix catàleg hero.
	for shared_name in ["MAT_ConcreteRaw", "MAT_Steel", "MAT_Rust", "MAT_ScreenGreen", "MAT_GlassDirty"]:
		assert_true(BrutalistMaterialLibrary.get_material(shared_name) != null,
			"El material compartit '%s' ha de venir de HeroMaterialLibrary" % shared_name)
		assert_true(is_same(BrutalistMaterialLibrary.get_material(shared_name),
			HeroMaterialLibrary.get_material(shared_name)),
			"'%s' no s'ha de duplicar: ha de ser el mateix recurs compartit" % shared_name)
	# L'activació isola materials per instància (no contamina la biblioteca compartida).
	var lib_band := BrutalistMaterialLibrary.get_material("MAT_InhibitorBand") as StandardMaterial3D
	assert_true(lib_band != null, "El material de bandes de l'Inhibidor ha d'existir")
	if lib_band != null:
		assert_eq(lib_band.emission, Color(1.0, 0.14, 0.06),
			"La biblioteca no ha de quedar contaminada per una activació")
	var terminal_src := FileAccess.get_file_as_string("res://scripts/inhibitor_terminal.gd")
	assert_contains(terminal_src, "BrutalistAssets.spawn_bunker", "L'ordinador ha de ser un asset hero")
	assert_contains(terminal_src, "duplicate_named_material", "La pantalla s'ha d'aïllar per instància")
	var world_src := FileAccess.get_file_as_string("res://scripts/bunker_world.gd")
	assert_contains(world_src, "isolate_named_material", "Les bandes de l'Inhibidor s'han d'aïllar per instància")
