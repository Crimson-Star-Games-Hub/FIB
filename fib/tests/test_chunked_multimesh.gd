@tool
extends McpTestSuite
## Proves de `ChunkedMultiMesh`: lots espacials amb el node centrat a la cel·la,
## rangs de visibilitat per LOD i modes d'ombra (inclòs SHADOWS_ONLY).

const ChunkedScript := preload("res://scripts/chunked_multimesh.gd")


func suite_name() -> String:
	return "chunked_multimesh"


func _entries_far_apart() -> Array:
	return [
		[Transform3D(Basis(), Vector3(50.0, 0.0, 10.0)), Color.WHITE],
		[Transform3D(Basis(), Vector3(52.0, 0.0, 10.0)), Color.WHITE],
		[Transform3D(Basis(), Vector3(54.0, 0.0, 10.0)), Color.WHITE],
		[Transform3D(Basis(), Vector3(-50.0, 0.0, 10.0)), Color.RED],
	]


func test_build_splits_cells_and_recenters_origins() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var parent := Node3D.new()
	track(parent)
	tree.root.add_child(parent)
	var mesh: Mesh = MeshFactory.box(Vector3(1, 1, 1))
	var levels := [{
		"mesh": mesh,
		"suffix": "LOD0",
		"range_begin": 0.0,
		"range_end": 40.0,
		"cast_shadow": GeometryInstance3D.SHADOW_CASTING_SETTING_ON,
	}]
	var nodes := ChunkedScript.build(parent, "Test", _entries_far_apart(), 40.0, levels,
		{"species": "prova"})
	assert_eq(nodes.size(), 2, "Tres instàncies juntes i una llunyana han de fer dues cel·les")
	if nodes.size() != 2:
		return
	var counts := {}
	for node in nodes:
		var cell: Vector2i = node.get_meta("chunk")
		counts[cell] = int(counts.get(cell, 0)) + node.multimesh.instance_count
		var expected_center := Vector3((float(cell.x) + 0.5) * 40.0, 0.0,
			(float(cell.y) + 0.5) * 40.0)
		assert_true(node.position.is_equal_approx(expected_center),
			"El node de la cel·la ha d'estar centrat a la cel·la")
		var positions: PackedVector3Array = node.get_meta("instance_positions")
		assert_eq(positions.size(), node.multimesh.instance_count,
			"Les metadades han de guardar les posicions del món")
		assert_eq(String(node.get_meta("species")), "prova",
			"Les metadades extra s'han de copiar al node")
		assert_eq(node.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_ON,
			"El mode d'ombra del nivell s'ha d'aplicar")
		assert_eq(String(node.name), "Test_%d_%d_LOD0" % [cell.x, cell.y],
			"El nom ha d'incloure la cel·la i el sufix del nivell")
	assert_eq(int(counts.get(Vector2i(1, 0), 0)), 3, "La cel·la (1,0) ha de tenir 3 arbres")
	assert_eq(int(counts.get(Vector2i(-2, 0), 0)), 1, "La cel·la (-2,0) ha de tenir 1 arbre")


func test_levels_set_ranges_and_shadow_modes() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var parent := Node3D.new()
	track(parent)
	tree.root.add_child(parent)
	var mesh: Mesh = MeshFactory.box(Vector3(1, 1, 1))
	var entries := [[Transform3D(Basis(), Vector3(5.0, 0.0, 5.0)), Color.WHITE]]
	var levels := [
		{"mesh": mesh, "suffix": "Proper", "range_begin": 0.0, "range_end": 58.0,
			"cast_shadow": GeometryInstance3D.SHADOW_CASTING_SETTING_OFF},
		{"mesh": mesh, "suffix": "Mig", "range_begin": 50.0, "range_end": 118.0,
			"cast_shadow": GeometryInstance3D.SHADOW_CASTING_SETTING_OFF},
		{"mesh": mesh, "suffix": "Ombra", "range_begin": 0.0, "range_end": 58.0,
			"cast_shadow": GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY},
		{"mesh": mesh, "suffix": "Llunya", "range_begin": 110.0, "range_end": 0.0,
			"cast_shadow": GeometryInstance3D.SHADOW_CASTING_SETTING_OFF},
	]
	var nodes := ChunkedScript.build(parent, "Arbres_pine", entries, 40.0, levels)
	assert_eq(nodes.size(), 4, "Cada nivell de detall ha de generar el seu node")
	var by_suffix := {}
	for node in nodes:
		by_suffix[String(node.name).get_slice("_", 4)] = node
	assert_eq(by_suffix.size(), 4, "Han d'existir els quatre nivells")
	var proper := by_suffix.get("Proper") as MultiMeshInstance3D
	var near := by_suffix.get("Mig") as MultiMeshInstance3D
	var shadow := by_suffix.get("Ombra") as MultiMeshInstance3D
	var far := by_suffix.get("Llunya") as MultiMeshInstance3D
	if proper == null or near == null or shadow == null or far == null:
		assert_true(false, "Falten nodes de LOD")
		return
	assert_eq(proper.visibility_range_begin, 0.0, "El LOD0 comença a 0")
	assert_eq(proper.visibility_range_end, 58.0, "El LOD0 acaba a 58 m")
	assert_eq(proper.get_meta("lod_level"), 0, "El LOD0 és el nivell 0")
	assert_eq(proper.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"El LOD0 visible no projecta ombra: la delega a Ombra")
	assert_eq(near.visibility_range_begin, 50.0, "El LOD1 comença a 50 m")
	assert_eq(near.visibility_range_end, 118.0, "El LOD1 acaba a 118 m")
	assert_eq(shadow.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY,
		"El lot Ombra només s'ha de dibuixar a la passada d'ombres")
	assert_eq(shadow.visibility_range_end, 58.0, "Ombra només cobreix la distància del LOD0")
	assert_eq(far.visibility_range_begin, 110.0, "El LOD2 comença a 110 m")
	assert_eq(far.visibility_range_end, 0.0, "El LOD2 no té límit final")
	assert_eq(far.get_meta("lod_level"), 3, "El LOD2 és el quart nivell creat")


func test_build_handles_empty_inputs_and_null_meshes() -> void:
	var parent := Node3D.new()
	track(parent)
	var mesh: Mesh = MeshFactory.box(Vector3(1, 1, 1))
	var levels := [{"mesh": mesh, "suffix": "LOD0", "cast_shadow": 0}]
	assert_eq(ChunkedScript.build(null, "X", [[Transform3D(), Color.WHITE]], 40.0, levels).size(),
		0, "Sense pare no s'ha de crear res")
	assert_eq(ChunkedScript.build(parent, "X", [], 40.0, levels).size(),
		0, "Sense instàncies no s'ha de crear res")
	assert_eq(ChunkedScript.build(parent, "X", [[Transform3D(), Color.WHITE]], 40.0, []).size(),
		0, "Sense nivells no s'ha de crear res")
	var none := ChunkedScript.build(parent, "X", [[Transform3D(), Color.WHITE]], 40.0,
		[{"mesh": null, "suffix": "Buit", "cast_shadow": 0}])
	assert_eq(none.size(), 0, "Un nivell sense malla s'ha d'ometre")
	parent.free()
