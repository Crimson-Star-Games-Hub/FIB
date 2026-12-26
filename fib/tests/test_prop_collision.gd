@tool
extends McpTestSuite
## Col·lisions automàtiques de props (`PropCollision`): tot objecte amb prou
## entitat física ha de bloquejar el pas, i les peces petites o planes
## (ampolles, llaunes, catifes, quadres, marques de terra) han de quedar
## travessables. També comprova que els constructors i els dressers hi passin.

const PropCollisionScript := preload("res://scripts/prop_collision.gd")
const WorldBuilderScript := preload("res://scripts/world_builder.gd")
const PROP_DRESSER := "res://scripts/prop_dresser.gd"
const PACK_DRESSER := "res://scripts/pack_prop_dresser.gd"


func suite_name() -> String:
	return "prop_collision"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func test_small_objects_are_passable() -> void:
	# Ampolla de cervesa, llauna i maó petit.
	assert_false(PropCollisionScript.is_solid_size(Vector3(0.08, 0.25, 0.08)),
		"Una ampolla no ha de bloquejar el pas")
	assert_false(PropCollisionScript.is_solid_size(Vector3(0.12, 0.14, 0.12)),
		"Una llauna no ha de bloquejar el pas")
	assert_false(PropCollisionScript.is_solid_size(Vector3(0.25, 0.12, 0.12)),
		"Un maó petit no ha de bloquejar el pas")


func test_flat_surfaces_are_passable() -> void:
	# Catifa gran i marca viària: molt amples però primes.
	assert_false(PropCollisionScript.is_solid_size(Vector3(3.0, 0.02, 2.0)),
		"Una catifa no ha de bloquejar el pas")
	assert_false(PropCollisionScript.is_solid_size(Vector3(4.0, 0.012, 0.3)),
		"Una marca de terra no ha de bloquejar el pas")
	# Vorada de 10 cm: s'ha de poder trepitjar, no pot fer de paret invisible.
	assert_false(PropCollisionScript.is_solid_size(Vector3(2.2, 0.1, 152.0)),
		"Una vorada baixa no ha de bloquejar el pas")
	# Graó de 16 cm: sí que ha de tenir col·lisió perquè s'hi pugui pujar.
	assert_true(PropCollisionScript.is_solid_size(Vector3(1.4, 0.16, 0.45)),
		"Un graó ha de tenir col·lisió")


func test_furniture_is_solid() -> void:
	assert_true(PropCollisionScript.is_solid_size(Vector3(0.6, 0.9, 0.6)),
		"Una cadira ha de tenir col·lisió")
	assert_true(PropCollisionScript.is_solid_size(Vector3(1.8, 0.7, 3.8)),
		"Un cotxe ha de tenir col·lisió")
	assert_true(PropCollisionScript.is_solid_size(Vector3(0.9, 2.1, 0.6)),
		"Un armari ha de tenir col·lisió")


func test_add_box_creates_one_static_body() -> void:
	var root := Node3D.new()
	track(root)
	var body: StaticBody3D = PropCollisionScript.add_box(root,
		Vector3(1.0, 1.0, 1.0), Vector3(0.0, 0.5, 0.0))
	assert_true(body is StaticBody3D, "La caixa sòlida ha de crear un StaticBody3D")
	if body != null:
		assert_eq(body.position, Vector3(0.0, 0.5, 0.0), "El collider ha d'anar a la posició de la peça")
		var shapes := body.find_children("*", "CollisionShape3D", true, false)
		assert_eq(shapes.size(), 1, "Hi ha d'haver una sola forma de col·lisió")
		if shapes.size() == 1:
			assert_true((shapes[0] as CollisionShape3D).shape is BoxShape3D,
				"La forma ha de ser una caixa")


func test_add_box_skips_small_object() -> void:
	var root := Node3D.new()
	track(root)
	var body := PropCollisionScript.add_box(root, Vector3(0.1, 0.2, 0.1))
	assert_true(body == null, "Una peça petita no ha de generar collider")
	assert_eq(root.get_child_count(), 0, "No s'hi ha d'afegir cap node")


func test_prop_collision_uses_box_or_trunk() -> void:
	var root := Node3D.new()
	track(root)
	# Un moble qualsevol: collider de caixa que cobreix l'AABB.
	var chair := Node3D.new()
	chair.name = "Chair"
	root.add_child(chair)
	var body: StaticBody3D = PropCollisionScript.add_for_prop(chair,
		AABB(Vector3(-0.3, 0.0, -0.3), Vector3(0.6, 0.9, 0.6)), "chair.fbx")
	assert_true(body is StaticBody3D, "El moble ha de rebre col·lisió")
	if body != null:
		var shape := body.get_child(0) as CollisionShape3D
		assert_true(shape != null and shape.shape is BoxShape3D,
			"El moble ha de fer servir una caixa")

	# Un arbre: només el tronc ha de bloquejar, no tota la copa.
	var tree := Node3D.new()
	tree.name = "Tree"
	root.add_child(tree)
	var trunk: StaticBody3D = PropCollisionScript.add_for_prop(tree,
		AABB(Vector3(-2.0, 0.0, -2.0), Vector3(4.0, 6.0, 4.0)), "trees/tree04.fbx")
	assert_true(trunk is StaticBody3D, "L'arbre ha de tenir col·lisió")
	if trunk != null:
		var shape := trunk.get_child(0) as CollisionShape3D
		assert_true(shape != null and shape.shape is CylinderShape3D,
			"L'arbre ha de fer servir un cilindre de tronc")


func test_prop_collision_skips_carpet_and_decal() -> void:
	var root := Node3D.new()
	track(root)
	var carpet := Node3D.new()
	root.add_child(carpet)
	var c := PropCollisionScript.add_for_prop(carpet,
		AABB(Vector3(-2.0, 0.0, -1.5), Vector3(4.0, 0.02, 3.0)), "Large Props/carpet_mp_1.glb")
	assert_true(c == null, "Una catifa no ha de generar collider")
	var painting := Node3D.new()
	root.add_child(painting)
	var p := PropCollisionScript.add_for_prop(painting,
		AABB(Vector3(-0.8, 0.0, -0.05), Vector3(1.6, 1.2, 0.1)), "Small Props/painting_1.glb")
	assert_true(p == null, "Un quadre no ha de generar collider")


func test_world_builder_boxes_get_collision_automatically() -> void:
	var root := Node3D.new()
	track(root)
	var builder: WorldBuilder = WorldBuilderScript.new(root)
	builder.mesh_box(Vector3(1.0, 1.0, 1.0), Vector3(0.0, 0.5, 0.0), null)
	var bodies := root.find_children("*", "StaticBody3D", true, false)
	assert_eq(bodies.size(), 1, "Una caixa decorativa gran ha de generar collider")
	builder.mesh_box(Vector3(0.1, 0.2, 0.1), Vector3(3.0, 0.1, 0.0), null)
	var after := root.find_children("*", "StaticBody3D", true, false)
	assert_eq(after.size(), bodies.size(), "Una caixa petita no ha de generar collider")


func test_world_builder_does_not_duplicate_inside_solid_body() -> void:
	var root := Node3D.new()
	track(root)
	var builder: WorldBuilder = WorldBuilderScript.new(root)
	var solid := builder.solid_box(Vector3(2.0, 2.0, 2.0), Vector3(0.0, 1.0, 0.0), null)
	assert_true(solid is StaticBody3D, "El solid_box ha de ser un StaticBody3D")
	var nested := solid.find_children("*", "StaticBody3D", true, false)
	assert_eq(nested.size(), 0, "La malla interior no ha de duplicar el collider")


func test_dressers_call_the_shared_collision_helper() -> void:
	assert_contains(_read_text(PROP_DRESSER), "PropCollision.add_for_prop",
		"Els props importats de la mansió han de rebre col·lisió")
	assert_contains(_read_text(PACK_DRESSER), "PropCollision.add_for_prop",
		"Els props dels packs de cada zona han de rebre col·lisió")
