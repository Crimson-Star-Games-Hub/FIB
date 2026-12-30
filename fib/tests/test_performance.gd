@tool
extends McpTestSuite
## Proves de les optimitzacions de render: fusió de geometria estàtica,
## política d'ombres, cau de malles i cau de textures procedurals.

const StaticBatcherScript := preload("res://scripts/static_batcher.gd")
const WORLDS := [
	"res://scripts/art_deco_builder.gd",
	"res://scripts/game_world.gd",
	"res://scripts/raso_world.gd",
	"res://scripts/ajuntament_world.gd",
	"res://scripts/bunker_world.gd",
	"res://scripts/clavegueram_world.gd",
	"res://scripts/catacumbes_world.gd",
	"res://scripts/esglesia_world.gd",
	"res://scripts/motel_world.gd",
	"res://scripts/casa_raso_world.gd",
	"res://scripts/factory_world.gd",
	"res://scripts/platja_naufragi_world.gd",
]
const SCENES := [
	"res://scenes/main.tscn",
	"res://scenes/game.tscn",
	"res://scenes/raso.tscn",
	"res://scenes/ajuntament.tscn",
	"res://scenes/casa_raso.tscn",
	"res://scenes/esglesia.tscn",
	"res://scenes/motel.tscn",
	"res://scenes/fabrica_conserves.tscn",
	"res://scenes/fabrica_hierros.tscn",
	"res://scenes/fabrica_textiles.tscn",
	"res://scenes/platja_naufragi.tscn",
]


func suite_name() -> String:
	return "performance"


func test_batcher_merges_same_material() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	var root := Node3D.new()
	track(root)
	tree.root.add_child(root)
	var mat := StandardMaterial3D.new()
	var originals: Array[MeshInstance3D] = []
	for i in range(3):
		var mi := MeshInstance3D.new()
		mi.mesh = MeshFactory.box(Vector3(1, 1, 1))
		mi.material_override = mat
		mi.position = Vector3(float(i) * 2.0, 0.0, 0.0)
		root.add_child(mi)
		originals.append(mi)
	var other := MeshInstance3D.new()
	other.mesh = MeshFactory.box(Vector3(1, 1, 1))
	other.material_override = StandardMaterial3D.new()
	root.add_child(other)
	originals.append(other)

	var merged := StaticBatcherScript.bake(root)
	assert_eq(merged, 2, "Cada material ha de tenir una sola malla fusionada")
	var batches: Array[Node] = []
	for child in root.get_children():
		if child is MeshInstance3D and String(child.name).begins_with("StaticBatch"):
			batches.append(child)
	assert_eq(batches.size(), 2, "Han de quedar dues malles fusionades")
	for mi in originals:
		assert_true(mi.is_queued_for_deletion(), "Les malles originals s'han d'eliminar")
	var first := batches[0] as MeshInstance3D
	assert_true(first.mesh != null and first.mesh.get_aabb().size.x >= 5.0,
		"La malla fusionada ha de cobrir les tres caixes")



func test_batcher_splits_multisurface_mesh_by_material() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	var root := Node3D.new()
	track(root)
	tree.root.add_child(root)
	var mat_a := StandardMaterial3D.new()
	mat_a.resource_name = "TestA"
	var mat_b := StandardMaterial3D.new()
	mat_b.resource_name = "TestB"
	var mesh := ArrayMesh.new()
	for i in range(2):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_normal(Vector3.UP)
		st.set_color(Color(1.0, 0.5, 0.25, 1.0))
		st.add_vertex(Vector3(0, 0, 0))
		st.add_vertex(Vector3(1, 0, 0))
		st.add_vertex(Vector3(0, 0, 1))
		st.commit(mesh)
		mesh.surface_set_material(i, mat_a if i == 0 else mat_b)
	var originals: Array[MeshInstance3D] = []
	for i in range(2):
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.position = Vector3(float(i) * 2.0, 0.0, 0.0)
		root.add_child(mi)
		originals.append(mi)
	var merged := StaticBatcherScript.bake(root)
	assert_eq(merged, 2, "Una malla de dues superfícies s'ha de separar en dos lots per material")
	for mi in originals:
		assert_true(mi.is_queued_for_deletion(),
			"La malla multi-superfície original s'ha d'eliminar després de fusionar-la")
	var batches: Array[MeshInstance3D] = []
	for child in root.get_children():
		if child is MeshInstance3D and String(child.name).begins_with("StaticBatch"):
			batches.append(child as MeshInstance3D)
	assert_eq(batches.size(), 2, "Han de quedar dos StaticBatch")
	for batch in batches:
		assert_eq(batch.mesh.get_surface_count(), 1, "Cada lot ha de tenir una sola superfície")
		var arrays := batch.mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		assert_eq(verts.size(), 6, "Cada lot ha de contenir les dues instàncies (6 vèrtexs)")
		var colors = arrays[Mesh.ARRAY_COLOR]
		assert_true(colors != null and (colors as PackedColorArray).size() == 6,
			"Els colors de vèrtex de desgast s'han de conservar en fusionar")


func test_batcher_skips_mesh_with_transparent_surface() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	var root := Node3D.new()
	track(root)
	tree.root.add_child(root)
	var opaque := StandardMaterial3D.new()
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var mesh := ArrayMesh.new()
	for i in range(2):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_normal(Vector3.UP)
		st.set_color(Color(1, 1, 1, 1))
		st.add_vertex(Vector3(0, 0, 0))
		st.add_vertex(Vector3(1, 0, 0))
		st.add_vertex(Vector3(0, 0, 1))
		st.commit(mesh)
		mesh.surface_set_material(i, opaque if i == 0 else glass)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	root.add_child(mi)
	var merged := StaticBatcherScript.bake(root)
	assert_eq(merged, 0, "Una malla amb una superfície translúcida no s'ha de fusionar")
	assert_false(mi.is_queued_for_deletion(), "La malla amb vidre ha de romandre intacta")


func test_batcher_skips_scripted_subtrees() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	var root := Node3D.new()
	track(root)
	tree.root.add_child(root)
	var door := preload("res://scripts/door.gd").new()
	door.name = "PortaTest"
	root.add_child(door)
	var visual := MeshInstance3D.new()
	visual.mesh = MeshFactory.box(Vector3(1, 1, 1))
	visual.material_override = StandardMaterial3D.new()
	door.add_child(visual)

	StaticBatcherScript.bake(root)
	assert_true(is_instance_valid(visual), "La malla d'una porta no s'ha de fusionar")
	assert_false(visual.is_queued_for_deletion(), "La porta conserva el seu fill visual")
	assert_true(door.get_child_count() > 0, "El subarbre amb script ha de quedar intacte")


func test_batcher_chunks_geometry_by_cells() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	var root := Node3D.new()
	track(root)
	tree.root.add_child(root)
	var mat := StandardMaterial3D.new()
	for i in range(2):
		var mi := MeshInstance3D.new()
		mi.mesh = MeshFactory.box(Vector3(2, 2, 2))
		mi.material_override = mat
		mi.position = Vector3(float(i) * 200.0, 0.0, 0.0)
		root.add_child(mi)
	# Llindar de consolidació 0: força la partició per cel·les.
	var merged := StaticBatcherScript.bake(root, 64.0, 0)
	assert_eq(merged, 2,
		"Dues peces del mateix material a cel·les diferents s'han de separar")
	var batches: Array[MeshInstance3D] = []
	for child in root.get_children():
		if child is MeshInstance3D and String(child.name).begins_with("StaticBatch"):
			batches.append(child as MeshInstance3D)
	assert_eq(batches.size(), 2, "Han de quedar dos lots espacials")
	if batches.size() == 2:
		assert_true(batches[0].position.distance_to(batches[1].position) > 100.0,
			"Cada lot ha de viure al centre de la seva cel·la")
		for b in batches:
			assert_true(b.mesh.get_aabb().size.x <= 2.5,
				"L'AABB local de cada lot ha d'estar ajustada a la cel·la")


func test_batcher_consolidates_light_materials() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	var root := Node3D.new()
	track(root)
	tree.root.add_child(root)
	var mat := StandardMaterial3D.new()
	for i in range(2):
		var mi := MeshInstance3D.new()
		mi.mesh = MeshFactory.box(Vector3(2, 2, 2))
		mi.material_override = mat
		mi.position = Vector3(float(i) * 200.0, 0.0, 0.0)
		root.add_child(mi)
	# Amb un llindar alt, un material lleuger es torna a fusionar en un sol lot.
	var merged := StaticBatcherScript.bake(root, 64.0, 100000)
	assert_eq(merged, 1,
		"Un material lleuger escampat per cel·les s'ha de fusionar en un sol lot")
	var batch: MeshInstance3D = null
	for child in root.get_children():
		if child is MeshInstance3D and String(child.name).begins_with("StaticBatch"):
			batch = child as MeshInstance3D
	assert_true(batch != null and batch.mesh != null and batch.mesh.get_aabb().size.x > 100.0,
		"El lot consolidat ha de cobrir les dues peces")


func test_batcher_respects_visibility_range_nodes() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	var root := Node3D.new()
	track(root)
	tree.root.add_child(root)
	var lod := MeshInstance3D.new()
	lod.mesh = MeshFactory.box(Vector3(2, 2, 2))
	lod.material_override = StandardMaterial3D.new()
	lod.visibility_range_end = 30.0
	root.add_child(lod)
	var merged := StaticBatcherScript.bake(root)
	assert_eq(merged, 0,
		"Una malla amb visibility_range propi no s'ha de fusionar")
	assert_false(lod.is_queued_for_deletion(),
		"La malla amb LOD per distància ha de romandre intacta")
	assert_true(StaticBatcherScript.has_visibility_range(lod),
		"has_visibility_range ha de detectar el rang de visibilitat")
	lod.visibility_range_end = 0.0
	assert_false(StaticBatcherScript.has_visibility_range(lod),
		"Una malla normal no té rang de visibilitat")


func test_small_decor_does_not_cast_shadows() -> void:
	var small := MeshInstance3D.new()
	small.mesh = MeshFactory.box(Vector3(0.15, 0.2, 0.3))
	var big := MeshInstance3D.new()
	big.mesh = MeshFactory.box(Vector3(2.0, 2.0, 2.0))
	var wide_but_thin := MeshInstance3D.new()
	wide_but_thin.mesh = MeshFactory.box(Vector3(4.0, 0.05, 0.05))
	for piece in [small, big, wide_but_thin]:
		(Engine.get_main_loop() as SceneTree).root.add_child(piece)
	assert_false(StaticBatcherScript.should_cast_shadow(small),
		"El decorat petit no ha de projectar ombra")
	assert_true(StaticBatcherScript.should_cast_shadow(big),
		"Una peça gran ha de projectar ombra")
	assert_false(StaticBatcherScript.should_cast_shadow(wide_but_thin),
		"Una motllura llarga i prima no ha de projectar ombra")
	small.free()
	big.free()
	wide_but_thin.free()


func test_mesh_cache_reuses_identical_pieces() -> void:
	var a := MeshFactory.beveled_box(Vector3(1.2, 0.4, 2.5), 0.03)
	var b := MeshFactory.beveled_box(Vector3(1.2, 0.4, 2.5), 0.03)
	assert_true(is_same(a, b), "Dues caixes iguals han de compartir la mateixa malla")
	var box_a := MeshFactory.box(Vector3(3.0, 1.0, 2.0))
	var box_b := MeshFactory.box(Vector3(3.0, 1.0, 2.0))
	assert_true(is_same(box_a, box_b), "Les caixes simples també s'han de compartir")
	var cyl_a := MeshFactory.cylinder(0.4, 2.0, 20)
	var cyl_b := MeshFactory.cylinder(0.4, 2.0, 20)
	assert_true(is_same(cyl_a, cyl_b), "Els cilindres s'han de compartir")


func test_noise_textures_are_shared() -> void:
	var a := MaterialFactory.make_material(Color(0.8, 0.2, 0.1), 0.6, 0.0, 0.5, 2.0, 4242)
	var b := MaterialFactory.make_material(Color(0.1, 0.2, 0.8), 0.6, 0.0, 0.5, 2.0, 4242)
	assert_true(is_same(a.albedo_texture, b.albedo_texture),
		"Els materials amb la mateixa llavor han de compartir l'albedo de soroll")
	assert_true(is_same(a.normal_texture, b.normal_texture),
		"També han de compartir el normal map procedural")
	assert_false(is_same(a, b), "Els materials en si han de continuar sent independents")


func test_scenes_use_one_directional_shadow_split() -> void:
	for path in SCENES:
		var text := FileAccess.get_file_as_string(path)
		assert_contains(text, "directional_shadow_mode = 0",
			"%s ha de fer servir una sola cascada d'ombra" % path)
		assert_contains(text, "directional_shadow_max_distance = 45.0",
			"%s ha de limitar l'abast de les ombres" % path)


func test_worlds_batch_static_geometry() -> void:
	for path in WORLDS:
		var text := FileAccess.get_file_as_string(path)
		assert_contains(text, "static_batcher.gd", "%s ha d'usar el fusionador" % path)
		assert_contains(text, "bake_deferred(self)", "%s ha de fusionar la seva geometria" % path)
	for path in ["res://scripts/prop_dresser.gd", "res://scripts/pack_prop_dresser.gd"]:
		var text := FileAccess.get_file_as_string(path)
		assert_contains(text, "apply_shadow_policy(self)",
			"%s ha d'aplicar la política d'ombres als props" % path)


## Una malla sense índexs (les caixes bisellades) fusionada amb una d'indexada
## ha de conservar tots els triangles: abans desapareixia del dibuix.
func test_batch_keeps_meshes_without_indices() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var world := Node3D.new()
	tree.root.add_child(world)
	var material := MaterialFactory.make_stone(Color(0.5, 0.5, 0.5))
	var expected := 0
	for mesh in [MeshFactory.box(Vector3(1.0, 1.0, 1.0)), MeshFactory.beveled_box(Vector3(1.0, 2.0, 1.0), 0.02)]:
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = material
		world.add_child(mi)
		expected += StaticBatcher._surface_tri_count(mesh, 0)
	assert_eq(StaticBatcher.bake(world), 1, "Les dues peces han de quedar en un sol lot")
	var merged := world.get_node("StaticBatch0") as MeshInstance3D
	assert_eq(StaticBatcher._surface_tri_count(merged.mesh, 0), expected,
		"El lot ha de conservar els triangles de totes les peces")
	world.queue_free()
