extends RefCounted
## **Dipòsit d'aigua de La Estación**, acabat: sis potes de formigó amb anells de
## lligada, cub amb una pintura mural descolorida, barana, escala i coberta. És la
## fita del districte: es veu des de tot el pati.

const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const STONE := preload("res://scripts/caos_stonework.gd")

const HEIGHT := 19.0
const RADIUS := 4.0
const BOWL := Vector2(12.9, 18.3)
const LEG_RADIUS := 2.75
const LEGS := 6
const SIDES := 48
const FOOT := 3.0
const CONCRETE := Color(0.62, 0.59, 0.52)
const RUST := Color(0.38, 0.21, 0.13)
const IRON := Color(0.17, 0.16, 0.15)
## La pintura es repeteix dos cops. Les juntes són aquí, sota l'escala, i al davant,
## sota el sobreeixidor: els dos centres miren al pati de viatgers i a la tàpia.
const SEAM := 0.35 - PI * 0.5


static func build(b, parent: Node3D, pos: Vector3) -> Node3D:
	var node := Node3D.new()
	node.name = "DiposDAigua"
	node.position = pos
	parent.add_child(node)
	var mesh = MESH.new(node, "Diposit", MATERIALS.pieces())
	_legs(mesh)
	_bowl(mesh)
	_ladder(mesh)
	mesh.commit()
	_painting(node)
	b.add_cylinder_collision(node, Vector3.ZERO, FOOT + 0.35, 6.0, "ColisioDiposit")
	return node


static func _legs(mesh) -> void:
	mesh.cylinder(&"formigo", Vector3.DOWN * 0.05, FOOT + 0.45, 0.42, CONCRETE.darkened(0.12), 28)
	for i in LEGS:
		var a := TAU * i / LEGS
		var turn := Basis(Vector3.UP, a)
		var foot := turn.x * LEG_RADIUS
		mesh.box(&"formigo", foot + Vector3.UP * 6.5, Vector3(0.54, 12.9, 0.46), CONCRETE.darkened(0.03 * (i % 3)), turn, true)
		mesh.box(&"formigo", foot + Vector3.UP * 0.62, Vector3(0.80, 0.60, 0.74), CONCRETE.darkened(0.08), turn)
		# Cartel·les sota el cub.
		mesh.rod(&"formigo", foot + Vector3.UP * 11.2, turn.x * (RADIUS - 0.45) + Vector3.UP * 12.75, 0.20, CONCRETE, 6)
	for y: float in [4.2, 8.4]:
		for i in LEGS:
			var p := Basis(Vector3.UP, TAU * i / LEGS).x * LEG_RADIUS
			var q := Basis(Vector3.UP, TAU * (i + 1) / LEGS).x * LEG_RADIUS
			var along := (q - p).normalized()
			mesh.box(&"formigo", (p + q) * 0.5 + Vector3.UP * y, Vector3(0.34, 0.42, p.distance_to(q) - 0.44), CONCRETE.darkened(0.05), Basis(Vector3.UP.cross(along), Vector3.UP, along))
	# Canonada central, amb brides, i la vàlvula.
	mesh.cylinder(&"xapa", Vector3.UP * 0.3, 0.42, 12.7, RUST, 16)
	for k in 5:
		mesh.cylinder(&"xapa", Vector3.UP * (1.4 + 2.5 * k), 0.56, 0.12, RUST.darkened(0.2), 16)
	STONE.spin(mesh, &"metall", Vector3(0.0, 1.05, 0.62), Vector3.BACK, [[0.05, -0.2], [0.05, 0.0], [0.30, 0.0], [0.30, 0.05], [0.24, 0.05], [0.22, 0.02]], RUST, 16)


static func _bowl(mesh) -> void:
	STONE.lathe(mesh, &"formigo", Vector3.ZERO, [[0.55, 12.30], [2.2, 12.42], [RADIUS - 0.10, BOWL.x], [RADIUS + 0.22, BOWL.x], [RADIUS + 0.22, BOWL.x + 0.34], [RADIUS - 0.02, BOWL.x + 0.36]], CONCRETE, SIDES)
	STONE.lathe(mesh, &"formigo", Vector3.ZERO, [[RADIUS - 0.02, BOWL.y - 0.02], [RADIUS + 0.30, BOWL.y], [RADIUS + 0.30, BOWL.y + 0.24], [RADIUS - 0.10, BOWL.y + 0.26],
		[1.0, HEIGHT - 0.12], [0.80, HEIGHT - 0.12], [0.80, HEIGHT + 0.30], [0.95, HEIGHT + 0.32], [0.004, HEIGHT + 0.62]], CONCRETE.darkened(0.06), SIDES)
	# Barana del cim, amb algun muntant tort.
	for k in 24:
		var a := TAU * k / 24.0
		var b := TAU * (k + 1) / 24.0
		var p := Vector3(cos(a), 0.0, sin(a)) * (RADIUS + 0.16) + Vector3.UP * (BOWL.y + 0.22)
		var q := Vector3(cos(b), 0.0, sin(b)) * (RADIUS + 0.16) + Vector3.UP * (BOWL.y + 0.22)
		if k in [6, 7]:
			continue
		mesh.rod(&"metall", p, p + Vector3.UP * 0.95, 0.022, IRON, 4)
		for y: float in [0.50, 0.94]:
			mesh.rod(&"metall", p + Vector3.UP * y, q + Vector3.UP * y, 0.018, IRON, 4)


static func _ladder(mesh) -> void:
	var turn := Basis(Vector3.UP, PI * 0.5 - SEAM)
	var foot := turn.z * (RADIUS + 0.62)
	var spill := -turn.z * (RADIUS + 0.10)
	mesh.rod(&"xapa", spill + Vector3.UP * 0.3, spill + Vector3.UP * 18.1, 0.11, RUST, 9)
	for s: float in [-0.22, 0.22]:
		mesh.rod(&"metall", foot + turn.x * s + Vector3.UP * 3.0, foot + turn.x * s + Vector3.UP * 19.4, 0.026, IRON, 5)
	for k in 54:
		mesh.rod(&"metall", foot - turn.x * 0.22 + Vector3.UP * (3.15 + 0.30 * k), foot + turn.x * 0.22 + Vector3.UP * (3.15 + 0.30 * k), 0.013, IRON, 4)
	for y: float in [13.1, 15.6, 18.2]:
		for s: float in [-0.22, 0.22]:
			mesh.rod(&"metall", foot + turn.x * s + Vector3.UP * y, foot + turn.x * s - turn.z * 0.60 + Vector3.UP * y, 0.02, IRON, 4)
	for y: float in [4.2, 8.4]:
		for s: float in [-0.22, 0.22]:
			mesh.rod(&"metall", foot + turn.x * s + Vector3.UP * y, turn.x * s + turn.z * (LEG_RADIUS - 0.45) + Vector3.UP * y, 0.022, IRON, 4)


## El cub, amb la pintura donant-li la volta sencera.
static func _painting(node: Node3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in SIDES + 1:
		var t := float(k) / SIDES
		var a := TAU * t + SEAM
		var out := Vector3(cos(a), 0.0, sin(a))
		for row in 2:
			st.set_normal(out)
			st.set_tangent(Plane(-out.z, 0.0, out.x, 1.0))
			st.set_uv(Vector2(-2.0 * t, 0.998 if row == 0 else 0.002))
			st.add_vertex(out * RADIUS + Vector3.UP * (BOWL.x + 0.30 if row == 0 else BOWL.y + 0.02))
	for k in SIDES:
		for i: int in [0, 2, 3, 0, 3, 1]:
			st.add_index(k * 2 + i)
	var mi := MeshInstance3D.new()
	mi.name = "PinturaDiposit"
	mi.mesh = st.commit()
	mi.material_override = MATERIALS.tank_mural()
	node.add_child(mi)
