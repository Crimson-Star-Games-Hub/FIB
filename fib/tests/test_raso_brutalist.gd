@tool
extends McpTestSuite
## Proves del kit Brutalista/Racionalista d'El Raso, la gasolinera i el Motel
## (`assets/models/raso_brutalist/`, fets a Blender) i de la migració dels
## seus mons (exterior, mercat de la vella gasolinera i interior del Motel)
## cap a aquests assets hero, sense packs PSX ni daurats Art Deco.

class OverlayRecorder:
	extends Node3D
	var calls: Array = []

	func _hero(asset: String, pos: Vector3, _yaw: float = 0.0, scale_f: float = 1.0,
			_collide: bool = false, parent: Node = null) -> Node3D:
		calls.append({"asset": asset, "pos": pos, "scale": scale_f})
		var node := Node3D.new()
		node.position = pos
		if parent != null:
			parent.add_child(node)
		return node


const REQUIRED_ALIASES := [
	&"church", &"town_hall", &"town_hall_flag", &"house_2f", &"house_1f", &"factory",
	&"factory_ruined", &"chimney", &"gas_canopy", &"fuel_pump", &"gas_shop",
	&"gas_totem", &"motel_block", &"motel_sign", &"empty_pool", &"fountain", &"welcome_sign",
	&"street_lamp", &"power_pole", &"bench", &"bus_stop", &"dumpster",
	&"car", &"car_wreck", &"dead_tree", &"barrel", &"crate", &"container",
	&"rubble", &"market_stall", &"motel_desk", &"key_board", &"sofa",
	&"armchair", &"coffee_table", &"luggage_cart", &"ice_machine", &"plant",
	&"bed", &"nightstand", &"desk", &"window", &"painting",
	&"ceiling_lamp", &"sconce",
	&"damp_patch", &"peel_paint_teal", &"peel_paint_ochre", &"repair_plate",
	&"repair_mortar", &"market_shelf", &"produce_crate", &"motel_luggage_rack",
	&"motel_radiator", &"motel_tv", &"motel_notice_board",
]

const RASO_MATERIALS := [
	"MAT_BoardConcrete", "MAT_BrickRaw", "MAT_PaintOchre", "MAT_PaintTeal",
	"MAT_PaintRedFaded", "MAT_SignWhite", "MAT_AsphaltRoof", "MAT_PoolTile",
	"MAT_CarBlue", "MAT_CarRust", "MAT_Charcoal", "MAT_CanvasTarp",
	"MAT_MotelBlanket", "MAT_MotelVinyl", "MAT_MotelCarpet", "MAT_MotelCurtain",
	"MAT_DampStain", "MAT_FreshConcrete", "MAT_TownFlagRed", "MAT_TownFlagYellow",
	"MAT_MotelSignMaroon", "MAT_MotelSignYellow", "MAT_MotelSignCream",
	"MAT_TrashBagBlack", "MAT_TrashBagDusty", "MAT_TrashBagGreen",
]
const PILOT_EXTRAS: Array[StringName] = [&"dead_tree_oak", &"dead_tree_olive", &"ruin_wall",
	&"hospital_tower", &"hospital_porch", &"hospital_sign", &"hospital_hood"]
const SPECIAL_MATERIALS := ["MAT_NeonRed", "MAT_NeonCyan", "MAT_LampWarm"]


func suite_name() -> String:
	return "raso_brutalist"


func _load_raso(alias: StringName) -> Node3D:
	var path := RasoAssets.path_for(String(alias))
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


func test_scenes_use_brutalist_kit_without_packs() -> void:
	var scene_text := FileAccess.get_file_as_string("res://scenes/raso.tscn")
	assert_false(scene_text.contains("pack_prop_dresser.gd"),
		"raso.tscn no ha de portar PackPropDresser")
	assert_eq(PackPropTables.for_zone(&"raso").size(), 0,
		"La taula de packs d'El Raso ha d'estar buida")
	var world_text := FileAccess.get_file_as_string("res://scripts/raso_world.gd")
	assert_contains(world_text, "RasoAssets", "El món ha de carregar els hero amb RasoAssets")
	assert_contains(world_text, "Brutalista/Racionalista", "El món ha de ser Brutalista/Racionalista")
	assert_contains(world_text, "RASO_ASSETS.spawn", "Els hero s'han d'instanciar amb RasoAssets")
	assert_contains(world_text, "_hero(\"church\"", "L'església ha de ser un hero de Blender")
	assert_contains(world_text, "_hero(\"town_hall\"", "L'ajuntament ha de ser un hero de Blender")
	assert_contains(world_text, "_hero(\"motel_block\"", "El motel exterior ha de ser un hero de Blender")
	assert_contains(world_text, "\"fountain\"", "La font de la plaça ha de ser un hero de Blender")
	assert_contains(world_text, "\"welcome_sign\"", "El rètol de benvinguda ha de ser un hero")
	assert_false(world_text.contains("_gable_roof(house"), "Les cases ja no han de ser a dues aigües")
	# Segona passada: desgast per edifici, decoració del mercat i extras del Motel.
	assert_contains(world_text, "RASO_WEAR", "Els edificis han de rebre el desgast de RasoWear")
	assert_contains(world_text, "raso_wear.gd", "El mòdul de desgast ha d'existir")
	var wear_text := FileAccess.get_file_as_string("res://scripts/raso_wear.gd")
	for expected in ["damp_patch", "peel_paint_teal", "peel_paint_ochre", "repair_plate",
			"repair_mortar", "dress_town_hall", "dress_house",
			"dress_factory", "dress_gasolinera"]:
		assert_contains(wear_text, expected, "RasoWear ha de contenir '%s'" % expected)
	var gas_text := FileAccess.get_file_as_string("res://scripts/raso_gasolinera.gd")
	for expected in ["gas_canopy", "fuel_pump", "gas_shop", "gas_totem", "market_stall",
			"RASO_WEAR", "market_shelf", "produce_crate"]:
		assert_contains(gas_text, expected, "La gasolinera ha de fer servir '%s'" % expected)
	var motel_world := FileAccess.get_file_as_string("res://scripts/motel_world.gd")
	assert_contains(motel_world, "Brutalista/Racionalista", "El motel interior ha de ser Brutalista")
	assert_contains(motel_world, "formigó", "El motel ha de ser de formigó vist")
	assert_contains(motel_world, "_add_trim_run_x(z, 0.95", "S'han de mantenir les juntes partides a les portes")
	var motel_props := FileAccess.get_file_as_string("res://scripts/motel_props.gd")
	for expected in ["RASO_ASSETS", "motel_desk", "key_board", "sofa", "armchair",
			"coffee_table", "luggage_cart", "ice_machine", "plant", "ceiling_lamp", "sconce",
			"motel_notice_board", "motel_tv"]:
		assert_contains(motel_props, expected, "La recepció/passadís ha de fer servir '%s'" % expected)
	assert_contains(motel_props, "spawn_hospital", "La màquina expenedora i el carro reutilitzen el kit de l'hospital")
	var room_props := FileAccess.get_file_as_string("res://scripts/motel_room_props.gd")
	for expected in ["RASO_ASSETS", "\"bed\"", "\"nightstand\"", "\"window\"", "\"painting\"", "\"desk\"",
			"motel_radiator", "motel_luggage_rack", "motel_tv"]:
		assert_contains(room_props, expected, "Les habitacions han de fer servir '%s'" % expected)
	var builder_text := FileAccess.get_file_as_string("res://scripts/motel_builder.gd")
	assert_false(builder_text.contains("make_gold"), "Fora els daurats Art Deco del motel")
	assert_contains(builder_text, "RasoMaterialLibrary", "Els materials del motel han de ser PBR del kit")


func test_all_raso_assets_exist_with_materials_and_vertex_masks() -> void:
	for alias in REQUIRED_ALIASES:
		assert_true(RasoAssets.MODELS.has(alias), "Àlies '%s' registrat" % alias)
		var inst := _load_raso(alias)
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
				assert_true(RasoMaterialLibrary.get_material(mat_name) != null,
					"%s: material del kit '%s' inexistent" % [alias, mat_name])
				var arrays := mi.mesh.surface_get_arrays(s)
				var colors = arrays[Mesh.ARRAY_COLOR]
				assert_true(colors != null and (colors as PackedColorArray).size() > 0,
					"%s superfície %d sense color de vèrtex de desgast" % [alias, s])
		assert_gt(surfaces, 0, "%s ha de tenir superfícies" % alias)
		var box := _aabb(inst)
		assert_gt(box.size.y, 0.05, "%s ha de tenir gruix real" % alias)
		inst.free()


func test_raso_assets_real_world_scale_and_origins() -> void:
	var checks := {
		&"church": {"size": Vector3(17.38, 22.8, 22.6), "tol": 0.8},
		&"town_hall": {"size": Vector3(22.5, 21.4, 23.08), "tol": 1.0},
		&"house_2f": {"size": Vector3(10.2, 9.95, 11.65), "tol": 0.6},
		&"factory": {"size": Vector3(30.4, 14.41, 21.79), "tol": 0.8},
		&"gas_canopy": {"size": Vector3(20.8, 5.7, 16.01), "tol": 0.4},
		&"gas_shop": {"size": Vector3(12.9, 5.25, 10.3), "tol": 0.4},
		&"fuel_pump": {"size": Vector3(1.35, 2.14, 0.95), "tol": 0.25},
		&"motel_block": {"size": Vector3(25.0, 12.7, 22.87), "tol": 0.8},
		&"motel_sign": {"size": Vector3(10.29, 7.88, 1.60), "tol": 0.35},
		&"motel_desk": {"size": Vector3(5.32, 2.02, 1.28), "tol": 0.35},
		&"bed": {"size": Vector3(1.76, 1.06, 2.15), "tol": 0.25},
		&"nightstand": {"size": Vector3(0.62, 1.44, 0.63), "tol": 0.2},
		&"fountain": {"size": Vector3(9.2, 4.49, 9.2), "tol": 0.6},
		&"market_shelf": {"size": Vector3(2.0, 2.1, 0.55), "tol": 0.35},
		&"motel_tv": {"size": Vector3(0.86, 1.32, 0.53), "tol": 0.25},
		&"motel_radiator": {"size": Vector3(1.81, 0.78, 0.20), "tol": 0.25},
	}
	for alias in checks.keys():
		var inst := _load_raso(alias)
		var box := _aabb(inst)
		var spec: Dictionary = checks[alias]
		var exp: Vector3 = spec["size"]
		var tol: float = spec["tol"]
		assert_true(absf(box.size.x - exp.x) <= tol, "%s X %.2f vs %.2f" % [alias, box.size.x, exp.x])
		assert_true(absf(box.size.y - exp.y) <= tol, "%s Y %.2f vs %.2f" % [alias, box.size.y, exp.y])
		assert_true(absf(box.size.z - exp.z) <= tol, "%s Z %.2f vs %.2f" % [alias, box.size.z, exp.z])
		assert_true(absf(box.position.y) <= 0.04,
			"%s ha de reposar a Y=0 (min_y=%.3f)" % [alias, box.position.y])
		inst.free()
	# Les peces de paret/sostre tenen l'origen al punt de muntatge.
	var sconce := _load_raso(&"sconce")
	var sbox := _aabb(sconce)
	assert_true(sbox.position.z >= -0.06 and sbox.position.y < 0.0,
		"L'aplic ha de penjar del punt de muntatge cap avall i cap a +Z")
	sconce.free()
	var ceiling := _load_raso(&"ceiling_lamp")
	var cbox := _aabb(ceiling)
	assert_true(absf(cbox.end.y) <= 0.06, "El llum de sostre ha de tenir l'origen a dalt")
	assert_true(cbox.position.y <= -0.55, "El llum de sostre ha de penjar del sostre")
	ceiling.free()
	for wall_piece in [&"damp_patch", &"peel_paint_teal", &"peel_paint_ochre", &"repair_plate",
			&"repair_mortar", &"motel_notice_board"]:
		var wp := _load_raso(wall_piece)
		var wbox := _aabb(wp)
		assert_true(wbox.position.z >= -0.02 and wbox.position.z <= 0.1 and wbox.position.y < 0.0 and wbox.end.y > 0.0,
			"%s ha de centrar-se al punt de muntatge de la paret" % wall_piece)
		wp.free()


func test_motel_sign_has_marquee_arrow_pylon_and_letters_on_both_sides() -> void:
	var inst := _load_raso(&"motel_sign")
	var ranges := {}
	for node in inst.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		for s in range(mi.mesh.get_surface_count()):
			var mat := mi.mesh.surface_get_material(s)
			if mat == null:
				continue
			var mn := String(mat.resource_name)
			var verts: PackedVector3Array = mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
			for v in verts:
				var w := mi.transform * v
				if not ranges.has(mn):
					ranges[mn] = [w, w]
				else:
					var r: Array = ranges[mn]
					r[0] = (r[0] as Vector3).min(w)
					r[1] = (r[1] as Vector3).max(w)
	for mn in ["MAT_MotelSignMaroon", "MAT_MotelSignYellow", "MAT_MotelSignCream",
			"MAT_NeonRed", "MAT_LampWarm", "MAT_Iron", "MAT_Rust", "MAT_Steel"]:
		assert_true(ranges.has(mn), "El rètol MOTEL ha de tenir la superfície '%s'" % mn)
	if ranges.has("MAT_MotelSignMaroon"):
		var lo: Vector3 = ranges["MAT_MotelSignMaroon"][0]
		var hi: Vector3 = ranges["MAT_MotelSignMaroon"][1]
		assert_true(hi.x - lo.x > 8.2 and hi.y - lo.y > 2.2,
			"La marquesina marró ha de ser gran (%.2f x %.2f)" % [hi.x - lo.x, hi.y - lo.y])
	if ranges.has("MAT_MotelSignYellow"):
		var lo: Vector3 = ranges["MAT_MotelSignYellow"][0]
		var hi: Vector3 = ranges["MAT_MotelSignYellow"][1]
		assert_true(hi.y > 7.4, "La fletxa groga superior ha de pujar per sobre del rètol")
		assert_true(lo.y < 0.6, "La fletxa groga inferior ha de baixar fins a la base")
		assert_true(hi.x - lo.x > 9.5, "Les fletxes grogues han de donar amplada al rètol")
	if ranges.has("MAT_MotelSignCream"):
		var lo: Vector3 = ranges["MAT_MotelSignCream"][0]
		var hi: Vector3 = ranges["MAT_MotelSignCream"][1]
		assert_true(lo.z < -0.3 and hi.z > 0.3,
			"Les lletres MOTEL han d'anar a les dues cares del rètol")
		assert_true(lo.y > 3.0 and hi.y < 5.3,
			"Les lletres MOTEL han de quedar dins la marquesina")
	if ranges.has("MAT_Iron"):
		var lo: Vector3 = ranges["MAT_Iron"][0]
		assert_true(lo.y <= 0.02, "La torre d'acer ha de recolzar-se a la base del model")
	if ranges.has("MAT_LampWarm"):
		var hi: Vector3 = ranges["MAT_LampWarm"][1]
		assert_true(hi.x > 4.0, "Les bombetes càlides han d'arribar a les vores del rètol")
	inst.free()


func test_town_hall_steps_rise_towards_door() -> void:
	var inst := _load_raso(&"town_hall")
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(inst, meshes)
	var outer_top := -INF
	var inner_top := -INF
	for mi in meshes:
		for s in range(mi.mesh.get_surface_count()):
			var mat := mi.mesh.surface_get_material(s)
			if mat == null or String(mat.resource_name) != "MAT_ConcreteRaw":
				continue
			var verts: PackedVector3Array = mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
			for v in verts:
				var w := mi.transform * v
				if absf(w.x) > 3.0 or w.y > 0.6:
					continue
				if w.z > 11.0 and w.z < 11.45:
					outer_top = maxf(outer_top, w.y)
				elif w.z > 10.15 and w.z < 10.55:
					inner_top = maxf(inner_top, w.y)
	assert_true(outer_top > 0.0 and inner_top > outer_top + 0.2,
		"Els graons de l'ajuntament han de pujar cap a la porta (exterior %.2f, interior %.2f)" % [outer_top, inner_top])
	inst.free()


func test_town_hall_porch_columns_have_collision() -> void:
	# Les dues columnes del porxo de l'Ajuntament sobresurten de la caixa de
	# l'edifici; han de tenir col·lisió pròpia (fust i basament) alineada amb el GLB.
	var porch = load("res://scripts/raso_town_hall_porch.gd")
	assert_true(porch != null, "Falta el mòdul raso_town_hall_porch.gd")
	if porch == null:
		return
	var world_src := FileAccess.get_file_as_string("res://scripts/raso_world.gd")
	assert_contains(world_src, "TOWN_HALL_PORCH_SCRIPT.build_colliders",
		"_build_town_hall() ha d'afegir les col·lisions de les columnes del porxo")
	# Les caixes del mòdul han de coincidir amb els fusts i basaments del GLB
	# (`RB_TownHall`, porxo a z local +12,40 i columnes a x = ±2,55).
	var hall_inst := _load_raso(&"town_hall")
	var hall_meshes: Array[MeshInstance3D] = []
	_collect_meshes(hall_inst, hall_meshes)
	var raw_lo: Array[Vector3] = [Vector3(INF, INF, INF), Vector3(INF, INF, INF)]
	var raw_hi: Array[Vector3] = [Vector3(-INF, -INF, -INF), Vector3(-INF, -INF, -INF)]
	var base_lo: Array[Vector3] = [Vector3(INF, INF, INF), Vector3(INF, INF, INF)]
	var base_hi: Array[Vector3] = [Vector3(-INF, -INF, -INF), Vector3(-INF, -INF, -INF)]
	for mi in hall_meshes:
		for s in range(mi.mesh.get_surface_count()):
			var mat := mi.mesh.surface_get_material(s)
			if mat == null:
				continue
			var mat_name := String(mat.resource_name)
			if mat_name != "MAT_ConcreteRaw" and mat_name != "MAT_ConcreteDark":
				continue
			var verts: PackedVector3Array = mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
			for v in verts:
				var w: Vector3 = mi.transform * v
				if absf(w.z - float(porch.COLUMN_LOCAL_Z)) > 0.45:
					continue
				for i in range(2):
					if absf(w.x - float(porch.COLUMN_XS[i])) > 0.45:
						continue
					if mat_name == "MAT_ConcreteRaw":
						raw_lo[i] = Vector3(minf(raw_lo[i].x, w.x), minf(raw_lo[i].y, w.y), minf(raw_lo[i].z, w.z))
						raw_hi[i] = Vector3(maxf(raw_hi[i].x, w.x), maxf(raw_hi[i].y, w.y), maxf(raw_hi[i].z, w.z))
					else:
						base_lo[i] = Vector3(minf(base_lo[i].x, w.x), minf(base_lo[i].y, w.y), minf(base_lo[i].z, w.z))
						base_hi[i] = Vector3(maxf(base_hi[i].x, w.x), maxf(base_hi[i].y, w.y), maxf(base_hi[i].z, w.z))
	for i in range(2):
		var shaft_center := (raw_lo[i] + raw_hi[i]) * 0.5
		var base_center := (base_lo[i] + base_hi[i]) * 0.5
		assert_true(raw_hi[i].y > 4.5 and base_hi[i].y > 0.2,
			"Falta el fust o el basament de la columna %d al GLB de l'Ajuntament" % i)
		assert_true(absf(shaft_center.x - float(porch.COLUMN_XS[i])) < 0.05
			and absf(shaft_center.z - float(porch.COLUMN_LOCAL_Z)) < 0.05,
			"El fust %d del GLB no és on diu el mòdul de col·lisions" % i)
		assert_true(absf(shaft_center.y - float(porch.SHAFT_CENTER_Y)) < 0.05
			and absf(base_center.y - float(porch.BASE_CENTER_Y)) < 0.05,
			"L'alçada de la columna %d no coincideix amb la seva col·lisió" % i)
		var shaft_size := raw_hi[i] - raw_lo[i]
		var base_size := base_hi[i] - base_lo[i]
		assert_true(absf(shaft_size.x - porch.SHAFT_SIZE.x) < 0.02
			and absf(shaft_size.y - porch.SHAFT_SIZE.y) < 0.02
			and absf(shaft_size.z - porch.SHAFT_SIZE.z) < 0.02
			and absf(base_size.x - porch.BASE_SIZE.x) < 0.02
			and absf(base_size.y - porch.BASE_SIZE.y) < 0.02
			and absf(base_size.z - porch.BASE_SIZE.z) < 0.02,
			"Les mides de la columna %d del GLB no coincideixen amb la col·lisió" % i)
	hall_inst.free()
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
	var hall_center := Vector3(19.0, 0.0, -42.0)
	for i in range(porch.COLUMN_XS.size()):
		var side := "Oest" if i == 0 else "Est"
		var expected_x: float = hall_center.x + float(porch.COLUMN_XS[i])
		var expected_z: float = hall_center.z + float(porch.COLUMN_LOCAL_Z)
		var shaft := inst.find_child("ColisioColumnaAjuntament%sFust" % side, true, false) as StaticBody3D
		var base := inst.find_child("ColisioColumnaAjuntament%sBasament" % side, true, false) as StaticBody3D
		assert_true(shaft != null, "Falta la col·lisió del fust de la columna %s" % side)
		assert_true(base != null, "Falta la col·lisió del basament de la columna %s" % side)
		if shaft == null or base == null:
			continue
		assert_eq(shaft.collision_layer, 1, "La col·lisió del fust ha d'estar activa")
		assert_eq(base.collision_layer, 1, "La col·lisió del basament ha d'estar activa")
		assert_true(shaft.global_position.distance_to(
			Vector3(expected_x, porch.SHAFT_CENTER_Y, expected_z)) < 0.001,
			"Fust %s desplaçat: %s" % [side, shaft.global_position])
		assert_true(base.global_position.distance_to(
			Vector3(expected_x, porch.BASE_CENTER_Y, expected_z)) < 0.001,
			"Basament %s desplaçat: %s" % [side, base.global_position])
		var shaft_shapes := shaft.find_children("*", "CollisionShape3D", false, false)
		var base_shapes := base.find_children("*", "CollisionShape3D", false, false)
		assert_eq(shaft_shapes.size(), 1, "El fust %s ha de tenir una caixa de col·lisió" % side)
		assert_eq(base_shapes.size(), 1, "El basament %s ha de tenir una caixa de col·lisió" % side)
		if shaft_shapes.size() == 1:
			var box := (shaft_shapes[0] as CollisionShape3D).shape as BoxShape3D
			assert_true(box != null and box.size.is_equal_approx(porch.SHAFT_SIZE),
				"La caixa del fust %s ha de mesurar %s" % [side, porch.SHAFT_SIZE])
		if base_shapes.size() == 1:
			var box := (base_shapes[0] as CollisionShape3D).shape as BoxShape3D
			assert_true(box != null and box.size.is_equal_approx(porch.BASE_SIZE),
				"La caixa del basament %s ha de mesurar %s" % [side, porch.BASE_SIZE])
		# Les columnes queden per davant de la façana (z de l'edifici = -32).
		assert_true(shaft.global_position.z > hall_center.z + 10.0,
			"La col·lisió de la columna %s ha de ser al porxo, davant la façana" % side)


func test_house_wear_overlays_fit_on_facade() -> void:
	var rec := OverlayRecorder.new()
	var house := Node3D.new()
	rec.add_child(house)
	RasoWear.new(rec).dress_house(house, 1, true, 3.6)
	assert_gt(rec.calls.size(), 4, "La casa d'una planta ha de rebre les superposicions de desgast")
	for entry in rec.calls:
		var p: Vector3 = entry["pos"]
		assert_true(p.y < 3.6, "%s no pot quedar per sobre del sostre d'una planta (y=%.2f)" % [entry["asset"], p.y])
		assert_true(absf(p.z - RasoWear.HOUSE_FACADE_Z) < 0.02,
			"%s s'ha de muntar a la façana (z=%.2f)" % [entry["asset"], p.z])
	rec.free()
	var rec2 := OverlayRecorder.new()
	var house2 := Node3D.new()
	rec2.add_child(house2)
	RasoWear.new(rec2).dress_house(house2, 1, false, 7.2)
	var plate_found := false
	for entry in rec2.calls:
		if entry["asset"] == "repair_plate":
			plate_found = true
			assert_true(float(entry["pos"].y) > 6.5, "A dues plantes la xapa ha de seguir a la part alta")
	assert_true(plate_found, "La paleta 1 ha de portar la xapa de reparació")
	rec2.free()


func test_house_rooftop_fixtures_rest_on_roof_deck() -> void:
	# Els equips de coberta (unitat d'aire i dipòsit) han de recolzar sobre el
	# paviment de la terrassa, no quedar flotant per sobre.
	for alias in [&"house_1f", &"house_2f"]:
		var inst := _load_raso(alias)
		var meshes: Array[MeshInstance3D] = []
		_collect_meshes(inst, meshes)
		var roof_top := -INF
		var ac_bottom := INF
		for mi in meshes:
			for s in range(mi.mesh.get_surface_count()):
				var mat := mi.mesh.surface_get_material(s)
				var mat_name := String(mat.resource_name) if mat != null else ""
				if mat_name != "MAT_AsphaltRoof" and mat_name != "MAT_PaintedMetal":
					continue
				var verts: PackedVector3Array = mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
				for v in verts:
					if mat_name == "MAT_AsphaltRoof":
						roof_top = maxf(roof_top, v.y)
					else:
						ac_bottom = minf(ac_bottom, v.y)
		assert_true(roof_top > 0.0 and ac_bottom < INF, "%s ha de tenir coberta i equip de coberta" % alias)
		assert_true(ac_bottom <= roof_top + 0.02,
			"%s: l'equip de coberta flota (base %.2f, sostre %.2f)" % [alias, ac_bottom, roof_top])
		inst.free()


const CAR_WHEEL_RADIUS := 0.34
const CAR_WHEEL_X := 0.79
const CAR_WHEEL_HALF_WIDTH := 0.11
const CAR_WHEEL_AXIS_HEIGHT := 0.34
const CAR_AXLE_HALF_LENGTH := 1.32
const CAR_BODY_CLEARANCE := 0.01


func test_car_wheels_clear_of_body() -> void:
	# Les rodes han de quedar dins dels passos de roda, amb marge respecte de
	# la carrosseria (abans la caixa inferior les engolia i compartia cares).
	for entry in [[&"car", "MAT_CarBlue"], [&"car_wreck", "MAT_CarRust"]]:
		var alias: StringName = entry[0]
		var paint: String = entry[1]
		var inst := _load_raso(alias)
		var tire_verts: Array = _vertices_by_material(inst).get("MAT_Iron", [])
		assert_true(not tire_verts.is_empty(), "%s ha de tenir pneumàtics (MAT_Iron)" % alias)
		var body_tris := _triangles_by_material(inst, paint)
		body_tris.append_array(_triangles_by_material(inst, "MAT_Charcoal"))
		assert_gt(body_tris.size(), 0, "%s ha de tenir carrosseria" % alias)
		for x_sign in [-1.0, 1.0]:
			for z_sign in [-1.0, 1.0]:
				var wx: float = x_sign * CAR_WHEEL_X
				var wz: float = z_sign * CAR_AXLE_HALF_LENGTH
				assert_true(_has_tire_at(tire_verts, wx, wz),
					"%s ha de tenir pneumàtic a (%.2f, %.2f)" % [alias, wx, wz])
				var hits := 0
				for tri in body_tris:
					if _triangle_hits_wheel(tri as Array, wx, wz):
						hits += 1
				assert_eq(hits, 0,
					"%s: la carrosseria envaeix la roda de (%.2f, %.2f) (%d triangles)" % [
						alias, wx, wz, hits])
		inst.free()


func _triangles_by_material(inst: Node3D, mat_name: String) -> Array:
	var out: Array = []
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(inst, meshes)
	for mi in meshes:
		for s in range(mi.mesh.get_surface_count()):
			var mat := mi.mesh.surface_get_material(s)
			if mat == null or String(mat.resource_name) != mat_name:
				continue
			var arrays := mi.mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var idx = arrays[Mesh.ARRAY_INDEX]
			if idx != null and (idx as PackedInt32Array).size() > 0:
				var ids: PackedInt32Array = idx
				for i in range(0, ids.size(), 3):
					out.append([mi.transform * verts[ids[i]],
						mi.transform * verts[ids[i + 1]],
						mi.transform * verts[ids[i + 2]]])
			else:
				for i in range(0, verts.size(), 3):
					out.append([mi.transform * verts[i],
						mi.transform * verts[i + 1],
						mi.transform * verts[i + 2]])
	return out


func _has_tire_at(verts: Array, wx: float, wz: float) -> bool:
	for v in verts:
		var p := v as Vector3
		if absf(p.x - wx) <= CAR_WHEEL_HALF_WIDTH + 0.03 \
				and Vector2(p.z - wz, p.y - CAR_WHEEL_AXIS_HEIGHT).length() <= CAR_WHEEL_RADIUS + 0.03:
			return true
	return false


func _triangle_hits_wheel(tri: Array, wx: float, wz: float) -> bool:
	# Retalla el triangle a la franja X del pneumàtic i mesura la distància
	# mínima del seu polígon (en ZY) a l'eix de la roda.
	var half_w := CAR_WHEEL_HALF_WIDTH + CAR_BODY_CLEARANCE
	var poly: Array = [tri[0], tri[1], tri[2]]
	poly = _clip_poly_x(poly, wx - half_w, true)
	poly = _clip_poly_x(poly, wx + half_w, false)
	if poly.size() < 3:
		return false
	var pts := PackedVector2Array()
	for p in poly:
		var v := p as Vector3
		pts.append(Vector2(v.z - wz, v.y - CAR_WHEEL_AXIS_HEIGHT))
	if _point_in_convex_polygon(Vector2.ZERO, pts):
		return true
	var min_d := INF
	var n := pts.size()
	for i in range(n):
		var a := pts[i]
		var b := pts[(i + 1) % n]
		var ab := b - a
		var t := 0.0
		if ab.length_squared() > 1e-12:
			t = clampf((-a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		min_d = minf(min_d, (a + ab * t).length())
	return min_d <= CAR_WHEEL_RADIUS + CAR_BODY_CLEARANCE


func _clip_poly_x(poly: Array, bound: float, keep_greater: bool) -> Array:
	var out: Array = []
	var n := poly.size()
	for i in range(n):
		var a: Vector3 = poly[i]
		var b: Vector3 = poly[(i + 1) % n]
		var s := 1.0 if keep_greater else -1.0
		var da := (a.x - bound) * s
		var db := (b.x - bound) * s
		var ina := da >= 0.0
		var inb := db >= 0.0
		if ina:
			out.append(a)
		if ina != inb:
			out.append(a.lerp(b, da / (da - db)))
	return out


func _point_in_convex_polygon(p: Vector2, poly: PackedVector2Array) -> bool:
	var side := 0.0
	var n := poly.size()
	for i in range(n):
		var a := poly[i]
		var b := poly[(i + 1) % n]
		var cross := (b - a).cross(p - a)
		if absf(cross) < 1e-7:
			continue
		var s := 1.0 if cross > 0.0 else -1.0
		if side == 0.0:
			side = s
		elif s != side:
			return false
	return true


func test_raso_assets_performance_budget() -> void:
	# Revisió de rendiment dels GLB multi-superfície: pressupost de triangles i
	# superfícies per asset i del conjunt (cada superfície és un draw call).
	var total_tris := 0
	var pilot_tris := 0
	var pilot_surfaces := 0
	var total_surfaces := 0
	var total_meshes := 0
	var heaviest := ""
	var heaviest_tris := 0
	for alias in RasoAssets.MODELS.keys():
		var inst := _load_raso(alias)
		var meshes: Array[MeshInstance3D] = []
		_collect_meshes(inst, meshes)
		var asset_tris := 0
		var asset_surfaces := 0
		for mi in meshes:
			for s in range(mi.mesh.get_surface_count()):
				asset_surfaces += 1
				var arrays := mi.mesh.surface_get_arrays(s)
				var idx = arrays[Mesh.ARRAY_INDEX]
				if idx != null and (idx as PackedInt32Array).size() > 0:
					asset_tris += int((idx as PackedInt32Array).size() / 3)
				else:
					asset_tris += int((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3)
		assert_gt(asset_surfaces, 0, "%s ha de tenir superfícies" % alias)
		assert_true(asset_tris <= 15000, "%s té massa triangles (%d)" % [alias, asset_tris])
		assert_true(asset_surfaces <= 18, "%s té massa superfícies (%d)" % [alias, asset_surfaces])
		# Els recanvis de la zona pilot ocupen el lloc d'un model vell: tenen
		# pressupost propi i no se sumen al del kit.
		if RasoPilotZone.REPLACEMENTS.values().has(String(alias)) or alias in PILOT_EXTRAS:
			pilot_tris += asset_tris
			pilot_surfaces += asset_surfaces
		else:
			total_tris += asset_tris
			total_surfaces += asset_surfaces
		total_meshes += meshes.size()
		if asset_tris > heaviest_tris:
			heaviest_tris = asset_tris
			heaviest = String(alias)
		inst.free()
	assert_true(total_tris <= 160000, "El kit sencer té massa triangles (%d)" % total_tris)
	assert_true(pilot_tris <= 100000, "Els recanvis de la zona pilot tenen massa triangles (%d)" % pilot_tris)
	assert_true(pilot_surfaces <= 115, "Els recanvis de la zona pilot tenen massa superfícies (%d)" % pilot_surfaces)
	assert_true(total_surfaces <= 420, "El kit sencer té massa superfícies/draw calls (%d)" % total_surfaces)
	assert_eq(total_meshes, RasoAssets.MODELS.size(), "Cada GLB ha de ser una sola MeshInstance3D")
	assert_true(heaviest != "", "Hi ha d'haver un asset més pesat identificat (%s, %d tris)" % [heaviest, heaviest_tris])


func test_raso_materials_and_shader_present() -> void:
	for mat_name in RASO_MATERIALS:
		assert_true(RasoMaterialLibrary.DEFS.has(mat_name), "Falta el material '%s'" % mat_name)
		var m := RasoMaterialLibrary.get_material(mat_name)
		assert_true(m is ShaderMaterial, "'%s' ha de ser ShaderMaterial" % mat_name)
		if m is ShaderMaterial:
			assert_true((m as ShaderMaterial).get_shader_parameter("albedo_tex") != null,
				"'%s' sense albedo" % mat_name)
	for mat_name in SPECIAL_MATERIALS:
		var m2 := RasoMaterialLibrary.get_material(mat_name)
		assert_true(m2 is StandardMaterial3D, "'%s' ha de ser StandardMaterial3D" % mat_name)
		if m2 is StandardMaterial3D:
			assert_true((m2 as StandardMaterial3D).emission_enabled,
				"'%s' ha de ser emissiu" % mat_name)
	# Els materials compartits amb l'hospital es resolen des d'HeroMaterialLibrary.
	for shared in ["MAT_ConcreteRaw", "MAT_ConcreteDark", "MAT_Steel", "MAT_Rust", "MAT_GlassWindow"]:
		assert_true(RasoMaterialLibrary.get_material(shared) != null,
			"Falta el material compartit '%s'" % shared)


func test_trash_bag_pile_is_crinkled_tied_and_grounded() -> void:
	var inst := _load_raso(&"trash_bag")
	var verts := _vertices_by_material(inst)
	for mn in ["MAT_TrashBagBlack", "MAT_TrashBagGreen", "MAT_TrashBagDusty"]:
		assert_true(verts.has(mn), "La pila ha de tenir una bossa amb '%s'" % mn)
		if not verts.has(mn):
			continue
		var list: Array = verts[mn]
		assert_gt(list.size(), 800,
			"'%s' ha de tenir prou vèrtexs per als plecs i el nus" % mn)
		var lo := Vector3(INF, INF, INF)
		var hi := Vector3(-INF, -INF, -INF)
		for v in list:
			var p := v as Vector3
			lo = lo.min(p)
			hi = hi.max(p)
		var sz := hi - lo
		assert_true(sz.y > 0.30 and maxf(sz.x, sz.z) > 0.30,
			"'%s' ha de ser una bossa amb volum real (%.2f x %.2f x %.2f)" % [mn, sz.x, sz.y, sz.z])
	assert_true(verts.has("MAT_Paper"), "La pila ha de dur restes de paper escampat")
	var box := _aabb(inst)
	assert_true(box.size.x > 1.0 and box.size.x < 1.24,
		"Amplada de la pila dins d'un àmbit raonable (%.2f)" % box.size.x)
	assert_true(box.size.y > 0.60 and box.size.y < 0.78,
		"Alçada de la pila de bosses (%.2f)" % box.size.y)
	assert_true(box.size.z > 0.70 and box.size.z < 0.92,
		"Fons de la pila de bosses (%.2f)" % box.size.z)
	assert_true(absf(box.position.y) <= 0.03,
		"La pila ha de reposar a terra (min_y=%.3f)" % box.position.y)
	inst.free()


func test_town_hall_flag_is_big_tattered_and_wave_ready() -> void:
	var inst := _load_raso(&"town_hall_flag")
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(inst, meshes)
	assert_gt(meshes.size(), 0, "La bandera ha de tenir malla")
	var box := _aabb(inst)
	assert_gt(box.size.x, 3.5, "La bandera ha de ser gran (ample %.2f m)" % box.size.x)
	assert_gt(box.size.y, 2.0, "La bandera ha de ser gran (alt %.2f m)" % box.size.y)
	assert_true(absf(box.position.x) <= 0.08,
		"L'origen de la bandera ha de ser a la vora del pal (min_x=%.3f)" % box.position.x)
	var surfaces := {}
	var has_colors := false
	var total_tris := 0
	var corner_clear := true
	var least_grime := 1.0
	var most_grime := 0.0
	for mi in meshes:
		for s in range(mi.mesh.get_surface_count()):
			var mat := mi.mesh.surface_get_material(s)
			assert_true(mat != null, "La bandera no pot tenir superfícies sense material")
			if mat != null:
				surfaces[String(mat.resource_name)] = true
			var arrays := mi.mesh.surface_get_arrays(s)
			var cols = arrays[Mesh.ARRAY_COLOR]
			if cols != null and (cols as PackedColorArray).size() > 0:
				has_colors = true
				for col in cols as PackedColorArray:
					least_grime = minf(least_grime, col.g)
					most_grime = maxf(most_grime, col.g)
			var idx = arrays[Mesh.ARRAY_INDEX]
			if idx != null and (idx as PackedInt32Array).size() > 0:
				total_tris += int((idx as PackedInt32Array).size() / 3)
			else:
				total_tris += int((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3)
			for v in arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array:
				var lp: Vector3 = mi.transform * v
				if lp.x > box.position.x + box.size.x * 0.84 \
						and lp.y < box.position.y + box.size.y * 0.25:
					corner_clear = false
	assert_true(surfaces.has("MAT_TownFlagRed") and surfaces.has("MAT_TownFlagYellow"),
		"La bandera ha de tenir les franges vermella i groga")
	assert_true(has_colors, "La bandera ha de portar màscares de vèrtex (desgast brutícia)")
	assert_true(least_grime < 0.35 and most_grime > 0.45,
		"La brutícia de la bandera ha de variar (%.2f..%.2f)" % [least_grime, most_grime])
	assert_true(corner_clear, "El vol inferior de la bandera ha d'estar esquinçat, no ser un rectangle")
	assert_gt(total_tris, 800, "La tela ha d'estar subdividida per onejar amb el vèrtex shader")
	assert_true(total_tris <= 15000, "La bandera no ha de disparar el pressupost de triangles")
	inst.free()


func test_town_hall_flag_animates_with_shader_mode_4() -> void:
	var shader := FileAccess.get_file_as_string("res://shaders/hero_pbr_body.gdshaderinc")
	assert_contains(shader, "else if (sway_mode == 4)", "El shader ha de tenir el mode 4 de bandera")
	assert_contains(shader, "uniform float sway_length", "El mode 4 ha de ancorar la bandera al pal")
	var script = load("res://scripts/town_hall_flag.gd")
	assert_true(script != null, "Falta el script town_hall_flag.gd")
	var tree := Engine.get_main_loop() as SceneTree
	if script == null or tree == null:
		return
	var holder := Node3D.new()
	tree.root.add_child(holder)
	track(holder)
	var flag := RasoAssets.spawn(holder, "town_hall_flag", Vector3.ZERO)
	assert_true(flag != null, "RasoAssets ha de poder instanciar town_hall_flag")
	if flag == null:
		return
	flag.set_script(script)
	flag.call("apply_sway")
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(flag, meshes)
	var waving := 0
	for mi in meshes:
		for s in range(mi.mesh.get_surface_count()):
			var mat := mi.get_surface_override_material(s) as ShaderMaterial
			if mat == null:
				continue
			if int(mat.get_shader_parameter("sway_mode")) == 4:
				waving += 1
				assert_true(float(mat.get_shader_parameter("sway_strength")) > 0.1,
					"La bandera ha d'onejar amb força suficient")
				assert_true(float(mat.get_shader_parameter("sway_speed")) > 0.1,
					"La bandera ha de tenir velocitat d'ona")
				assert_true(absf(float(mat.get_shader_parameter("sway_length")) - 3.8) < 0.01,
					"L'ancoratge de l'ona ha de coincidir amb l'amplada de la bandera")
	assert_eq(waving, 2, "Les dues superfícies de la bandera han d'onejar en mode 4")
	var world_src := FileAccess.get_file_as_string("res://scripts/raso_world.gd")
	assert_contains(world_src, "\"town_hall_flag\"", "El món ha d'instanciar la bandera gran")
	assert_contains(world_src, "TOWN_HALL_FLAG_SCRIPT", "El món ha d'activar l'oneig de la bandera")


func test_gasolinera_and_motel_world_build_without_errors() -> void:
	# El món d'El Raso i l'interior del Motel han de construir-se amb els hero
	# sense errors d'instanciació ni models absents.
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	for path in ["res://scenes/raso.tscn", "res://scenes/motel.tscn"]:
		var ps := load(path) as PackedScene
		assert_true(ps != null, "No es pot carregar %s" % path)
		if ps == null:
			continue
		var inst := ps.instantiate()
		tree.root.add_child(inst)
		track(inst)
		assert_true(inst.get_node_or_null("World") != null, "%s ha de tenir World" % path)
		if path.contains("raso"):
			assert_true(inst.get_node_or_null("World/Mercat") != null,
				"El Raso ha de tenir el Mercat (gasolinera)")
			_assert_gasolinera_pumps_clear_of_island(inst)
			assert_true(inst.get_node_or_null("World/Motel") != null,
				"El Raso ha de tenir el Motel exterior")
			var town_door := inst.get_node_or_null("World/Ajuntament/PortaAjuntament") as Node3D
			var church_door := inst.get_node_or_null("World/Esglesia/PortaEsglesia") as Node3D
			assert_true(town_door != null and church_door != null,
				"Les portes de l'ajuntament i l'església han d'existir")
			var flag := inst.get_node_or_null("World/Ajuntament/BanderaAjuntament") as Node3D
			assert_true(flag != null, "L'ajuntament ha de tenir la bandera onejant al terrat")
			if flag != null:
				assert_true(flag.get_script() != null, "La bandera ha de dur el script d'oneig")
			if town_door != null:
				assert_true(absf(town_door.position.y - (1.4 + 0.48)) < 0.02,
					"La porta de l'ajuntament ha de recolzar sobre el replà dels graons")
			if church_door != null:
				assert_true(absf(church_door.position.y - (1.65 + 0.48)) < 0.02,
					"La porta de l'església ha de recolzar sobre el replà dels graons")
		var hero_count := _count_asset_nodes(inst)
		assert_gt(hero_count, 10, "%s ha d'instanciar assets hero de RasoAssets" % path)
		if path.contains("raso"):
			assert_gt(_count_named(inst, "Hero_RB_DampPatch"), 4, "El Raso ha de tenir humitats repartides")
			assert_gt(_count_named(inst, "Hero_RB_PeelPaintTeal"), 1, "El Raso ha de tenir pintura escrostonada")
			assert_gt(_count_named(inst, "Hero_RB_RepairMortar"), 2, "El Raso ha de tenir reparacions de formigó")
			assert_gt(_count_named(inst, "Hero_RB_MarketShelf"), 1, "El mercat ha de tenir prestatgeries")
			assert_gt(_count_named(inst, "Hero_RB_ProduceCrate"), 2, "El mercat ha de tenir caixes de gèneres")
		else:
			assert_gt(_count_named(inst, "Hero_RB_MotelRadiator"), 5, "Les sis habitacions han de tenir radiador")
			assert_gt(_count_named(inst, "Hero_RB_MotelNoticeBoard"), 1, "El passadís ha de tenir taulons d'anuncis")
			assert_gt(_count_named(inst, "Hero_RB_MotelTV"), 1, "El Motel ha de tenir televisors")


func _assert_gasolinera_pumps_clear_of_island(inst: Node3D) -> void:
	var market := inst.get_node_or_null("World/Mercat") as Node3D
	if market == null:
		return
	var slabs: Array[MeshInstance3D] = []
	for c in market.get_children():
		if c is MeshInstance3D:
			var mi := c as MeshInstance3D
			if mi.mesh is BoxMesh:
				var sz := (mi.mesh as BoxMesh).size
				if absf(sz.x - 1.9) < 0.05 and absf(sz.z - 3.8) < 0.05:
					slabs.append(mi)
	assert_eq(slabs.size(), 2, "Els dos sortidors han de tenir el seu illot de formigó")
	var pumps := market.find_children("RB_FuelPump", "MeshInstance3D", true, false)
	assert_eq(pumps.size(), 2, "La gasolinera ha de tenir dos sortidors RB_FuelPump")
	var tree := Engine.get_main_loop() as SceneTree
	for p in pumps:
		var pump := p as MeshInstance3D
		var m := pump.mesh
		var pump_top := -INF
		for s in range(m.get_surface_count()):
			var mat := pump.get_surface_override_material(s)
			if mat == null:
				mat = m.surface_get_material(s)
			if mat == null or String(mat.resource_name) != "MAT_ConcreteDark":
				continue
			var verts: PackedVector3Array = m.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
			for v in verts:
				pump_top = maxf(pump_top, (pump.global_transform * v).y)
		assert_true(pump_top > -INF, "El pedestal del sortidor ha de tenir formigó fosc")
		var slab: MeshInstance3D = null
		var best_d := 1e9
		for mi in slabs:
			var d := mi.global_position.distance_to(pump.global_position)
			if d < best_d:
				best_d = d
				slab = mi
		if slab == null:
			continue
		var box := (slab.mesh as BoxMesh).size
		var slab_top := slab.global_position.y + box.y * 0.5
		assert_true(absf(slab_top - pump_top) >= 0.001,
			"L'illot i el pedestal del sortidor no poden ser coplanars (%.4f vs %.4f)" % [slab_top, pump_top])
		assert_true(slab_top < pump_top,
			"L'illot ha de quedar per sota del pedestal del sortidor (%.3f < %.3f)" % [slab_top, pump_top])
		if tree == null:
			continue
		var tmp := Node3D.new()
		tree.root.add_child(tmp)
		var slab_copy := slab.duplicate() as MeshInstance3D
		slab_copy.transform = slab.global_transform
		tmp.add_child(slab_copy)
		var pump_copy := pump.duplicate() as MeshInstance3D
		pump_copy.transform = pump.global_transform
		tmp.add_child(pump_copy)
		var conflicts := ZfightGuard.find_conflicts(tmp, {"ignore_same_material": true, "max_conflicts": 10})
		assert_eq(conflicts.size(), 0,
			"Z-fighting entre l'illot i el sortidor a %s: %s" % [pump.global_position, conflicts])
		tmp.free()


func _vertices_by_material(inst: Node3D) -> Dictionary:
	var out := {}
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(inst, meshes)
	for mi in meshes:
		for s in range(mi.mesh.get_surface_count()):
			var mat := mi.mesh.surface_get_material(s)
			var key := String(mat.resource_name) if mat != null else ""
			if not out.has(key):
				out[key] = []
			var verts: PackedVector3Array = mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
			var list: Array = out[key]
			for v in verts:
				list.append(mi.transform * v)
	return out


func test_house_2f_balcony_railing_wraps_and_has_door() -> void:
	var inst := _load_raso(&"house_2f")
	var verts := _vertices_by_material(inst)
	# Barana: el passamà i el muntant lateral han d'arribar fins a la façana
	# (Godot z positiu cap al davant) a les dues bandes del balcó.
	var steel: Array = verts.get("MAT_Steel", [])
	for sign_x in [-1.0, 1.0]:
		var min_z := INF
		var max_z := -INF
		for v in steel:
			var p := v as Vector3
			if absf(p.x - sign_x * 3.68) < 0.09 and p.y > 3.7 and p.y < 5.3:
				min_z = minf(min_z, p.z)
				max_z = maxf(max_z, p.z)
		assert_true(min_z < 5.05 and max_z > 6.30,
			"La barana lateral (x=%.2f) ha d'anar del davant del balcó fins a la façana (z %.2f..%.2f)" % [sign_x * 3.68, min_z, max_z])
	# Porta practicable al balcó, recolzada sobre la llosa (y ≈ 3,81).
	var ochre: Array = verts.get("MAT_PaintOchre", [])
	var door_min_x := INF
	var door_max_x := -INF
	var door_min_y := INF
	var door_max_y := -INF
	for v in ochre:
		var p := v as Vector3
		door_min_x = minf(door_min_x, p.x)
		door_max_x = maxf(door_max_x, p.x)
		door_min_y = minf(door_min_y, p.y)
		door_max_y = maxf(door_max_y, p.y)
	assert_true(not ochre.is_empty(), "La casa de dues plantes ha de tenir porta al balcó")
	assert_true(door_min_x > -3.2 and door_max_x < -1.5,
		"La porta del balcó ha de quedar a la zona esquerra del balcó (x %.2f..%.2f)" % [door_min_x, door_max_x])
	assert_true(door_min_y <= 3.9 and door_max_y >= 5.9,
		"La porta del balcó ha de recollir des de la llosa fins a dalt (y %.2f..%.2f)" % [door_min_y, door_max_y])
	inst.free()


func test_motel_block_balcony_railing_wraps_the_ends() -> void:
	var inst := _load_raso(&"motel_block")
	var verts := _vertices_by_material(inst)
	var board: Array = verts.get("MAT_BoardConcrete", [])
	# Testera nord (x = -12,42): el muret de formigó arriba fins a la façana.
	var north_min_z := INF
	var north_max_z := -INF
	# Testera sud (x = +12,42): dos trams separats pel buit de l'escala.
	var south_outer := false
	var south_inner := false
	var south_in_gap := 0
	for v in board:
		var p := v as Vector3
		if p.y < 4.2 or p.y > 5.4:
			continue
		if p.x < -12.20 and p.x > -12.60:
			north_min_z = minf(north_min_z, p.z)
			north_max_z = maxf(north_max_z, p.z)
		elif p.x > 12.20 and p.x < 12.60:
			if p.z > 11.75 and p.z < 12.55:
				south_outer = true
			elif p.z > 9.85 and p.z < 10.40:
				south_inner = true
			elif p.z > 10.55 and p.z < 11.55:
				south_in_gap += 1
	assert_true(north_min_z < 10.15 and north_max_z > 12.25,
		"El tester nord del balcó ha d'anar del davant fins a la façana (z %.2f..%.2f)" % [north_min_z, north_max_z])
	assert_true(south_outer and south_inner,
		"El tester sud ha de tenir barana als dos costats del buit de l'escala")
	assert_eq(south_in_gap, 0, "El buit de l'escala al tester sud ha de quedar lliure de barana")
	inst.free()


func test_raso_exterior_grounded_and_bins_clear_of_cars() -> void:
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
	var bins: Array = []
	var bags: Array = []
	var dumpsters: Array = []
	var cars: Array = []
	var crowns: Array = []
	_collect_world_props(inst, bins, bags, dumpsters, cars, crowns)
	assert_gt(bins.size(), 3, "La plaça ha de tenir papereres")
	assert_gt(cars.size(), 5, "El Raso ha de tenir cotxes abandonats")
	# Cap paperera, bossa o contenidor dins l'empremta d'un cotxe.
	for bin in bins:
		for car in cars:
			var p: Vector3 = (bin as Node3D).global_position
			assert_false(_inside_footprint(car as Node3D, p, Vector2(1.05, 2.25), 0.45),
				"Paperera dins d'un cotxe a %s" % p)
	for bag in bags:
		for car in cars:
			var p: Vector3 = (bag as Node3D).global_position
			assert_false(_inside_footprint(car as Node3D, p, Vector2(1.05, 2.25), 0.40),
				"Bossa d'escombraries dins d'un cotxe a %s" % p)
	for dump in dumpsters:
		for car in cars:
			var p: Vector3 = (dump as Node3D).global_position
			assert_false(_inside_footprint(car as Node3D, p, Vector2(1.05, 2.25), 0.75),
				"Contenidor dins d'un cotxe a %s" % p)
	# El cotxe que abans era al tram nord del carrer ara ocupa la plaça lliure
	# de la fila est del pàrquing de l'hospital (4,5; −69), pla i recolzat a
	# la llosa del pàrquing com la resta de cotxes.
	var parking_car: Node3D = null
	for car in cars:
		var c := car as Node3D
		if absf(c.global_position.x - 4.5) < 0.2 and absf(c.global_position.z + 69.0) < 0.2:
			parking_car = c
	assert_true(parking_car != null,
		"Falta el cotxe del pàrquing de l'hospital a (4,5; -69)")
	if parking_car != null:
		var up := parking_car.global_transform.basis.y
		assert_true(up.y > 0.995,
			"El cotxe del pàrquing ha de reposar pla damunt la plataforma (up=%s)" % up)
		var terrain = load("res://scripts/raso_terrain.gd")
		var ground_y := float(terrain.height(parking_car.global_position.x,
			parking_car.global_position.z))
		assert_true(absf(parking_car.global_position.y - ground_y) < 0.05,
			"El cotxe del pàrquing ha d'estar a la cota del terreny pla (%.2f vs %.2f)" % [
				parking_car.global_position.y, ground_y])
	# Els blocs de coronació de les cases ruïnoses recolzen dins el muret i
	# no surten de l'amplada de la casa.
	assert_gt(crowns.size(), 2, "Hi ha d'haver cases ruïnoses amb coronació trencada")
	for crown in crowns:
		var cnode := crown as Node3D
		var house := cnode.get_parent() as Node3D
		var floors := int(house.get_meta("floors", 1))
		var h := 3.6 * float(floors)
		for child in cnode.get_children():
			if not (child is MeshInstance3D):
				continue
			var block := child as MeshInstance3D
			var local := house.to_local(block.global_position)
			var half_h := block.mesh.get_aabb().size.y * 0.5
			var bottom := local.y - half_h
			assert_true(absf(local.x) + 0.8 <= 4.6,
				"Bloc de coronació fora de l'amplada de la casa (x=%.2f)" % local.x)
			assert_true(bottom >= h + 0.55 and bottom <= h + 0.95,
				"Bloc de coronació flotant o despenjat (base %.2f, mur %.2f)" % [bottom, h])
	# La runa de l'hospital queda davant el mur del pàrquing, amb la base visible.
	var hospital := inst.get_node_or_null("World/HospitalGeneral") as Node3D
	assert_true(hospital != null, "L'hospital ha d'existir")
	if hospital != null:
		var piles: Array = []
		_collect_named_wrappers(hospital, "Hero_RB_RubbleChunks", piles)
		assert_eq(piles.size(), 2, "L'hospital ha de tenir dues piles de runa")
		for pile in piles:
			var pz: float = (pile as Node3D).global_position.z
			assert_true(pz > -55.5, "La runa de l'hospital ha de quedar davant el mur (z=%.1f)" % pz)


func test_hospital_exterior_windows_mounted_on_facades_and_clear_of_doors() -> void:
	# Cap finestra de cinta de l'Hospital General pot quedar flotant fora de
	# l'empremta ni tapar una porta de servei. Abans la segona columna de la
	# façana oest era a cz - 18 (sis metres al nord de l'edifici).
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
	var hospital := inst.get_node_or_null("World/HospitalGeneral") as Node3D
	assert_true(hospital != null, "L'hospital ha d'existir")
	if hospital == null:
		return
	var windows: Array = []
	_collect_asset_wrappers(hospital, "StripWindow", windows)
	assert_gt(windows.size(), 20, "L'exterior ha de tenir finestres de cinta")
	var consts: Dictionary = load("res://scripts/raso_world.gd").get_script_constant_map()
	var cx := float(consts.get("HOSPITAL_CX", 0.0))
	var cz := float(consts.get("HOSPITAL_CZ", 0.0))
	var w := float(consts.get("HOSPITAL_W", 0.0))
	var d := float(consts.get("HOSPITAL_D", 0.0))
	var h := float(consts.get("HOSPITAL_H", 0.0))
	var x0 := cx - w * 0.5
	var x1 := cx + w * 0.5
	var z0 := cz - d * 0.5
	var z1 := cz + d * 0.5
	var tol := 0.06
	# BH_StripWindow fa 5,90 x 2,18 m; el mig és a l'eix del pla de façana.
	var half_w := 2.95
	var half_h := 1.10
	var ground_y := 2.75
	var north_door_x := cx + 10.0  # sd_x d'HospitalExterior
	var east_door_z := -85.0       # edz d'HospitalExterior
	for node in windows:
		var win := node as Node3D
		var p := win.position
		var yaw := wrapf(win.rotation.y, -PI, PI)
		if absf(yaw) < 0.05:
			assert_true(absf(p.z - (z1 + 0.02)) < tol,
				"Finestra sud desplaçada del pla de façana (z=%.2f, node=%s, parent=%s)" % [
					p.z, win.get_path(), str(win.get_parent().get_path())])
			assert_true(p.x - half_w >= x0 - tol and p.x + half_w <= x1 + tol,
				"Finestra sud fora de l'empremta (x=%.2f)" % p.x)
		elif absf(absf(yaw) - PI) < 0.05:
			assert_true(absf(p.z - (z0 - 0.02)) < tol,
				"Finestra nord desplaçada del pla de façana (z=%.2f)" % p.z)
			assert_true(p.x - half_w >= x0 - tol and p.x + half_w <= x1 + tol,
				"Finestra nord fora de l'empremta (x=%.2f)" % p.x)
			if absf(p.y - ground_y) < 0.05:
				var door_left := north_door_x - 0.8
				var door_right := north_door_x + 0.8
				assert_false(p.x - half_w < door_right and p.x + half_w > door_left,
					"Finestra nord tapiant la porta de servei (x=%.2f)" % p.x)
		elif absf(yaw - PI * 0.5) < 0.05:
			assert_true(absf(p.x - (x1 + 0.02)) < tol,
				"Finestra est desplaçada del pla de façana (x=%.2f)" % p.x)
			assert_true(p.z - half_w >= z0 - tol and p.z + half_w <= z1 + tol,
				"Finestra est fora de l'empremta (z=%.2f)" % p.z)
			if absf(p.y - ground_y) < 0.05:
				var door_z0 := east_door_z - 0.75
				var door_z1 := east_door_z + 0.75
				assert_false(p.z - half_w < door_z1 and p.z + half_w > door_z0,
					"Finestra est tapiant la porta de servei (z=%.2f)" % p.z)
		elif absf(yaw + PI * 0.5) < 0.05:
			assert_true(absf(p.x - (x0 - 0.02)) < tol,
				"Finestra oest desplaçada del pla de façana (x=%.2f)" % p.x)
			assert_true(p.z - half_w >= z0 - tol and p.z + half_w <= z1 + tol,
				"Finestra oest fora de l'empremta (z=%.2f)" % p.z)
		else:
			assert_true(false, "Finestra amb gir inesperat %.2f rad" % yaw)
		assert_true(p.y - half_h >= -tol and p.y + half_h <= h + tol,
			"Finestra fora de l'alçada del mur (y=%.2f)" % p.y)


func _collect_asset_wrappers(node: Node, needle: String, out: Array) -> void:
	# Els germans repetits es reanomenen (@Node3D@...), així que no ens podem
	# refiar del nom del wrapper: ens guiem pel metacamp `fib_asset` i pel
	# nom del GLB fill.
	if node is Node3D and bool(node.get_meta(&"fib_asset", false)) \
			and _descendant_named(node, needle):
		out.append(node)
		return
	for c in node.get_children():
		_collect_asset_wrappers(c, needle, out)


func _descendant_named(node: Node, needle: String) -> bool:
	for c in node.get_children():
		if String(c.name).contains(needle) or _descendant_named(c, needle):
			return true
	return false


func _inside_footprint(prop: Node3D, point: Vector3, half: Vector2, margin: float) -> bool:
	var local := prop.global_transform.affine_inverse() * point
	return absf(local.x) < half.x + margin and absf(local.z) < half.y + margin


func _is_wrapper(node: Node3D) -> bool:
	var parent := node.get_parent()
	return parent == null or String(parent.name) != String(node.name)


func _collect_world_props(node: Node, bins: Array, bags: Array, dumpsters: Array,
		cars: Array, crowns: Array) -> void:
	if node is Node3D:
		var n3 := node as Node3D
		var nm := String(n3.name)
		if _is_wrapper(n3):
			match nm:
				"Hero_RB_TrashBin":
					bins.append(n3)
				"Hero_RB_TrashBag":
					bags.append(n3)
				"Hero_RB_Dumpster":
					dumpsters.append(n3)
				"Hero_RB_CarSedan", "Hero_RB_CarWreck", "Hero_RB_CarSaloon", "Hero_RB_CarSaloonWreck":
					cars.append(n3)
		if nm == "CoronacioTrencada":
			crowns.append(n3)
	for c in node.get_children():
		_collect_world_props(c, bins, bags, dumpsters, cars, crowns)


func _collect_named_wrappers(node: Node, target: String, out: Array) -> void:
	if node is Node3D and String(node.name) == target and _is_wrapper(node as Node3D):
		out.append(node)
	for c in node.get_children():
		_collect_named_wrappers(c, target, out)


func _count_asset_nodes(node: Node) -> int:
	var total := 0
	if node is Node3D and String(node.name).begins_with("Hero_"):
		total += 1
	for child in node.get_children():
		total += _count_asset_nodes(child)
	return total


func _count_named(node: Node, target: String) -> int:
	# Els wrappers de RasoAssets i l'arrel del GLB comparteixen nom: només
	# comptem el wrapper (el pare no té el mateix nom).
	var total := 0
	if String(node.name) == target:
		var parent := node.get_parent()
		if parent == null or String(parent.name) != target:
			total += 1
	for child in node.get_children():
		total += _count_named(child, target)
	return total


func _collect_meshes(node: Node, out: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append(node as MeshInstance3D)
	for c in node.get_children():
		_collect_meshes(c, out)
