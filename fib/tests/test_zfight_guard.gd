@tool
extends McpTestSuite
## Guardià de z-fighting: comprova que el detector `ZfightGuard` funciona i
## que les peces generades d'El Raso (bolards, carrers, vores, voreres,
## passos d'aigua i llosanes del passeig) no tenen cap cara coplanar entre
## materials diferents, com el conflicte que feien abans els casquets dels
## bolards.

const RASO_SCENE := "res://scenes/raso.tscn"
const GUARD := preload("res://scripts/zfight_guard.gd")


func suite_name() -> String:
	return "zfight_guard"


func _box(parent: Node3D, box_name: String, size: Vector3, pos: Vector3,
		mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = box_name
	mi.mesh = MeshFactory.box(size)
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func test_detector_catches_coplanar_different_materials() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var root := Node3D.new()
	root.name = "ZfightTestRoot"
	tree.root.add_child(root)
	track(root)
	var mat_a := StandardMaterial3D.new()
	mat_a.albedo_color = Color(0.8, 0.8, 0.8)
	var mat_b := StandardMaterial3D.new()
	mat_b.albedo_color = Color(0.2, 0.2, 0.2)
	var a := _box(root, "A", Vector3(1, 0.2, 1), Vector3(0, 0, 0), mat_a)
	var b := _box(root, "B", Vector3(1, 0.2, 1), Vector3(0, 0, 0), mat_b)
	var conflicts: Array = GUARD.find_conflicts(root, {"ignore_same_material": true})
	assert_gt(conflicts.size(), 0,
		"Dos cubs amb materials diferents al mateix pla han de detectar-se")
	# El mateix material sí que s'ignora amb l'opció per defecte...
	var same_mat: Array = GUARD.find_conflicts(root, {"ignore_same_material": true})
	assert_gt(same_mat.size(), 0, "La prova anterior ha de continuar detectant conflicte")
	var b2 := _box(root, "C", Vector3(1, 0.2, 1), Vector3(5, 0, 0), mat_a)
	var c := _box(root, "D", Vector3(1, 0.2, 1), Vector3(5, 0, 0), mat_a)
	assert_true(b2 != null and c != null, "Els cubs de prova s'han de crear")
	var same_only := Node3D.new()
	same_only.name = "SameMatOnly"
	root.add_child(same_only)
	_box(same_only, "E", Vector3(1, 0.2, 1), Vector3(0, 0, 0), mat_a)
	_box(same_only, "F", Vector3(1, 0.2, 1), Vector3(0, 0, 0), mat_a)
	assert_eq(GUARD.find_conflicts(same_only, {"ignore_same_material": true}).size(), 0,
		"Dos cubs del mateix material no compten com a conflicte de textures")
	assert_gt(GUARD.find_conflicts(same_only, {"ignore_same_material": false}).size(), 0,
		"Amb ignore_same_material=false també s'han de veure")
	# Si se separa en alçada i és més estret (com el casquet encastat del bolard)
	# no queda cap cara al mateix pla, tampoc les laterals.
	b.position.y += 0.02
	b.scale = Vector3(0.9, 1.0, 0.9)
	var separated: Array = GUARD.find_conflicts(root, {"ignore_same_material": true})
	assert_eq(separated.size(), 0,
		"Dos materials a plans diferents no han de donar conflicte (resten %d)" % separated.size())
	a.queue_free()


func test_bollards_have_no_coplanar_faces() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var packed := load(RASO_SCENE) as PackedScene
	if packed == null:
		assert_true(false, "No es pot carregar raso.tscn")
		return
	var inst := packed.instantiate()
	tree.root.add_child(inst)
	track(inst)
	var bollards := inst.get_node_or_null("World/Carreteres/PasseigPeatonal/Bolards") as Node3D
	assert_true(bollards != null, "Falta el node Bolards del passeig")
	if bollards == null:
		return
	var conflicts: Array = GUARD.find_conflicts(bollards, {
		"ignore_same_material": false, "max_conflicts": 10})
	assert_eq(conflicts.size(), 0,
		"Els bolards no poden tenir cares coplanars entre el cos i el casquet: %s" % str(
			conflicts[0] if not conflicts.is_empty() else ""))


func test_generated_streets_and_promenade_have_no_material_conflicts() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var packed := load(RASO_SCENE) as PackedScene
	if packed == null:
		assert_true(false, "No es pot carregar raso.tscn")
		return
	var inst := packed.instantiate()
	tree.root.add_child(inst)
	track(inst)
	var roads := inst.get_node_or_null("World/Carreteres") as Node3D
	assert_true(roads != null, "Falta el node Carreteres")
	if roads == null:
		return
	# S'exclouen els bancs (models hero de Blender amb detalls propis).
	var conflicts: Array = GUARD.find_conflicts(roads, {
		"ignore_same_material": true,
		"exclude_names": ["Bancs"],
		"max_conflicts": 12,
	})
	var first: Dictionary = conflicts[0] if not conflicts.is_empty() else {}
	assert_eq(conflicts.size(), 0,
		"Hi ha cares coplanars entre materials diferents als carrers o al passeig: %s" % str(first))
