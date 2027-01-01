extends RefCounted
## **Vagons de La Estación**: furgons de fusta, cisterna de vi, cotxe de segona i
## plataformes amb càrrega. Cada vagó es dibuixa en coordenades pròpies, amb X al
## llarg de la via, i porta una sola caixa de col·lisió.

const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const STONE := preload("res://scripts/caos_stonework.gd")
const SIGNS := preload("res://scripts/caos_signs.gd")

const RAIL := 0.110
const WHEEL := 0.46
const GAUGE := 0.75
const FLOOR := 1.18
const HALF := 1.28
const IRON := Color(0.15, 0.14, 0.13)
const RUST := Color(0.38, 0.21, 0.13)
const WOOD := Color(0.36, 0.26, 0.17)
const ROOF := Color(0.30, 0.28, 0.25)
const GREEN := Color(0.17, 0.27, 0.20)

## Furgons: [nom, x, z, llarg, color, matrícula, porta oberta].
const BOXCARS := [
	["FurgoVermell", -27.0, 12.0, 10.6, Color(0.42, 0.18, 0.12), "LEVANTE 1104", 0.55],
	["FurgoNegre", -30.0, 22.0, 10.6, Color(0.30, 0.27, 0.23), "LEVANTE 4408", 0.0],
	["FurgoVerd", 25.0, 22.0, 10.4, Color(0.27, 0.34, 0.25), "LEVANTE 1104", 0.8],
]

var _b
var _rng := RandomNumberGenerator.new()


## Sense `builder` (el tren, que surt en altres escenes) la col·lisió es fa aquí.
func _init(builder = null) -> void:
	_b = builder
	_rng.seed = 1104


func build(root: Node3D) -> void:
	for w: Array in BOXCARS:
		_boxcar(root, w)
		await _b.respira()
	_tanker(root, "CisternaVerd", Vector3(24.0, 0.0, 12.0), 8.8)
	await _b.respira()
	coach(root, "CotxePassatgers", Vector3(22.5, 0.0, 17.0), 13.4)
	await _b.respira()
	_flatbed(root, "PlataformaCàrrega", Vector3(-25.5, 0.0, 17.0), 11.0, false)
	await _b.respira()
	# Contra el topall: la quarta via ha de quedar lliure per al tren (`TrainCar`).
	_flatbed(root, "PlataformaFerros", Vector3(33.0, 0.0, 27.0), 10.8, true)
	await _b.respira()


func _start(root: Node3D, name: String, pos: Vector3, size: Vector3) -> Array:
	var node := Node3D.new()
	node.name = name
	node.position = pos
	root.add_child(node)
	if _b != null:
		_b.add_collision_box(node, size, Vector3(0.0, size.y * 0.5, 0.0), 0.0, "ColisioVago")
	else:
		var body := StaticBody3D.new()
		body.name = "ColisioVago"
		var shape := CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		shape.shape.size = size
		shape.position.y = size.y * 0.5
		body.add_child(shape)
		node.add_child(body)
	return [node, MESH.new(node, "Vago", MATERIALS.pieces())]


## Bastidor, eixos, ballestes, topalls i ganxo.
func _chassis(mesh, length: float, axles: Array) -> void:
	var half := length * 0.5
	for s: float in [-1.0, 1.0]:
		mesh.box(&"xapa", Vector3(0.0, FLOOR - 0.17, s * 1.02), Vector3(length - 0.10, 0.28, 0.13), IRON)
		mesh.box(&"xapa", Vector3(s * (half - 0.05), FLOOR - 0.15, 0.0), Vector3(0.16, 0.34, 2.42), IRON)
		for z: float in [-0.87, 0.87]:
			STONE.spin(mesh, &"metall", Vector3(s * (half + 0.03), FLOOR - 0.13, z), Vector3(s, 0.0, 0.0), [[0.12, 0.0], [0.10, 0.10], [0.07, 0.12], [0.07, 0.36], [0.23, 0.37], [0.22, 0.42], [0.004, 0.45]], IRON.lightened(0.05), 14)
		mesh.box(&"metall", Vector3(s * (half + 0.20), FLOOR - 0.15, 0.0), Vector3(0.34, 0.09, 0.07), IRON)
		for k in 3:
			mesh.box(&"metall", Vector3(s * (half + 0.36), FLOOR - 0.24 - 0.13 * k, 0.0), Vector3(0.05, 0.14, 0.10 if k % 2 == 0 else 0.04), IRON.lightened(0.08))
	for x: float in axles:
		var c := Vector3(x, RAIL + WHEEL, 0.0)
		mesh.rod(&"metall", c + Vector3.FORWARD * 1.0, c + Vector3.BACK * 1.0, 0.07, IRON, 8)
		for s: float in [-1.0, 1.0]:
			var out := Vector3(0.0, 0.0, s)
			STONE.spin(mesh, &"xapa", c + out * GAUGE, out, [[0.004, 0.09], [0.11, 0.08], [0.14, 0.02], [0.35, -0.01], [0.38, 0.05], [WHEEL, 0.045], [WHEEL, -0.05], [WHEEL + 0.03, -0.05], [WHEEL + 0.03, -0.08], [0.12, -0.08]], RUST.darkened(0.35), 20)
			mesh.box(&"metall", c + out * 1.02, Vector3(0.24, 0.24, 0.18), IRON.lightened(0.04))
			for g: float in [-0.20, 0.20]:
				mesh.box(&"metall", c + Vector3(g, 0.16, s * 1.02), Vector3(0.06, 0.52, 0.09), IRON)
			for k in 4:
				mesh.box(&"metall", c + Vector3(0.0, 0.17 + 0.030 * k, s * 1.02), Vector3(1.12 - 0.26 * (3 - k), 0.024, 0.085), RUST.darkened(0.4))
	mesh.rod(&"metall", Vector3(-half + 1.2, FLOOR - 0.52, 0.28), Vector3(half - 1.2, FLOOR - 0.52, 0.28), 0.022, IRON, 5)
	mesh.cylinder(&"xapa", Vector3(0.6, FLOOR - 0.72, -0.42), 0.17, 0.42, IRON, 12)


## Coberta corba amb ràfec, sobre una caixa de `half` × `deep`.
static func _arched_roof(mesh, half: float, deep: float, y: float, rise: float, color: Color) -> void:
	var rings: Array = []
	for x: float in [-half, half]:
		var ring: Array = []
		for i in 11:
			var a := PI * i / 10.0
			ring.append(Vector3(x, y + sin(a) * rise, -cos(a) * deep))
		for i in 11:
			var a := PI * (10 - i) / 10.0
			ring.append(Vector3(x, y + sin(a) * (rise - 0.07) - 0.05, -cos(a) * (deep - 0.05)))
		rings.append(ring)
	mesh.loft(&"xapa", rings, color, true, false)
	for s: float in [-1.0, 1.0]:
		for i in 10:
			var a := PI * i / 10.0
			var b := PI * (i + 1) / 10.0
			var p := Vector3(s * (half - 0.06), y - 0.03, -cos(a) * (deep - 0.03))
			var q := Vector3(s * (half - 0.06), y - 0.03, -cos(b) * (deep - 0.03))
			var u := q + Vector3.UP * (sin(b) * rise)
			var v := p + Vector3.UP * (sin(a) * rise)
			if s > 0.0:
				mesh.quad(&"obra", q, p, v, u, color.darkened(0.12))
			else:
				mesh.quad(&"obra", p, q, u, v, color.darkened(0.12))


## Taules horitzontals de `x0` a `x1`; `f` és el marc de la cara.
func _boards(mesh, f: Transform3D, x0: float, x1: float, y0: float, y1: float, color: Color, gaps := 0.0) -> void:
	var rows := roundi((y1 - y0) / 0.165)
	var h := (y1 - y0) / rows
	for r in rows:
		if _rng.randf() < gaps:
			continue
		var tone := color.lerp(WOOD, 0.35 * _rng.randf() * _rng.randf()).darkened(_rng.randf() * 0.22)
		var c := f * Vector3((x0 + x1) * 0.5, y0 + h * (r + 0.5), -0.02 - _rng.randf() * 0.006)
		mesh.box(&"metall", c, Vector3(x1 - x0, h - 0.012, 0.04), tone, f.basis)


func _boxcar(root: Node3D, spec: Array) -> void:
	var length: float = spec[3]
	var color: Color = spec[4]
	var half := length * 0.5
	var made := _start(root, spec[0], Vector3(spec[1], 0.0, spec[2]), Vector3(length, 3.8, 2.75))
	var node: Node3D = made[0]
	var mesh = made[1]
	_chassis(mesh, length, [-half + 2.1, half - 2.1])
	var top := 3.44
	mesh.box(&"obra", Vector3(0.0, FLOOR + 0.02, 0.0), Vector3(length - 0.06, 0.10, HALF * 2.0 - 0.08), WOOD.darkened(0.4))
	# Fons fosc: darrere les taules i la porta oberta no es veu l'altra banda.
	mesh.box(&"obra", Vector3(0.0, 2.32, 0.0), Vector3(length - 0.24, 2.20, HALF * 2.0 - 0.60), Color(0.045, 0.04, 0.035))
	for s: float in [-1.0, 1.0]:
		var f := STONE.frame(Vector3(0.0, 0.0, s * HALF), Vector3(0.0, 0.0, s))
		var door := 0.95
		for side: float in [-1.0, 1.0]:
			var x0 := side * door if side > 0.0 else -half + 0.06
			var x1 := half - 0.06 if side > 0.0 else -door
			_boards(mesh, f, x0, x1, FLOOR + 0.08, top, color, 0.03)
			for k in 4:
				var x := lerpf(side * (door + 0.05), side * (half - 0.10), k / 3.0)
				STONE.box(mesh, &"metall", f, Vector3(x, 2.31, 0.035), Vector3(0.085, 2.28, 0.07), color.darkened(0.45))
			mesh.rod(&"metall", f * Vector3(side * (door + 0.15), FLOOR + 0.15, 0.04), f * Vector3(side * (half - 0.20), top - 0.12, 0.04), 0.028, color.darkened(0.45), 4)
			# Finestró de ventilació.
			var vent := side * (half - 1.15)
			STONE.box(mesh, &"metall", f, Vector3(vent, 3.02, 0.012), Vector3(0.78, 0.42, 0.05), color.darkened(0.3))
			for k in 4:
				STONE.box(mesh, &"metall", f, Vector3(vent, 2.88 + 0.095 * k, 0.046), Vector3(0.68, 0.05, 0.035), color.darkened(0.12))
		# Porta corredissa.
		var slide: float = float(spec[6]) * 1.9 * (1.0 if s > 0.0 else 0.35)
		for row in 13:
			STONE.box(mesh, &"metall", f, Vector3(slide, FLOOR + 0.17 + 0.165 * row, 0.11), Vector3(1.98, 0.153, 0.035), color.lightened(0.05).darkened(_rng.randf() * 0.2))
		for g: float in [-0.93, 0.0, 0.93]:
			STONE.box(mesh, &"metall", f, Vector3(slide + g, 2.24, 0.14), Vector3(0.08, 2.14, 0.045), color.darkened(0.45))
		STONE.box(mesh, &"metall", f, Vector3(slide + 0.62, 2.1, 0.17), Vector3(0.05, 0.34, 0.06), IRON)
		for y: float in [FLOOR + 0.06, top - 0.06]:
			STONE.box(mesh, &"metall", f, Vector3(0.5, y, 0.12), Vector3(4.2, 0.06, 0.10), IRON)
		SIGNS.place(node, null, spec[5], f * Vector3(-half + 1.75, 1.95, 0.075), f.basis, 1.30, 0.0)
		# Testera.
		var e := STONE.frame(Vector3(s * (half - 0.03), 0.0, 0.0), Vector3(s, 0.0, 0.0))
		_boards(mesh, e, -HALF + 0.055, HALF - 0.055, FLOOR + 0.08, top, color, 0.0)
		for g: float in [-HALF + 0.025, HALF - 0.025]:
			STONE.box(mesh, &"metall", e, Vector3(g, 2.30, -0.013), Vector3(0.10, 2.26, 0.10), color.darkened(0.45))
		for g: float in [-0.72, 0.72]:
			STONE.box(mesh, &"metall", e, Vector3(g, 2.31, 0.05), Vector3(0.11, 2.30, 0.10), color.darkened(0.45))
	_arched_roof(mesh, half + 0.12, HALF + 0.14, top, 0.50, ROOF.lerp(RUST, 0.3))
	mesh.commit()


func _tanker(root: Node3D, name: String, pos: Vector3, length: float) -> void:
	var made := _start(root, name, pos, Vector3(length, 3.6, 2.65))
	var node: Node3D = made[0]
	var mesh = made[1]
	var half := length * 0.5
	_chassis(mesh, length, [-half + 1.7, half - 1.7])
	mesh.box(&"obra", Vector3(0.0, FLOOR + 0.02, 0.0), Vector3(length - 0.06, 0.08, 2.36), WOOD.darkened(0.3))
	var body := Color(0.52, 0.51, 0.45)
	var r := 1.02
	var c := Vector3(0.0, FLOOR + 0.22 + r, 0.0)
	var reach := half - 0.75
	STONE.spin(mesh, &"xapa", c, Vector3.RIGHT, [[r * 0.40, -reach - 0.215], [r * 0.66, -reach - 0.175], [r * 0.85, -reach - 0.105], [r * 0.96, -reach - 0.02], [r, -reach + 0.08], [r, -reach * 0.33], [r, reach * 0.33],
		[r, reach - 0.08], [r * 0.96, reach + 0.02], [r * 0.85, reach + 0.105], [r * 0.66, reach + 0.175], [r * 0.40, reach + 0.215]], body, 26)
	for s: float in [-1.0, 1.0]:
		var turn := Basis(Vector3.BACK, -s * PI * 0.5)
		mesh.loft(&"xapa", [mesh.ring(c + Vector3.RIGHT * s * (reach + 0.215), r * 0.40, 26, turn), mesh.ring(c + Vector3.RIGHT * s * (reach + 0.232), 0.004, 26, turn)], body, true, false)
	for x: float in [-reach + 0.35, -reach * 0.33, reach * 0.33, reach - 0.35]:
		STONE.spin(mesh, &"metall", c + Vector3.RIGHT * x, Vector3.RIGHT, [[r - 0.03, -0.06], [r + 0.025, -0.055], [r + 0.025, 0.055], [r - 0.03, 0.06]], RUST, 26)
		for s: float in [-1.0, 1.0]:
			mesh.box(&"xapa", Vector3(x, FLOOR + 0.24, s * 0.78), Vector3(0.22, 0.42, 0.34), RUST.darkened(0.2), Basis(Vector3.RIGHT, s * -0.55))
	STONE.lathe(mesh, &"xapa", c + Vector3.UP * (r - 0.10), [[0.42, 0.0], [0.42, 0.34], [0.46, 0.35], [0.46, 0.40], [0.30, 0.48], [0.004, 0.52]], body.darkened(0.15), 16)
	# Passera, baranes i escala.
	for s: float in [-1.0, 1.0]:
		mesh.box(&"obra", c + Vector3(s * 1.55, r + 0.05, 0.0), Vector3(2.0, 0.05, 0.42), WOOD)
	for s: float in [-0.21, 0.21]:
		mesh.rod(&"metall", Vector3(1.4 + s, FLOOR + 0.05, 1.20), c + Vector3(1.4 + s, r + 0.42, 0.42), 0.020, IRON, 5)
	for k in 8:
		var t := (k + 0.6) / 8.6
		var z := lerpf(1.20, 0.42, t)
		var y := lerpf(FLOOR + 0.05, c.y + r + 0.42, t)
		mesh.rod(&"metall", Vector3(1.19, y, z), Vector3(1.61, y, z), 0.014, IRON, 4)
	for s: float in [-1.0, 1.0]:
		var f := STONE.frame(Vector3(0.0, 0.0, s * (r + 0.05)), Vector3(0.0, 0.0, s))
		SIGNS.place(node, mesh, "LEVANTE 2217", f * Vector3(-1.05 * s, c.y, 0.0), f.basis, 1.50, 0.06)
	mesh.commit()


## Cotxe de segona amb balconet a cada cap: `low` per sota i crema a les finestres. `plate`: matrícula, o res.
func coach(root: Node3D, name: String, pos: Vector3, length: float, low := GREEN, bays := 8, plate := "LEVANTE 3051") -> Node3D:
	var made := _start(root, name, pos, Vector3(length, 3.9, 2.75))
	var node: Node3D = made[0]
	var mesh = made[1]
	var half := length * 0.5
	var green := low
	var cream := Color(0.72, 0.66, 0.50)
	var top := 3.50
	_chassis(mesh, length, [-half + 1.5, -half + 3.3, half - 3.3, half - 1.5])
	mesh.box(&"obra", Vector3(0.0, FLOOR + 0.02, 0.0), Vector3(length - 0.06, 0.10, 2.5), WOOD.darkened(0.3))
	var wall := half - 0.95
	mesh.box(&"obra", Vector3(0.0, 1.75, 0.0), Vector3(wall * 2.0 - 0.1, 1.05, 2.36), green.darkened(0.7))
	mesh.box(&"obra", Vector3(0.0, 2.90, 0.0), Vector3(wall * 2.0 - 0.1, 1.24, 1.6), Color(0.05, 0.045, 0.04))
	var step := wall * 2.0 / bays
	for s: float in [-1.0, 1.0]:
		var f := STONE.frame(Vector3(0.0, 0.0, s * HALF), Vector3(0.0, 0.0, s))
		STONE.box(mesh, &"xapa", f, Vector3(0.0, 1.76, -0.04), Vector3(wall * 2.0 - 0.03, 1.12, 0.09), green)
		STONE.box(mesh, &"xapa", f, Vector3(0.0, 3.36, -0.04), Vector3(wall * 2.0 - 0.03, 0.30, 0.09), cream)
		for y: float in [1.24, 2.33, 3.20]:
			STONE.box(mesh, &"metall", f, Vector3(0.0, y, 0.012), Vector3(wall * 2.0 + 0.01, 0.055, 0.055), Color(0.48, 0.38, 0.18))
		for i in bays + 1:
			STONE.box(mesh, &"xapa", f, Vector3(clampf(-wall + step * i, -wall + 0.17, wall - 0.17), 2.76, -0.04), Vector3(0.30, 0.90, 0.088), cream)
		for i in bays:
			var x := -wall + step * (i + 0.5)
			STONE.box(mesh, &"metall", f, Vector3(x, 1.78, 0.012), Vector3(step - 0.34, 0.72, 0.028), green.lightened(0.05))
			if _rng.randf() < 0.75:
				STONE.box(mesh, &"vidre", f, Vector3(x, 2.76, -0.05), Vector3(step - 0.30, 0.88, 0.02), Color.WHITE)
				STONE.box(mesh, &"metall", f, Vector3(x, 2.86, -0.035), Vector3(step - 0.27, 0.045, 0.04), cream.darkened(0.3))
			# Cortina a mitges.
			STONE.box(mesh, &"tela", f, Vector3(x - 0.22, 2.84, -0.14), Vector3((step - 0.4) * _rng.randf_range(0.25, 0.6), 0.74, 0.02), Color(0.50, 0.20, 0.15))
		if plate != "":
			SIGNS.place(node, null, plate, f * Vector3(0.0, 1.78, 0.034), f.basis, 1.28, 0.0)
		# Testera amb porta i balconet.
		var e := STONE.frame(Vector3(s * wall, 0.0, 0.0), Vector3(s, 0.0, 0.0))
		STONE.box(mesh, &"xapa", e, Vector3(0.0, 2.35, -0.05), Vector3(HALF * 2.0 - 0.02, 2.28, 0.10), green)
		STONE.box(mesh, &"metall", e, Vector3(0.0, 2.18, 0.02), Vector3(0.78, 1.90, 0.06), cream.darkened(0.25))
		STONE.box(mesh, &"vidre", e, Vector3(0.0, 2.62, 0.055), Vector3(0.52, 0.76, 0.02), Color.WHITE)
		for z: float in [-1.18, 1.18]:
			mesh.rod(&"metall", Vector3(s * (half - 0.10), FLOOR, z), Vector3(s * (half - 0.10), top, z), 0.03, IRON, 6)
			for k in 3:
				mesh.box(&"obra", Vector3(s * (half - 0.48), FLOOR - 0.30 * (k + 1), z * (1.0 + 0.06 * k)), Vector3(0.72, 0.05, 0.28), WOOD)
		for y: float in [FLOOR + 0.55, FLOOR + 1.0]:
			mesh.rod(&"metall", Vector3(s * (half - 0.10), y, -1.18), Vector3(s * (half - 0.10), y, 1.18), 0.022, IRON, 5)
		for k in 9:
			mesh.rod(&"metall", Vector3(s * (half - 0.10), FLOOR + 0.05, 0.26 * (k - 4)), Vector3(s * (half - 0.10), FLOOR + 1.0, 0.26 * (k - 4)), 0.011, IRON, 4)
	_arched_roof(mesh, half + 0.05, HALF + 0.13, top, 0.46, ROOF)
	for k in 4:
		STONE.lathe(mesh, &"xapa", Vector3((k - 1.5) * 2.6, top + 0.42, 0.0), [[0.12, 0.0], [0.12, 0.14], [0.21, 0.16], [0.17, 0.27], [0.004, 0.31]], ROOF.lightened(0.1), 10)
	mesh.commit()
	return node


func _flatbed(root: Node3D, name: String, pos: Vector3, length: float, iron_load: bool) -> void:
	var made := _start(root, name, pos, Vector3(length, 3.0, 2.65))
	var node: Node3D = made[0]
	var mesh = made[1]
	var half := length * 0.5
	_chassis(mesh, length, [-half + 2.0, half - 2.0])
	var planks := roundi(length / 0.24)
	for i in planks:
		mesh.box(&"obra", Vector3(-half + length * (i + 0.5) / planks, FLOOR + 0.03, 0.0), Vector3(length / planks - 0.014, 0.075, 2.46), WOOD.darkened(_rng.randf() * 0.35))
	for s: float in [-1.0, 1.0]:
		for i in 6:
			var x := lerpf(-half + 0.35, half - 0.35, i / 5.0)
			mesh.box(&"xapa", Vector3(x, FLOOR + 0.42, s * 1.24), Vector3(0.10, 1.02, 0.09), RUST)
		if not iron_load:
			_boards(mesh, STONE.frame(Vector3(0.0, 0.0, s * 1.20), Vector3(0.0, 0.0, s)), -half + 0.1, half - 0.1, FLOOR + 0.09, FLOOR + 0.58, Color(0.34, 0.30, 0.22), 0.1)
	var deck := FLOOR + 0.07
	if iron_load:
		# Tubs, bigues i una bobina de cable.
		for row in 3:
			for k in 5 - row:
				var z := (k - (4 - row) * 0.5) * 0.44
				var y := deck + 0.215 + 0.375 * row
				STONE.spin(mesh, &"xapa", Vector3(-2.2 + 0.12 * ((k + row) % 3), y, z), Vector3.RIGHT, [[0.17, -2.75], [0.215, -2.75], [0.215, 2.75], [0.17, 2.75], [0.165, -2.74]], RUST.lerp(Color(0.44, 0.42, 0.38), 0.25 * ((k + row) % 3)), 14)
		var hub := Vector3(3.1, deck + 0.86, 0.0)
		for s: float in [-1.0, 1.0]:
			STONE.spin(mesh, &"obra", hub + Vector3.BACK * s * 0.52, Vector3.BACK * s, [[0.12, -0.06], [0.86, -0.06], [0.86, 0.04], [0.12, 0.04]], WOOD.lightened(0.1), 20)
		STONE.spin(mesh, &"metall", hub, Vector3.BACK, [[0.60, -0.47], [0.60, 0.47]], IRON, 20)
	else:
		# Caixes lligades sota una lona i un parell de tones.
		for spec: Array in [[-3.4, 1.7, 1.25, 1.8, 0.03], [-1.35, 1.5, 0.95, 1.7, -0.05], [-3.2, 1.2, 0.80, 1.3, 0.12]]:
			var lift := 1.27 if spec == [-3.2, 1.2, 0.80, 1.3, 0.12] else 0.0
			var size := Vector3(spec[1], spec[2], spec[3])
			var turn := Basis(Vector3.UP, spec[4])
			var c := Vector3(spec[0], deck + lift + size.y * 0.5, 0.0)
			mesh.box(&"obra", c, size, WOOD.lightened(0.08), turn)
			for a: float in [-1.0, 1.0]:
				for b: float in [-1.0, 1.0]:
					mesh.box(&"obra", c + turn * Vector3(a * (size.x * 0.5 - 0.05), 0.0, b * (size.z * 0.5 + 0.012)), Vector3(0.12, size.y - 0.01, 0.045), WOOD.darkened(0.2), turn)
				mesh.box(&"obra", c + turn * Vector3(0.0, a * (size.y * 0.5 - 0.08), 0.0), Vector3(size.x + 0.01, 0.11, size.z + 0.075), WOOD.darkened(0.12), turn)
		var tarp := Color(0.40, 0.38, 0.27)
		for i in 8:
			var a0 := PI * i / 8.0
			var a1 := PI * (i + 1) / 8.0
			for k in 5:
				var x0 := 0.55 + 0.78 * k
				var bulge := 1.0 + 0.10 * sin(k * 2.1)
				var next := 1.0 + 0.10 * sin((k + 1) * 2.1)
				var p := func(x: float, a: float, g: float) -> Vector3:
					return Vector3(x, deck + pow(sin(a), 0.55) * 1.15 * g, -signf(cos(a)) * pow(absf(cos(a)), 0.6) * 1.08)
				mesh.quad(&"tela", p.call(x0 + 0.78, a0, next), p.call(x0, a0, bulge), p.call(x0, a1, bulge), p.call(x0 + 0.78, a1, next), tarp.darkened(0.05 * ((i + k) % 3)))
		for x: float in [0.55, 4.45]:
			mesh.box(&"obra", Vector3(x + (0.22 if x < 1.0 else -0.22), deck + 0.50, 0.0), Vector3(0.4, 1.0, 1.9), WOOD.darkened(0.15))
	mesh.commit()
