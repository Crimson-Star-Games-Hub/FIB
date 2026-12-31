extends McpTestSuite
## Ombres simplificades de les peces pesants i retrats que no gasten tancats.


func suite_name() -> String:
	return "shadow_proxy"


func _heavy_piece() -> MeshInstance3D:
	var sphere := SphereMesh.new()
	sphere.radial_segments = 64
	sphere.rings = 32
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sphere.get_mesh_arrays())
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	return mi


func test_heavy_piece_casts_a_simpler_shadow_with_the_same_silhouette() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var world := Node3D.new()
	tree.root.add_child(world)
	track(world)
	var piece := _heavy_piece()
	world.add_child(piece)
	assert_eq(ShadowProxy.apply(world), 1, "La peça pesant ha de tenir ombra simplificada")
	var proxy := piece.get_node_or_null(ShadowProxy.NODE_NAME) as MeshInstance3D
	assert_true(proxy != null, "Falta la malla d'ombra")
	if proxy == null:
		return
	assert_eq(piece.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "La peça no ha de fer ombra dues vegades")
	assert_eq(proxy.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY, "L'ombra no s'ha de veure")
	assert_eq(proxy.mesh.get_surface_count(), 1, "L'ombra ha de ser un sol draw call")
	var before := StaticBatcher.triangle_count(piece.mesh)
	var after := StaticBatcher.triangle_count(proxy.mesh)
	assert_true(after < before * 0.6, "L'ombra ha de ser més senzilla (%d de %d)" % [after, before])
	var gap := (proxy.mesh.get_aabb().size - piece.mesh.get_aabb().size).abs()
	assert_true(maxf(gap.x, maxf(gap.y, gap.z)) <= ShadowProxy.MAX_ERROR * 3.0, "La silueta no pot canviar (%s)" % gap)


func test_pieces_with_own_state_are_left_alone() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var world := Node3D.new()
	tree.root.add_child(world)
	track(world)
	var dynamic := _heavy_piece()
	dynamic.set_meta(StaticBatcher.DYNAMIC_META, true)
	var ranged := _heavy_piece()
	ranged.visibility_range_end = 20.0
	var silent := _heavy_piece()
	silent.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for piece in [dynamic, ranged, silent]:
		world.add_child(piece)
	assert_eq(ShadowProxy.apply(world), 0, "No s'han de tocar peces dinàmiques, amb LOD propi o sense ombra")


func test_closed_portraits_are_not_rendered() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var preview := CharacterPreview.new()
	tree.root.add_child(preview)
	track(preview)
	var viewport := preview.get_node_or_null("PreviewViewport") as SubViewport
	assert_true(viewport != null, "Falta el viewport del retrat")
	if viewport == null:
		return
	assert_eq(viewport.render_target_update_mode, SubViewport.UPDATE_ALWAYS, "Obert s'ha de dibuixar")
	preview.hide()
	assert_eq(viewport.render_target_update_mode, SubViewport.UPDATE_DISABLED, "Tancat no s'ha de dibuixar")
	preview.show()
	assert_eq(viewport.render_target_update_mode, SubViewport.UPDATE_ALWAYS, "En tornar-lo a obrir s'ha de dibuixar")
