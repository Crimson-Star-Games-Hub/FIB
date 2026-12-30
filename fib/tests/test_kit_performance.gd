@tool
extends McpTestSuite
## Proves de pressupost de rendiment dels kits multi-superfície de les
## catacumbes (22 GLB) i de les fàbriques bessones (52 GLB): triangles,
## superfícies i materials per asset, i límits després de la revisió.
## Els límits de les fàbriques són els del kit refet el 2026-12-30: amb els
## nivells de detall de Godot, les naus queden entre 0,5 i 0,8 M de triangles.

const CAT_MAX_TRIS := 170000
const CAT_MAX_SURFACES := 110
const CAT_MAX_ASSET_TRIS := 37000
const FB_MAX_TRIS := 520000
const FB_MAX_SURFACES := 520
const FB_MAX_ASSET_TRIS := 29000
const FB_MAX_ASSET_SURFACES := 22


func suite_name() -> String:
	return "kit_performance"


func _stats_kit(models: Dictionary, root: String) -> Array:
	var rows: Array = []
	for alias in models.keys():
		var ps := load(root + String(models[alias]) + ".glb") as PackedScene
		var inst := ps.instantiate()
		var out := {"alias": String(alias), "tris": 0, "surfaces": 0}
		_walk(inst, out)
		inst.free()
		rows.append(out)
	return rows


func _walk(node: Node, out: Dictionary) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		var mesh := (node as MeshInstance3D).mesh
		out.surfaces += mesh.get_surface_count()
		for i in range(mesh.get_surface_count()):
			var arr := mesh.surface_get_arrays(i)
			var idx = arr[Mesh.ARRAY_INDEX]
			if idx != null and (idx as PackedInt32Array).size() > 0:
				out.tris += (idx as PackedInt32Array).size() / 3
			else:
				var v = arr[Mesh.ARRAY_VERTEX]
				if v != null:
					out.tris += (v as PackedVector3Array).size() / 3
	for c in node.get_children():
		_walk(c, out)


func test_catacumbes_kit_budget() -> void:
	var rows := _stats_kit(CatacumbesAssets.MODELS, CatacumbesAssets.ROOT)
	assert_eq(rows.size(), 22, "El kit de catacumbes ha de tenir 22 GLB")
	var total_tris := 0
	var total_surf := 0
	for r in rows:
		var t := int(r["tris"])
		var s := int(r["surfaces"])
		assert_gt(t, 0, "%s ha de tenir triangles" % r["alias"])
		assert_true(t <= CAT_MAX_ASSET_TRIS, "%s supera el límit de triangles (%d > %d)" % [r["alias"], t, CAT_MAX_ASSET_TRIS])
		assert_true(s <= 10, "%s supera el límit de superfícies (%d)" % [r["alias"], s])
		total_tris += t
		total_surf += s
		if String(r["alias"]) == "ossuary_pile":
			assert_true(t <= 37000, "CT_OssuaryPile ha de quedar optimitzat (ara %d tris)" % t)
		if String(r["alias"]) == "bone_stack":
			assert_true(t <= 9000, "CT_BoneStack ha de quedar optimitzat (ara %d tris)" % t)
	assert_true(total_tris <= CAT_MAX_TRIS, "Catacumbes supera el pressupost de triangles (%d > %d)" % [total_tris, CAT_MAX_TRIS])
	assert_true(total_surf <= CAT_MAX_SURFACES, "Catacumbes supera el pressupost de superfícies (%d > %d)" % [total_surf, CAT_MAX_SURFACES])


func test_factories_kit_budget() -> void:
	var rows := _stats_kit(FactoryAssets.MODELS, FactoryAssets.ROOT)
	assert_eq(rows.size(), 52, "El kit de fàbriques ha de tenir 52 GLB")
	var total_tris := 0
	var total_surf := 0
	for r in rows:
		var t := int(r["tris"])
		var s := int(r["surfaces"])
		assert_gt(t, 0, "%s ha de tenir triangles" % r["alias"])
		assert_true(t <= FB_MAX_ASSET_TRIS, "%s supera el límit de triangles (%d > %d)" % [r["alias"], t, FB_MAX_ASSET_TRIS])
		assert_true(s <= FB_MAX_ASSET_SURFACES, "%s supera el límit de superfícies (%d)" % [r["alias"], s])
		total_tris += t
		total_surf += s
		if String(r["alias"]) == "spool_rack":
			assert_true(t <= 29000, "FB_SpoolRack ha de quedar optimitzat (ara %d tris)" % t)
	assert_true(total_tris <= FB_MAX_TRIS, "Fàbriques supera el pressupost de triangles (%d > %d)" % [total_tris, FB_MAX_TRIS])
	assert_true(total_surf <= FB_MAX_SURFACES, "Fàbriques supera el pressupost de superfícies (%d > %d)" % [total_surf, FB_MAX_SURFACES])
	var decayed := [&"conveyor_stalled", &"labeler_stalled", &"hydraulic_press_stalled",
		&"cut_saw_stalled", &"can_tray_spilled", &"crate_open_cans",
		&"crate_open_parts", &"spool_rack_tipped", &"cardboard_collapsed", &"scrap_pile"]
	for alias in decayed:
		assert_true(FactoryAssets.MODELS.has(alias), "Falta la variant de desgast '%s'" % alias)
