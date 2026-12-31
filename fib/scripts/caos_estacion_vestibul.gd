extends RefCounted
## **Pas central de La Estación**: arrimador de rajoles, taulells tancats, l'horari
## que ja no gira, sostre de cassetons i globus de llum. S'hi passa a peu de
## l'Ensanche a l'andana.

const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const STONE := preload("res://scripts/caos_stonework.gd")
const SIGNS := preload("res://scripts/caos_signs.gd")

const HALF := 6.0
const Z := Vector2(-32.26, -23.74)
const CEILING := 7.05
const TILE := 0.284
const DADO := 6
const TILES: Array[Color] = [Color(0.80, 0.78, 0.70), Color(0.20, 0.34, 0.52), Color(0.70, 0.52, 0.22)]
const CREAM := Color(0.80, 0.74, 0.60)
const TRIM := Color(0.84, 0.80, 0.70)
const WOOD := Color(0.30, 0.19, 0.11)
const DARK := Color(0.07, 0.065, 0.06)
const LAMPS: Array[Vector3] = [Vector3(-2.4, 0.0, -28.0), Vector3(2.4, 0.0, -28.0)]
const WARM := Color(1.0, 0.80, 0.56)

var _b


func _init(builder) -> void:
	_b = builder


func build(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "Vestibul"
	root.add_child(node)
	var mesh = MESH.new(node, "Vestibul", MATERIALS.pieces())
	var depth := Z.y - Z.x
	var cz := (Z.x + Z.y) * 0.5
	for s: float in [-1.0, 1.0]:
		var f := STONE.frame(Vector3(s * HALF, 0.0, cz), Vector3(-s, 0.0, 0.0))
		STONE.wall(mesh, f, -depth * 0.5, depth * 0.5, -0.06, CEILING, &"mitgera", CREAM, 0.26)
		_dado(mesh, f, depth, s < 0.0)
		STONE.sweep(mesh, &"obra", f, STONE.straight(-depth * 0.5, depth * 0.5), CEILING - 0.52, STONE.cornice(0.50, 0.34), TRIM)
		if s < 0.0:
			for i in 3:
				_counter(mesh, f, (i - 1.0) * 2.5)
			SIGNS.place(node, mesh, "TAQUILLAS", f * Vector3(0.0, 4.55, 0.10), f.basis, 3.2, 0.06)
		else:
			SIGNS.place(node, mesh, "SALIDAS", f * Vector3(0.0, 4.30, 0.22), f.basis, 5.6, 0.36)
			SIGNS.place(node, mesh, "CARTAGENA MURCIA ALBACETE", f * Vector3(0.0, 5.45, 0.10), f.basis, 4.6, 0.06)
			for x: float in [-2.2, 1.6]:
				_bench(node, mesh, f, x)
	# Cara de dins dels dos murs amb arc.
	for n: Vector3 in [Vector3.BACK, Vector3.FORWARD]:
		var f := STONE.frame(Vector3(0.0, 0.0, Z.x if n.z > 0.0 else Z.y), n)
		STONE.pierced_wall(mesh, f, -HALF, HALF, -0.06, CEILING, STONE.opening(0.0, 9.02, -0.06, 6.97, 2.6, 18), &"mitgera", CREAM, 0.01, TRIM, 0.4)
	_ceiling(mesh, cz, depth)
	for i in LAMPS.size():
		_globe(node, mesh, LAMPS[i], i)
	mesh.commit()
	# Rètols penjats: cada un es llegeix venint de la seva banda.
	for spec: Array in [["ANDÉN 1", -30.6, PI], ["SALIDA", -25.4, 0.0]]:
		var at := Vector3(0.0, 5.55, spec[1])
		_b.add_sign(spec[0], at, rad_to_deg(spec[2]), 26, Color(0.92, 0.88, 0.74), node)
		for x: float in [-0.7, 0.7]:
			_b.add_mesh_cylinder(0.015, 1.3, at + Vector3(x, 0.90, 0.0), _b.mat("steel"), Vector3.ZERO, node)


## Arrimador de rajola en escacs diagonals, amb sanefa.
func _dado(mesh, f: Transform3D, depth: float, west: bool) -> void:
	var columns := roundi(depth / TILE)
	var w := depth / columns
	for i in columns:
		var x := -depth * 0.5 + w * (i + 0.5)
		# Als taulells no n'hi ha.
		if west and absf(fposmod(x + 1.25, 2.5) - 1.25) < 0.95 and absf(x) < 3.5:
			continue
		for k in DADO:
			if (i * 7 + k * 13) % 29 == 0:
				continue
			var tone := TILES[0] if (i + k) % 2 == 0 else TILES[1]
			if k == DADO - 1:
				tone = TILES[2]
			STONE.box(mesh, &"menut", f, Vector3(x, 0.20 + TILE * (k + 0.5), 0.009), Vector3(w - 0.012, TILE - 0.012, 0.03), tone.darkened(0.05 * ((i * 3 + k) % 3)))
	STONE.box(mesh, &"obra", f, Vector3(0.0, 0.08, 0.03), Vector3(depth, 0.26, 0.12), Color(0.40, 0.37, 0.32))


## Taulell: arc de fusta, vidre amb forat, reixeta de llautó i prestatge de pedra.
func _counter(mesh, f: Transform3D, x: float) -> void:
	var path := STONE.opening(x, 1.50, 1.12, 2.35, 0.60)
	STONE.fill(mesh, &"obra", f, path, 0.02, DARK)
	STONE.trail(mesh, &"obra", f, path, 0.20, -0.05, 0.16, WOOD)
	STONE.box(mesh, &"obra", f, Vector3(x, 0.55, 0.055), Vector3(1.88, 1.08, 0.16), WOOD)
	for s: float in [-1.0, 1.0]:
		STONE.box(mesh, &"obra", f, Vector3(x + s * 0.46, 0.55, 0.14), Vector3(0.76, 0.76, 0.04), WOOD.lightened(0.07))
	STONE.box(mesh, &"granit", f, Vector3(x, 1.12, 0.20), Vector3(1.96, 0.08, 0.52), Color.WHITE)
	STONE.box(mesh, &"vidre", f, Vector3(x, 2.35, 0.07), Vector3(1.46, 1.30, 0.02), Color.WHITE)
	for i in 9:
		mesh.box(&"llauto", f * Vector3(x + 0.165 * (i - 4), 1.94, 0.11), Vector3(0.022, 1.50, 0.022), Color.WHITE, f.basis, true)
	for y: float in [1.46, 2.66]:
		STONE.box(mesh, &"llauto", f, Vector3(x, y, 0.11), Vector3(1.48, 0.05, 0.04), Color.WHITE)


func _bench(node: Node3D, mesh, f: Transform3D, x: float) -> void:
	for i in 4:
		STONE.box(mesh, &"obra", f, Vector3(x, 0.46, 0.34 + 0.13 * i), Vector3(2.3, 0.05, 0.11), WOOD)
	for i in 3:
		STONE.box(mesh, &"obra", f, Vector3(x, 0.66 + 0.16 * i, 0.22 - 0.02 * i), Vector3(2.3, 0.12, 0.05), WOOD)
	for s: float in [-1.0, 1.0]:
		STONE.box(mesh, &"metall", f, Vector3(x + s * 1.0, 0.22, 0.52), Vector3(0.07, 0.46, 0.52), Color(0.13, 0.17, 0.15))
	_b.add_collision_box(node, Vector3(0.80, 1.0, 2.4), f * Vector3(x, 0.5, 0.45), 0.0, "ColisioBancVestibul")


func _ceiling(mesh, cz: float, depth: float) -> void:
	var y := CEILING
	mesh.quad(&"obra", Vector3(-HALF, y, Z.x), Vector3(HALF, y, Z.x), Vector3(HALF, y, Z.y), Vector3(-HALF, y, Z.y), CREAM.lightened(0.05))
	for i in 7:
		mesh.box(&"obra", Vector3(-HALF + HALF * 2.0 * i / 6.0, y - 0.10, cz), Vector3(0.24, 0.26, depth), TRIM)
	for i in 5:
		mesh.box(&"obra", Vector3(0.0, y - 0.09, Z.x + depth * i / 4.0), Vector3(HALF * 2.0, 0.22, 0.22), TRIM.darkened(0.04))


func _globe(node: Node3D, mesh, at: Vector3, index: int) -> void:
	var top := Vector3(at.x, CEILING - 0.2, at.z)
	mesh.rod(&"llauto", top, top + Vector3.DOWN * 1.05, 0.02, Color.WHITE, 6)
	STONE.lathe(mesh, &"llauto", top + Vector3.DOWN * 1.13, [[0.09, 0.0], [0.15, 0.05], [0.04, 0.12]], Color.WHITE, 12)
	STONE.lathe(mesh, &"llum", top + Vector3.DOWN * 1.55, [[0.004, 0.0], [0.13, 0.05], [0.21, 0.18], [0.19, 0.32], [0.09, 0.42]], Color.WHITE, 14)
	var light := OmniLight3D.new()
	light.name = "LlumVestibul%d" % index
	light.position = Vector3(at.x, CEILING - 1.95, at.z)
	light.light_color = WARM
	light.light_energy = 1.7
	light.omni_range = 9.0
	light.shadow_enabled = false
	node.add_child(light)
