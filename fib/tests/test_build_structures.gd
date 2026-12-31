@tool
extends McpTestSuite
## Peces d'estructura del sistema de construcció (`BuildStructures`): mides,
## obertures lliures, col·lisions, unions entre peces i cost de dibuixar-les.

const ALIASES := [&"wall", &"wall_half", &"wall_door", &"wall_window", &"floor_platform",
	&"stairs", &"ramp", &"column", &"railing", &"counter_wood"]
const MAX_SURFACES := 4
const MAX_TRIANGLES := 6000
## Marge per al relleu de taulons i claus.
const SIZE_MARGIN := 0.006
const GRID := 0.25
## El que pot pujar el jugador d'un pas (`Player.STEP_UP_HEIGHT`).
const STEP_UP := 0.6


func suite_name() -> String:
	return "build_structures"


func _holder() -> Node3D:
	var root := Node3D.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(root)
	track(root)
	return root


func _meshes(node: Node) -> Array:
	return node.find_children("*", "MeshInstance3D", true, false)


func _bounds(piece: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for mi in _meshes(piece):
		var box: AABB = (mi as MeshInstance3D).transform * (mi as MeshInstance3D).get_aabb()
		out = box if first else out.merge(box)
		first = false
	return out


## Caixes de col·lisió reals, en coordenades de la peça.
func _collision(piece: Node3D) -> Array[AABB]:
	var out: Array[AABB] = []
	for node in piece.find_children("*", "CollisionShape3D", true, false):
		var col := node as CollisionShape3D
		assert_true(col.get_parent() is StaticBody3D, "La col·lisió ha de penjar d'un StaticBody3D")
		if col.shape is BoxShape3D:
			var size := (col.shape as BoxShape3D).size
			out.append((col.get_parent() as Node3D).transform * col.transform * AABB(-size * 0.5, size))
	return out


func _shape_of(piece: Node3D) -> BuildShape:
	var shape := BuildShape.new()
	shape.read(piece)
	return shape


func test_all_pieces_spawn_with_their_size() -> void:
	for alias in ALIASES:
		assert_true(BuildStructures.aliases().has(alias), "Falta la peça %s" % alias)
	for alias in BuildStructures.aliases():
		var piece := BuildStructures.spawn(_holder(), alias)
		assert_true(piece != null, "%s no surt" % alias)
		if piece == null:
			continue
		assert_true(bool(piece.get_meta(&"fib_asset", false)), "%s ha de portar la marca fib_asset" % alias)
		var size: Vector3 = BuildStructures.SIZES[alias]
		var box := _bounds(piece)
		var ideal := AABB(Vector3(-size.x * 0.5, 0.0, -size.z * 0.5), size)
		assert_true(ideal.grow(SIZE_MARGIN).encloses(box), "%s surt de la seva mida: %s" % [alias, box])
		assert_true(box.grow(SIZE_MARGIN).encloses(ideal), "%s no omple la seva mida: %s" % [alias, box])
		assert_true(is_zero_approx(fposmod(size.x, GRID)), "%s no encaixa a la quadrícula" % alias)
		# De costat es toquen: ni escletxa ni encavalcament.
		assert_true(absf(box.size.x - size.x) < 0.0005, "%s no acaba al límit exacte: %f" % [alias, box.size.x])
	assert_true(BuildStructures.spawn(_holder(), "no_existeix") == null, "Un àlies desconegut no fa cap peça")


func test_pieces_are_cheap_and_share_their_mesh() -> void:
	for alias in ALIASES:
		var a := _meshes(BuildStructures.spawn(_holder(), alias))
		var b := _meshes(BuildStructures.spawn(_holder(), alias))
		var surfaces := 0
		var triangles := 0
		for mi in a:
			var mesh := (mi as MeshInstance3D).mesh
			surfaces += mesh.get_surface_count()
			triangles += StaticBatcher.triangle_count(mesh)
			for s in mesh.get_surface_count():
				assert_true(mesh.surface_get_material(s) is ShaderMaterial, "%s té una superfície sense PBR" % alias)
		assert_true(surfaces > 0 and surfaces <= MAX_SURFACES, "%s té %d superfícies" % [alias, surfaces])
		assert_true(triangles < MAX_TRIANGLES, "%s té %d triangles" % [alias, triangles])
		assert_true(a[0].mesh == b[0].mesh, "%s ha de reaprofitar la malla" % alias)


func test_collision_follows_the_shape() -> void:
	for alias in ALIASES:
		var bare := BuildStructures.spawn(_holder(), alias)
		assert_eq(bare.find_children("*", "CollisionObject3D", true, false).size(), 0,
			"%s no ha de tenir col·lisió si no es demana" % alias)
		var solid := BuildStructures.spawn(_holder(), alias, true)
		assert_gt(solid.find_children("*", "CollisionShape3D", true, false).size(), 0,
			"%s no té col·lisió" % alias)
		var size: Vector3 = BuildStructures.SIZES[alias]
		var ideal := AABB(Vector3(-size.x * 0.5, 0.0, -size.z * 0.5), size).grow(0.001)
		for box in _collision(solid):
			assert_true(ideal.encloses(box), "%s: una col·lisió surt de la peça" % alias)


## Pel marc de la porta hi passa el jugador: ni malla ni col·lisió al forat.
func test_doorway_is_free() -> void:
	var hole := BuildStructures.DOORWAY
	assert_true(hole.size.x >= 1.1 and hole.size.y >= 2.2, "El pas és massa petit")
	var free := AABB(Vector3(hole.position.x, 0.0, -0.5), Vector3(hole.size.x, hole.size.y, 1.0)).grow(-0.002)
	var piece := BuildStructures.spawn(_holder(), "wall_door", true)
	for box in _collision(piece):
		assert_false(box.intersects(free), "Una col·lisió tapa el pas: %s" % box)
	var shape := _shape_of(piece)
	for y in [0.05, 1.0, 2.15]:
		for x in [-0.54, 0.0, 0.54]:
			assert_true(shape.ray(Vector3(x, y, 1.0), Vector3.FORWARD).is_empty(),
				"Hi ha fusta al mig del pas (%.2f, %.2f)" % [x, y])
	assert_false(shape.ray(Vector3(0.8, 1.0, 1.0), Vector3.FORWARD).is_empty(), "El costat ha de ser ple")
	assert_false(shape.ray(Vector3(0.0, 2.5, 1.0), Vector3.FORWARD).is_empty(), "La llinda ha de ser plena")


## Per la finestra s'hi veu entre els muntants, però la paret tapa la resta.
func test_window_is_open_and_wall_is_closed() -> void:
	var c := BuildStructures.WINDOW.get_center()
	var window := _shape_of(BuildStructures.spawn(_holder(), "wall_window"))
	assert_true(window.ray(Vector3(c.x + 0.2, c.y + 0.2, 1.0), Vector3.FORWARD).is_empty(), "La finestra és tapada")
	assert_false(window.ray(Vector3(c.x, c.y + 0.2, 1.0), Vector3.FORWARD).is_empty(), "Falta la creu")
	assert_false(window.ray(Vector3(c.x + 0.2, 0.5, 1.0), Vector3.FORWARD).is_empty(), "Falta l'ampit")
	var wall := _shape_of(BuildStructures.spawn(_holder(), "wall"))
	var open := 0
	for i in 200:
		if wall.ray(Vector3(-0.995 + i * 0.01, 1.7, 1.0), Vector3.FORWARD).is_empty():
			open += 1
	assert_eq(open, 0, "No s'ha de veure res per les escletxes dels taulons")


func test_stairs_and_ramp_can_be_climbed() -> void:
	var boxes := _collision(BuildStructures.spawn(_holder(), "stairs", true))
	assert_eq(boxes.size(), BuildStructures.STEPS, "Una caixa per graó")
	var tops: Array = boxes.map(func(b: AABB) -> float: return b.end.y)
	tops.sort()
	var last := 0.0
	for top in tops:
		assert_true(top - last <= STEP_UP, "Un graó és massa alt: %.2f" % (top - last))
		last = top
	assert_true(is_equal_approx(last, 1.0), "L'escala ha de pujar un metre")
	var ramp := BuildStructures.spawn(_holder(), "ramp", true)
	var wedge := ramp.find_children("*", "CollisionShape3D", true, false)[0] as CollisionShape3D
	assert_true(wedge.shape is ConvexPolygonShape3D, "La rampa ha de tenir una col·lisió inclinada")
	assert_eq(BuildStructures.SIZES[&"ramp"].y, BuildStructures.SIZES[&"floor_platform"].y,
		"La rampa ha d'arribar a l'alçada de la tarima")


## Cap cara al mateix pla que una altra, ni dins d'una peça ni entre veïnes.
func test_no_zfighting() -> void:
	var options := {"ignore_same_material": false}
	for alias in ALIASES:
		var root := _holder()
		BuildStructures.spawn(root, alias)
		var found := ZfightGuard.find_conflicts(root, options)
		assert_eq(found.size(), 0, "%s té cares coplanars: %s" % [alias, found.slice(0, 2)])
	var row := _holder()
	var x := 0.0
	for alias in [&"wall", &"wall_window", &"wall_door", &"wall"]:
		BuildStructures.spawn(row, alias).position.x = x
		x += 2.0
	assert_eq(ZfightGuard.find_conflicts(row, options).size(), 0, "Les parets de costat parpellegen")
	var floors := _holder()
	for i in 4:
		BuildStructures.spawn(floors, "floor_platform").position = Vector3(i % 2, 0.0, i / 2) * 2.0
	assert_eq(ZfightGuard.find_conflicts(floors, options).size(), 0, "Les tarimes de costat parpellegen")
