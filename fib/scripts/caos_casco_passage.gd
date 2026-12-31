extends RefCounted
## **Pasaje del Cardenal**: galeria comercial Art Déco dels rics, amb portalada de
## granit i llautó i volta de vidre. La reixa és tancada: es veu tot, però no s'hi entra.

const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const FACE := preload("res://scripts/caos_facade_face.gd")
const STONE := preload("res://scripts/caos_stonework.gd")
const SIGNS := preload("res://scripts/caos_signs.gd")

const X0 := 21.6
const X1 := 44.0
const Z := [10.8, 15.5]
const SPRING := 6.2
const VAULT_RISE := 1.9
const RIB_EVERY := 2.24
const ARC := 10
const TILE := 1.12
const WHITE := Color.WHITE
const CREAM := Color(0.80, 0.75, 0.64)
const BLACK := Color(0.09, 0.09, 0.10)
const BAR_EVERY := 0.18
const GATE_TOP := 4.3
const LAMPS := [26.0, 32.0, 38.0]
const WARM := Color(1.0, 0.78, 0.50)


static func build(b, root: Node3D) -> Node3D:
	var node := Node3D.new()
	node.name = "PasajeDelCardenal"
	root.add_child(node)
	var mesh = MESH.new(node, "Pasaje", MATERIALS.pieces())
	var cz: float = (Z[0] + Z[1]) * 0.5
	var width: float = Z[1] - Z[0]
	_gate(node, mesh, STONE.frame(Vector3(X0, 0.0, cz), Vector3.LEFT), width)
	_gallery(mesh, cz, width)
	_vault(mesh, cz, width)
	for x: float in LAMPS:
		var c := Vector3(x, 5.0, cz)
		mesh.rod(&"llauto", c, c + Vector3.UP * (SPRING + VAULT_RISE - 5.05), 0.02, WHITE, 5)
		for k in 3:
			STONE.lathe(mesh, &"llauto", c + Vector3.DOWN * 0.22 * k, [[0.42 - 0.11 * k, 0.0], [0.42 - 0.11 * k, 0.05]], WHITE, 12)
			STONE.lathe(mesh, &"llum", c + Vector3.DOWN * (0.22 * k + 0.17), [[0.30 - 0.09 * k, 0.0], [0.34 - 0.10 * k, 0.17]], WHITE, 12)
	mesh.commit()
	var light := OmniLight3D.new()
	light.name = "LlumPasaje"
	light.position = Vector3(26.0, 4.2, cz)
	light.light_color = WARM
	light.light_energy = 2.2
	light.omni_range = 11.0
	light.shadow_enabled = false
	node.add_child(light)
	b.night_lights.append({"light": light, "energy": 2.2, "range": 11.0})
	b.add_collision_box(node, Vector3(0.3, 4.4, width), Vector3(X0, 2.2, cz), 0.0, "ColisioReixaPasaje")
	for s: float in [-1.0, 1.0]:
		b.add_collision_box(node, Vector3(0.9, 7.4, 0.8), Vector3(X0, 3.7, cz + s * (width * 0.5 - 0.42)), 0.0, "ColisioPilarPasaje")
	return node


static func _gate(node: Node3D, mesh, f: Transform3D, width: float) -> void:
	var half := width * 0.5
	for s: float in [-1.0, 1.0]:
		var x := s * (half - 0.42)
		STONE.box(mesh, &"granit", f, Vector3(x, 3.66, 0.0), Vector3(0.80, 7.44, 0.86), WHITE)
		STONE.box(mesh, &"obra", f, Vector3(x, 7.55, 0.0), Vector3(0.90, 0.36, 0.96), CREAM)
		for k in 3:
			STONE.box(mesh, &"llauto", f, Vector3(x + (k - 1) * 0.20, 4.0 + 0.35 * absi(k - 1), 0.44), Vector3(0.07, 5.6 - 0.7 * absi(k - 1), 0.05), WHITE)
			STONE.box(mesh, &"obra", f, Vector3(x, 7.86 + 0.26 * k, 0.0), Vector3(0.78 - 0.18 * k, 0.28, 0.80 - 0.18 * k), CREAM)
		STONE.box(mesh, &"llum", f, Vector3(x, 2.5, 0.50), Vector3(0.16, 0.62, 0.12), WHITE)
		for y: float in [2.14, 2.86]:
			STONE.box(mesh, &"llauto", f, Vector3(x, y, 0.50), Vector3(0.28, 0.07, 0.20), WHITE)
	# Llinda amb el nom i un sol de llautó al damunt.
	var clear := width - 1.66
	STONE.box(mesh, &"granit", f, Vector3(0.0, 5.02, 0.0), Vector3(clear, 0.76, 0.62), WHITE)
	for y: float in [4.60, 5.44]:
		STONE.box(mesh, &"llauto", f, Vector3(0.0, y, 0.0), Vector3(clear, 0.08, 0.70), WHITE)
	SIGNS.place(node, null, "PASAJE DEL CARDENAL", f * Vector3(0.0, 5.02, 0.32), f.basis, clear - 0.12, 0.02)
	for i in 13:
		var a := PI * i / 12.0
		mesh.rod(&"llauto", f * Vector3(0.0, 5.52, 0.0), f * Vector3(cos(a) * clear * 0.5, 5.52 + sin(a) * 1.85, 0.0), 0.026, WHITE, 5)
	var arc: Array = []
	for r: float in [0.35, 0.68, 1.0]:
		arc.clear()
		for i in 15:
			var a := PI - PI * i / 14.0
			arc.append(Vector3(cos(a) * clear * 0.5 * r, 5.52 + sin(a) * 1.85 * r, 0.0))
		STONE.trail(mesh, &"llauto", f, arc, 0.05, -0.04, 0.05, WHITE)
	STONE.box(mesh, &"obra", f, Vector3(0.0, 7.66, 0.0), Vector3(clear + 0.1, 0.42, 0.60), CREAM)
	# Reixa plegable, tancada amb cadena.
	var bars := roundi(clear / BAR_EVERY)
	for i in bars + 1:
		var x := clear * (float(i) / bars - 0.5)
		mesh.box(&"llauto", f * Vector3(clampf(x, -clear * 0.5 + 0.03, clear * 0.5 - 0.03), GATE_TOP * 0.5 + 0.12, 0.0), Vector3(0.032, GATE_TOP + 0.12, 0.032), WHITE, f.basis, true)
	for y: float in [0.14, 1.15, 2.3, 3.45, 4.42]:
		STONE.box(mesh, &"llauto", f, Vector3(0.0, y, 0.0), Vector3(clear, 0.07, 0.06), WHITE)
	for i in bars:
		var x := clear * (float(i) / bars - 0.5)
		for y: float in [1.72, 2.87]:
			mesh.rod(&"llauto", f * Vector3(x, y - 0.5, 0.03), f * Vector3(x + clear / bars, y + 0.5, 0.03), 0.009, WHITE, 3)
	for k in 9:
		mesh.box(&"metall", f * Vector3(-0.20 + 0.05 * k, 1.42 - 0.10 * sin(PI * k / 8.0), 0.06), Vector3(0.05, 0.035, 0.03), Color(0.25, 0.24, 0.23), f.basis)
	STONE.box(mesh, &"metall", f, Vector3(0.0, 1.24, 0.08), Vector3(0.10, 0.13, 0.05), Color(0.34, 0.30, 0.20))
	STONE.box(mesh, &"granit", f, Vector3(0.0, 0.03, 0.0), Vector3(clear, 0.14, 1.0), WHITE)


## Terra d'escacs i aparadors a banda i banda.
static func _gallery(mesh, cz: float, width: float) -> void:
	var columns := roundi((X1 - X0 - 0.5) / TILE)
	var step := (X1 - X0 - 0.5) / columns
	for i in columns:
		for k in 4:
			var x := X0 + 0.5 + step * i
			var z := cz - width * 0.5 + width * k / 4.0
			mesh.quad(&"granit" if (i + k) % 2 == 0 else &"obra", Vector3(x, 0.05, z + width / 4.0), Vector3(x + step, 0.05, z + width / 4.0),
				Vector3(x + step, 0.05, z), Vector3(x, 0.05, z), WHITE if (i + k) % 2 == 0 else CREAM)
	var north := AABB(Vector3(X0 + 0.45, 0.0, Z[0] - 0.05), Vector3(X1 - X0 - 0.5, SPRING, 0.10))
	var south := AABB(Vector3(X0 + 0.45, 0.0, Z[1] - 0.05), Vector3(X1 - X0 - 0.5, SPRING, 0.10))
	for part: Array in [[north, "s"], [south, "n"]]:
		var face = FACE.new(part[0], part[1])
		face.skin(mesh, &"deco_baix", -0.02, 4.7, 0.0, Color(0.13, 0.13, 0.15), 0.3)
		face.skin(mesh, &"mitgera", 4.7, SPRING, 0.0, CREAM, 0.05)
		var cells: int = FACE.cells_for(face.length, &"deco_baix")
		for c in cells + 1:
			var u := clampf(face.length * c / cells, 0.16, face.length - 0.16)
			face.box(mesh, &"obra", u, SPRING * 0.5, 0.05, Vector3(0.30, SPRING - 0.02, 0.16), CREAM)
			face.box(mesh, &"llauto", u, 3.2, 0.135, Vector3(0.06, 5.0, 0.03), WHITE)
		face.box(mesh, &"llauto", face.length * 0.5, 4.72, 0.05, Vector3(face.length - 0.06, 0.09, 0.13), WHITE)
		face.box(mesh, &"obra", face.length * 0.5, SPRING - 0.10, 0.12, Vector3(face.length - 0.01, 0.30, 0.32), CREAM)


static func _vault(mesh, cz: float, width: float) -> void:
	var r := width * 0.5 - 0.10
	var ribs := roundi((X1 - X0 - 0.6) / RIB_EVERY)
	var points: Array = []
	for k in ARC + 1:
		var a := PI * k / ARC
		points.append(Vector3(0.0, SPRING + sin(a) * VAULT_RISE, cz - cos(a) * r))
	for i in ribs + 1:
		var x := X0 + 0.45 + (X1 - X0 - 0.6) * i / ribs
		var f := STONE.frame(Vector3(x, 0.0, cz), Vector3.LEFT)
		STONE.trail(mesh, &"llauto", f, STONE.opening(0.0, r * 2.0, SPRING, VAULT_RISE + 0.001, VAULT_RISE, ARC), 0.08, -0.04, 0.04, WHITE)
		if i == ribs:
			break
		var next := x + (X1 - X0 - 0.6) / ribs
		for k in ARC:
			# Alguns vidres han caigut.
			if (i * 7 + k * 3) % 11 == 0:
				continue
			var p: Vector3 = points[k]
			var q: Vector3 = points[k + 1]
			mesh.quad(&"vidre", Vector3(x, p.y, p.z), Vector3(x, q.y, q.z), Vector3(next, q.y, q.z), Vector3(next, p.y, p.z), WHITE)
			mesh.quad(&"vidre", Vector3(next, p.y, p.z), Vector3(next, q.y, q.z), Vector3(x, q.y, q.z), Vector3(x, p.y, p.z), WHITE)
	for k: int in [2, 5, 8]:
		var p: Vector3 = points[k]
		mesh.rod(&"llauto", Vector3(X0 + 0.45, p.y, p.z), Vector3(X1 - 0.15, p.y, p.z), 0.03, WHITE, 5)
