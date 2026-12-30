@tool
extends McpTestSuite
## Mercat d'El Raso i contenidors nous: pressupost, parades que s'obren i es
## tanquen de debò, botí i pas lliure davant de les portes de les fàbriques.

const PILOT := preload("res://scripts/raso_pilot_zone.gd")
const CATALOG := preload("res://scripts/loot_prop_catalog.gd")
## Àlies -> triangles màxims.
const BUDGET := {
	"service_canopy": 7000, "service_shop": 6000, "price_totem": 7000, "pump_sixties": 3000,
	"stall_canvas": 27000, "stall_goods": 24000, "stall_folded": 2500, "shelf_goods": 25000, "crate_produce": 14000,
	"string_lights": 3500,
	"dumpster_steel": 4000, "drum_steel": 2000, "crate_slats": 2500, "container_box": 6000,
}
## Diferència de planta admesa entre el model vell i el nou (m).
const SIZE_TOLERANCE := 0.45


func suite_name() -> String:
	return "raso_market"


func test_new_models_have_materials_and_budget() -> void:
	for alias in BUDGET:
		var model := RasoAssets.make(alias)
		assert_true(model != null, "No es pot carregar %s" % alias)
		if model == null:
			continue
		var tris := 0
		for raw in model.find_children("*", "MeshInstance3D", true, false):
			var mi := raw as MeshInstance3D
			for i in range(mi.mesh.get_surface_count()):
				tris += (mi.mesh.surface_get_arrays(i)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
				assert_true(mi.get_surface_override_material(i) != null, "%s: material sense definir: %s" % [
					alias, mi.mesh.surface_get_material(i).resource_name])
		assert_true(tris > 100 and tris <= BUDGET[alias], "%s té %d triangles" % [alias, tris])
		model.free()


func test_replacements_keep_the_footprint_of_the_old_props() -> void:
	for old in ["gas_canopy", "gas_shop", "gas_totem", "fuel_pump", "market_stall", "market_shelf",
			"produce_crate", "dumpster", "barrel", "crate", "container"]:
		var before := RasoAssets.make(old)
		var after := RasoAssets.make(PILOT.asset_for(old))
		var a := MansionAssets.local_aabb(before).size
		var b := MansionAssets.local_aabb(after).size
		assert_true(absf(a.x - b.x) < SIZE_TOLERANCE and absf(a.z - b.z) < SIZE_TOLERANCE, "%s canvia de mida: %s -> %s" % [old, a, b])
		before.free()
		after.free()


func test_new_containers_keep_their_loot() -> void:
	for old in ["dumpster", "crate", "container"]:
		var before: Dictionary = CATALOG.profile_for(&"raso", old)
		assert_false(before.is_empty(), "%s ha de tenir botí" % old)
		assert_eq(CATALOG.profile_for(&"raso", PILOT.asset_for(old)), before, "%s ha de conservar el botí" % old)


func test_static_batcher_skips_dynamic_nodes() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var root := Node3D.new()
	tree.root.add_child(root)
	track(root)
	var marked := Node3D.new()
	marked.set_meta(StaticBatcher.DYNAMIC_META, true)
	root.add_child(marked)
	var mat := StandardMaterial3D.new()
	for parent in [marked, marked, root, root]:
		var mi := MeshInstance3D.new()
		mi.mesh = BoxMesh.new()
		mi.material_override = mat
		parent.add_child(mi)
	StaticBatcher.bake(root)
	for mi in marked.get_children():
		assert_true((mi as MeshInstance3D).visible, "Una peça marcada no s'ha de fusionar")


func test_stalls_really_open_and_close() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var inst := (load("res://scenes/raso.tscn") as PackedScene).instantiate()
	tree.root.add_child(inst)
	track(inst)
	var market := inst.get_node("World/Mercat")
	var shown := 0
	var hidden := 0
	for child in market.get_children():
		if child.has_meta(StaticBatcher.DYNAMIC_META):
			if (child as Node3D).visible:
				shown += 1
			else:
				hidden += 1
	assert_eq([shown, hidden], [3, 3], "Tres parades: o muntades o plegades, mai totes dues alhora")
	# Cap contenidor davant de les portes d'oficines de les fàbriques.
	var doors: Array = []
	for raw in inst.find_children("*", "Node3D", true, false):
		if raw is Door and String(inst.get_path_to(raw)).contains("PoligonIndustrial"):
			doors.append((raw as Node3D).global_position)
	assert_eq(doors.size(), 3, "Les tres fàbriques tenen porta")
	for raw in inst.find_children("Hero_RB_DumpsterSteel*", "Node3D", true, false):
		for door in doors:
			assert_gt((raw as Node3D).global_position.distance_to(door), 3.5, "Un contenidor tapa la porta d'una fàbrica")
