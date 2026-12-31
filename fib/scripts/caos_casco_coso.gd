extends RefCounted
## **El Coso per fora**: plaça de toros de tres pisos, crema i maó, amb arcs de
## ferradura rebaixats, portes vermelles i una portalada amb merlets. L'interior és
## `caos_coso_world.gd`; la porta i els llums són a `caos_casco_barrios.gd`.

const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const STONE := preload("res://scripts/caos_stonework.gd")

const SEGMENTS := 24
const CREAM := Color(0.82, 0.72, 0.52)
const BRICK := Color(0.55, 0.28, 0.18)
const PALE := Color(0.80, 0.74, 0.61)
const RED := Color(0.46, 0.10, 0.07)
const DARK := Color(0.045, 0.038, 0.034)
## [cota de baix, cota de dalt, amplada de l'arc, ampit, alçada de l'obertura]
const FLOORS := [[-0.05, 5.0, 1.62, 0.0, 3.7], [5.0, 9.5, 1.40, 6.0, 2.75], [9.5, 13.6, 1.40, 10.45, 2.45]]
const DEEP := 0.45
const PORCH_HALF := 3.7
const PORCH_TOP := 9.2
const PORCH_OUT := 0.55
## Trams que queden darrere de la portalada.
const PORCH_SEGMENTS := [0, 1, SEGMENTS - 1]


static func build(mesh, center: Vector3, radius: float) -> void:
	var half := radius * tan(PI / SEGMENTS)
	for i in SEGMENTS:
		var a := TAU * i / SEGMENTS
		var n := Vector3(sin(a), 0.0, cos(a))
		var f := STONE.frame(center + n * radius, n)
		for k in FLOORS.size():
			if k < 2 and i in PORCH_SEGMENTS:
				STONE.wall(mesh, f, -half, half, FLOORS[k][0], FLOORS[k][1], &"mitgera", CREAM, 0.5)
				continue
			_arch(mesh, f, half, k, i)
		# Pilastra de maó a cada junta.
		var joint := Basis(Vector3.UP, a + PI / SEGMENTS)
		var edge := center + joint.z * (radius / cos(PI / SEGMENTS))
		mesh.box(&"obra", edge + Vector3.UP * 6.78, Vector3(0.44, 13.6, 0.30), BRICK, joint)
		mesh.box(&"obra", edge + Vector3.UP * 14.35, Vector3(0.50, 1.30, 0.50), CREAM, joint)
		STONE.lathe(mesh, &"obra", edge + Vector3.UP * 15.0, [[0.36, 0.0], [0.30, 0.14], [0.16, 0.30], [0.22, 0.46], [0.004, 0.72]], PALE, 8)
		# Ampit de dalt.
		STONE.wall(mesh, f, -half, half, 13.6, 14.45, &"mitgera", CREAM, 0.5)
		STONE.box(mesh, &"obra", f, Vector3(0.0, 14.5, -0.12), Vector3(half * 2.0 + 0.02, 0.14, 0.44), PALE)
		var inner := STONE.frame(f.origin - n * 0.3, -n)
		STONE.wall(mesh, inner, -half, half, 13.0, 14.45, &"mitgera", CREAM, 0.5)
	for level: Array in [[-0.05, STONE.band(0.95, 0.12)], [4.72, STONE.cornice(0.42, 0.36)], [9.22, STONE.cornice(0.40, 0.32)], [13.2, STONE.cornice(0.62, 0.52)]]:
		var rings: Array = []
		for i in SEGMENTS + 1:
			var joint := Basis(Vector3.UP, TAU * (i + 0.5) / SEGMENTS)
			var ring: Array = []
			for p: Vector2 in level[1]:
				ring.append(center + joint.z * (radius + p.x) / cos(PI / SEGMENTS) + Vector3.UP * (float(level[0]) + p.y))
			rings.append(ring)
		mesh.loft(&"obra", rings, PALE if float(level[0]) > 0.0 else BRICK.darkened(0.2), true, false)
	_porch(mesh, center + Vector3(0.0, 0.0, radius))


static func _arch(mesh, f: Transform3D, half: float, level: int, i: int) -> void:
	var spec: Array = FLOORS[level]
	var w: float = spec[2]
	var hole := STONE.opening(0.0, w, spec[3], spec[4], w * 0.5, 8)
	STONE.pierced_wall(mesh, f, -half, half, spec[0], spec[1], hole, &"mitgera", CREAM, DEEP, CREAM.darkened(0.2), 0.5)
	# Dovelles de maó i crema, alternades.
	var spring: float = spec[3] + spec[4] - w * 0.5
	for k in 9:
		var a := PI * (k + 0.5) / 9.0
		var turned := f.basis * Basis(Vector3.BACK, a - PI * 0.5)
		mesh.box(&"obra", f * Vector3(cos(a) * (w * 0.5 + 0.17), spring + sin(a) * (w * 0.5 + 0.17), 0.02),
			Vector3(0.33 if w > 1.5 else 0.285, 0.34, 0.10 if k % 2 == 0 else 0.07), BRICK if k % 2 == 0 else PALE, turned)
	for s: float in [-1.0, 1.0]:
		STONE.box(mesh, &"obra", f, Vector3(s * (w * 0.5 + 0.12), spring - 0.09, 0.03), Vector3(0.34, 0.16, 0.14), PALE)
	if level == 0:
		var leaf := RED.darkened(0.10 * (i % 3))
		STONE.fill(mesh, &"obra", f, hole, -DEEP + 0.03, leaf)
		for x: float in [-0.52, -0.18, 0.18, 0.52]:
			STONE.box(mesh, &"obra", f, Vector3(x, 1.75, -DEEP + 0.05), Vector3(0.24, 2.5, 0.06), leaf.lightened(0.05))
		for y: float in [0.6, 1.8, 2.8]:
			STONE.box(mesh, &"metall", f, Vector3(0.0, y, -DEEP + 0.09), Vector3(1.4, 0.08, 0.05), DARK)
		return
	STONE.fill(mesh, &"obra", f, hole, -DEEP + 0.01, DARK)
	# Barana de ferro a cada arc.
	var y: float = spec[3]
	STONE.box(mesh, &"metall", f, Vector3(0.0, y + 0.92, -0.12), Vector3(w, 0.05, 0.05), Color(0.17, 0.16, 0.15))
	for k in 8:
		mesh.box(&"metall", f * Vector3(w * ((k + 0.5) / 8.0 - 0.5), y + 0.46, -0.12), Vector3(0.018, 0.92, 0.018), Color(0.17, 0.16, 0.15), f.basis, true)


## Portalada sud: arc gran, faixes de maó, merlets esglaonats i ulls de bou.
static func _porch(mesh, foot: Vector3) -> void:
	var f := STONE.frame(foot + Vector3.BACK * PORCH_OUT, Vector3.BACK)
	var gate := STONE.opening(0.0, 3.6, -0.05, 5.3, 1.8, 14)
	STONE.pierced_wall(mesh, f, -PORCH_HALF, PORCH_HALF, -0.05, PORCH_TOP, gate, &"mitgera", CREAM, PORCH_OUT + 0.05, CREAM.darkened(0.2), 0.7)
	STONE.fill(mesh, &"obra", f, gate, -PORCH_OUT + 0.02, DARK)
	for k in 15:
		var a := PI * (k + 0.5) / 15.0
		mesh.box(&"obra", f * Vector3(cos(a) * 2.06, 3.45 + sin(a) * 2.06, 0.03), Vector3(0.44, 0.52, 0.14 if k % 2 == 0 else 0.10),
			BRICK if k % 2 == 0 else PALE, f.basis * Basis(Vector3.BACK, a - PI * 0.5))
	for s: float in [-1.0, 1.0]:
		var end := STONE.frame(f * Vector3(s * PORCH_HALF, 0.0, 0.0), Vector3(s, 0.0, 0.0))
		STONE.wall(mesh, end, -2.4 if s < 0.0 else 0.0, 0.0 if s < 0.0 else 2.4, -0.05, PORCH_TOP, &"mitgera", CREAM, 0.7)
		for y in 12:
			var w := 0.74 if y % 2 == 0 else 0.50
			STONE.box(mesh, &"obra", f, Vector3(s * (PORCH_HALF - w * 0.5 + 0.03), 1.25 + 0.62 * y, 0.02), Vector3(w, 0.30, 0.12), BRICK)
		var c := f * Vector3(s * 2.55, 7.35, 0.0)
		var turned := f.basis * Basis(Vector3.RIGHT, PI * 0.5)
		mesh.loft(&"obra", [mesh.ring(c, 0.62, 16, turned), mesh.ring(c + Vector3.BACK * 0.14, 0.62, 16, turned), mesh.ring(c + Vector3.BACK * 0.14, 0.42, 16, turned), mesh.ring(c + Vector3.BACK * 0.02, 0.40, 16, turned)], BRICK, true, false)
		mesh.loft(&"obra", [mesh.ring(c + Vector3.BACK * 0.02, 0.41, 16, turned), mesh.ring(c + Vector3.BACK * 0.021, 0.001, 16, turned)], DARK, true, false)
	STONE.sweep(mesh, &"obra", f, STONE.straight(-PORCH_HALF - 0.02, PORCH_HALF + 0.02), 6.42, STONE.cornice(0.26, 0.24), PALE)
	STONE.sweep(mesh, &"obra", f, STONE.straight(-PORCH_HALF - 0.02, PORCH_HALF + 0.02), 8.75, STONE.cornice(0.50, 0.42), PALE)
	mesh.box(&"obra", f * Vector3(0.0, PORCH_TOP + 0.02, -0.9), Vector3(PORCH_HALF * 2.0 - 0.04, 0.12, 1.9), CREAM.darkened(0.2), f.basis)
	# Merlets que pugen cap al centre.
	for k in 9:
		var rise := 0.75 + 0.34 * (4 - absi(k - 4))
		var x := (k - 4) * 0.82
		STONE.box(mesh, &"obra", f, Vector3(x, PORCH_TOP + rise * 0.5, -0.18), Vector3(0.70, rise, 0.42), CREAM)
		STONE.box(mesh, &"obra", f, Vector3(x, PORCH_TOP + rise + 0.05, -0.18), Vector3(0.80, 0.12, 0.52), BRICK)
