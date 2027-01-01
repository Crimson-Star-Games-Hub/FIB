extends "res://scripts/caos_street.gd"
## **Carrers d'El Arrabal 2.0**: l'Avenida de la Fama, la plaça del mercat, la
## pista del solar de ponent, palmeres seques, moreres i l'autobús que no va
## arribar a la parada. El pati de les Barracas es queda de terra.

const BUS := preload("res://scripts/caos_bus.gd")

## [tipus, x0, z0, x1, z1]
const SURFACES := [
	[&"asfalt", -4.6, -35.9, 4.6, 60.0],
	[&"vorera", -11.4, 22.0, -4.6, 43.2],
	[&"vorera", -9.2, -35.2, -4.6, -9.0],
	[&"vorera", 4.6, 23.0, 14.4, 43.2],
	[&"vorera", 4.6, -6.0, 9.3, 23.0],
	[&"vorera", 4.6, -35.2, 9.3, -16.8],
	[&"plaza", -32.6, -9.0, -4.6, 22.0],
	[&"plaza", 4.6, -16.8, 24.0, -6.0],
	[&"plaza", 9.3, 3.4, 19.0, 13.4],
]
const KERBS := [[-4.6, -35.2, -4.6, 43.2], [4.6, -35.2, 4.6, 43.2]]

## [x, z, alçada, seca]
const PALMS := [
	[-6.8, 28.0, 10.4, false], [-6.8, 34.0, 8.8, true], [-6.8, 39.6, 11.2, false],
	[6.9, 22.6, 9.6, true], [6.9, 33.6, 11.0, false], [6.9, 39.6, 9.2, false],
	[-5.4, -12.0, 10.0, false], [-5.4, -20.0, 9.0, true], [-5.4, -28.0, 11.4, false],
	[5.6, -14.0, 9.4, false], [5.6, -21.0, 10.8, true], [5.6, -28.0, 9.8, false],
]
## [x, z, radi, alçada del tronc]
const MULBERRIES := [
	[7.2, 12.9, 1.9, 2.4], [7.2, 19.0, 1.7, 2.3], [-6.9, 19.6, 2.0, 2.5], [-28.6, -7.2, 2.1, 2.5], [23.0, -8.8, 1.9, 2.4],
]
const BUS_POS := Vector3(-3.1, 0.0, 29.4)

## Pista del barri: [x0, z0, x1, z1].
const COURT := [-27.0, -33.0, -12.0, -13.4]
const COURT_COLOR := Color(0.27, 0.37, 0.31)
const LINE_COLOR := Color(0.66, 0.64, 0.56)
const LINE := 0.08
const LINE_Y := 0.026
const GOAL := Vector2(3.0, 2.0)
const PIPE := Color(0.56, 0.54, 0.50)


func _init(builder) -> void:
	super(builder)
	_rng.seed = 30002


func build(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "CarrersDelArrabal"
	root.add_child(node)
	var mesh = _ground_mesh(node, {&"pista": MATERIALS.pieces()[&"formigo"]})
	_lay(mesh, SURFACES, KERBS)
	await _b.respira()
	_court(node, mesh)
	await _b.respira()
	mesh.commit()
	await _b.respira()
	var trees = MESH.new(node, "Arbres", MATERIALS.pieces())
	for p: Array in PALMS:
		_pit(trees, p[0], p[1])
		PLANTS.palm(trees, Vector3(p[0], 0.0, p[1]), p[2], _rng, p[3])
		await _b.respira()
		_trunk(node, p[0], p[1])
	for t: Array in MULBERRIES:
		_pit(trees, t[0], t[1])
		PLANTS.mulberry(trees, Vector3(t[0], 0.0, t[1]), t[2], t[3], _rng)
		await _b.respira()
		_trunk(node, t[0], t[1])
	trees.commit()
	await _b.respira()
	var bus = MESH.new(node, "Autobus", MATERIALS.pieces())
	BUS.build(node, bus, BUS_POS, _rng)
	await _b.respira()
	bus.commit()
	await _b.respira()
	_b.add_collision_box(node, Vector3(BUS.WIDTH, BUS.HEIGHT, BUS.LENGTH), BUS_POS + Vector3.UP * BUS.HEIGHT * 0.5, 0.0, "ColisioAutobus")


func _flat(mesh, key: StringName, x0: float, z0: float, x1: float, z1: float, y: float, color: Color) -> void:
	mesh.quad(key, Vector3(x0, y, z1), Vector3(x1, y, z1), Vector3(x1, y, z0), Vector3(x0, y, z0), color)


## Pista de futbet amb dues porteries, una cistella i una grada de formigó.
func _court(node: Node3D, mesh) -> void:
	var x0: float = COURT[0]
	var z0: float = COURT[1]
	var x1: float = COURT[2]
	var z1: float = COURT[3]
	var mid := Vector2((x0 + x1) * 0.5, (z0 + z1) * 0.5)
	_flat(mesh, &"pista", x0, z0, x1, z1, Y[&"pista"], COURT_COLOR)
	var a := [x0 + 0.8, z0 + 1.0, x1 - 0.8, z1 - 1.0]
	for side: Array in [[a[0], a[1], a[2], a[1] + LINE], [a[0], a[3] - LINE, a[2], a[3]], [a[0], mid.y - LINE * 0.5, a[2], mid.y + LINE * 0.5]]:
		_flat(mesh, &"pista", side[0], side[1], side[2], side[3], LINE_Y, LINE_COLOR)
	for x: float in [a[0], a[2] - LINE]:
		for part: Array in [[a[1] + LINE, mid.y - LINE * 0.5], [mid.y + LINE * 0.5, a[3] - LINE]]:
			_flat(mesh, &"pista", x, part[0], x + LINE, part[1], LINE_Y, LINE_COLOR)
	# Cercle central i àrees, fets de trams curts.
	for arc: Array in [[mid, 2.2, 0.0, TAU, 28], [Vector2(mid.x, a[1]), 3.6, 0.0, PI, 18], [Vector2(mid.x, a[3]), 3.6, PI, TAU, 18]]:
		var c: Vector2 = arc[0]
		for i in int(arc[4]):
			var t0 := lerpf(arc[2], arc[3], float(i) / arc[4])
			var t1 := lerpf(arc[2], arc[3], float(i + 1) / arc[4])
			var points: Array = []
			for spec: Array in [[t1, 0.0], [t0, 0.0], [t0, LINE], [t1, LINE]]:
				var p := c + Vector2(cos(spec[0]), sin(spec[0])) * (float(arc[1]) - float(spec[1]))
				points.append(Vector3(p.x, LINE_Y + 0.002, p.y))
			mesh.quad(&"pista", points[0], points[1], points[2], points[3], LINE_COLOR)
	for end: Array in [[a[1], -1.0], [a[3], 1.0]]:
		_goal(node, mesh, Vector3(mid.x, 0.0, end[0]), end[1])
	_hoop(node, mesh, Vector3(x1 + 0.35, 0.0, mid.y))
	for step in 2:
		var h := 0.42 * (step + 1)
		var c := Vector3(x0 - 1.0 - 0.7 * step, h * 0.5 - 0.02, mid.y)
		mesh.box(&"formigo", c, Vector3(0.7, h + 0.04, 9.0), Color(0.52, 0.50, 0.45).darkened(0.08 * step))
		_b.add_collision_box(node, Vector3(0.7, h, 9.0), c, 0.0, "ColisioGrada")


func _goal(node: Node3D, mesh, pos: Vector3, back: float) -> void:
	var half := GOAL.x * 0.5
	for s: float in [-1.0, 1.0]:
		var foot := pos + Vector3(s * half, 0.0, 0.0)
		for i in 5:
			mesh.rod(&"metall", foot + Vector3.UP * GOAL.y * i / 5.0, foot + Vector3.UP * GOAL.y * (i + 1) / 5.0, 0.045,
				Color(0.50, 0.16, 0.12) if i % 2 == 0 else PIPE, 8)
		mesh.rod(&"metall", foot + Vector3.UP * GOAL.y, foot + Vector3(0.0, 0.03, back * 0.9), 0.022, PIPE.darkened(0.3), 5)
		_b.add_collision_box(node, Vector3(0.12, GOAL.y, 0.12), foot + Vector3.UP * GOAL.y * 0.5, 0.0, "ColisioPorteria")
	mesh.rod(&"metall", pos + Vector3(-half, GOAL.y, 0.0), pos + Vector3(half, GOAL.y, 0.0), 0.045, PIPE, 8)
	mesh.rod(&"metall", pos + Vector3(-half, 0.03, back * 0.9), pos + Vector3(half, 0.03, back * 0.9), 0.022, PIPE.darkened(0.3), 5)


func _hoop(node: Node3D, mesh, foot: Vector3) -> void:
	var top := foot + Vector3.UP * 3.25
	mesh.rod(&"metall", foot, top, 0.07, PIPE.darkened(0.25), 8)
	mesh.rod(&"metall", top - Vector3.UP * 0.05, top + Vector3(-0.95, 0.05, 0.0), 0.045, PIPE.darkened(0.25), 6)
	mesh.box(&"obra", top + Vector3(-0.98, 0.12, 0.0), Vector3(0.05, 1.05, 1.7), Color(0.70, 0.67, 0.58))
	for i in 14:
		var t0 := TAU * i / 14.0
		var t1 := TAU * (i + 1) / 14.0
		var c := top + Vector3(-1.27, -0.22, 0.0)
		mesh.rod(&"metall", c + Vector3(cos(t0), 0.0, sin(t0)) * 0.23, c + Vector3(cos(t1), 0.0, sin(t1)) * 0.23, 0.011, Color(0.55, 0.22, 0.10), 4)
	_b.add_collision_box(node, Vector3(0.24, 3.0, 0.24), foot + Vector3.UP * 1.5, 0.0, "ColisioCistella")
