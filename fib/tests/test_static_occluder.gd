@tool
extends McpTestSuite
## Proves dels oclusors automàtics i de les malles pesants al `StaticBatcher`.

func suite_name() -> String:
	return "static_occluder"


func _world() -> Node3D:
	var root := Node3D.new()
	track(root)
	(Engine.get_main_loop() as SceneTree).root.add_child(root)
	return root


func _piece(root: Node3D, mesh: Mesh, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = StandardMaterial3D.new()
	mi.position = pos
	root.add_child(mi)
	return mi


func test_only_big_solid_boxes_occlude() -> void:
	var root := _world()
	assert_true(StaticOccluder.is_occluder(
		_piece(root, MeshFactory.box(Vector3(4, 3, 0.2)), Vector3.ZERO)), "Una paret tapa")
	assert_true(StaticOccluder.is_occluder(
		_piece(root, MeshFactory.beveled_box(Vector3(4, 3, 0.2), 0.02), Vector3.ZERO)),
		"Una paret bisellada també tapa")
	assert_false(StaticOccluder.is_occluder(
		_piece(root, MeshFactory.box(Vector3(4, 0.2, 0.2)), Vector3.ZERO)), "Una motllura no tapa")
	assert_false(StaticOccluder.is_occluder(
		_piece(root, MeshFactory.sphere(3.0), Vector3.ZERO)), "Una esfera no és una caixa")


func test_bake_creates_occluder_inside_walls() -> void:
	var root := _world()
	_piece(root, MeshFactory.box(Vector3(4, 3, 0.2)), Vector3(0, 1.5, 0))
	_piece(root, MeshFactory.box(Vector3(4, 3, 0.2)), Vector3(8, 1.5, 0))
	StaticBatcher.bake(root)
	var node := root.get_node_or_null(StaticOccluder.NODE_NAME) as OccluderInstance3D
	assert_true(node != null, "La fusió ha de crear l'oclusor")
	if node == null:
		return
	var vertices := node.occluder.get_vertices()
	assert_eq(vertices.size(), 16, "Vuit vèrtexs per paret")
	for v in vertices:
		assert_true(absf(v.z) < 0.1 and v.y > 0.0 and v.y < 3.0,
			"L'oclusor ha de quedar dins la paret")
		assert_true(v.x < 2.0 or v.x > 6.0, "El pas entre parets ha de quedar lliure")


func test_large_exteriors_have_no_occluder() -> void:
	var root := _world()
	_piece(root, MeshFactory.box(Vector3(4, 3, 0.2)), Vector3.ZERO)
	_piece(root, MeshFactory.box(Vector3(4, 3, 0.2)),
		Vector3(StaticOccluder.MAX_WORLD_EXTENT + 10.0, 0, 0))
	StaticBatcher.bake(root)
	assert_true(root.get_node_or_null(StaticOccluder.NODE_NAME) == null,
		"Un exterior gran no ha de pagar oclusors")


func test_heavy_meshes_keep_their_own_lods() -> void:
	var sphere := SphereMesh.new()
	sphere.radial_segments = 64
	sphere.rings = 48
	var heavy := ArrayMesh.new()
	heavy.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sphere.get_mesh_arrays())
	assert_true(StaticBatcher.is_heavy_mesh(heavy), "La malla de prova ha de ser pesada")
	var root := _world()
	var mi := _piece(root, heavy, Vector3.ZERO)
	assert_eq(StaticBatcher.bake(root), 0, "Una malla pesada no s'ha de fusionar")
	assert_false(mi.is_queued_for_deletion(), "La malla pesada s'ha de conservar")
