extends RefCounted
## **Torre de la catedral** amb els acabats definitius. Les mides són les de
## `caos_landmarks.gd`, que la segueix fent simple als districtes on només es veu de
## fons. És l'única cosa del barri que segueix sencera, tret d'un templet.

const LANDMARKS := preload("res://scripts/caos_landmarks.gd")
const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const STONE := preload("res://scripts/caos_stonework.gd")

const GOLD := Color(0.67, 0.55, 0.375)
const PALE := Color(0.725, 0.63, 0.47)
const DARK := Color(0.04, 0.037, 0.034)
const BRONZE := Color(0.24, 0.27, 0.20)
const TILE := Color(0.34, 0.40, 0.44)
const SIDES := [Vector3.BACK, Vector3.RIGHT, Vector3.FORWARD, Vector3.LEFT]
const FIRST := 22.0
const SECOND := 37.0
const THIRD := 46.0
const DRUM := 52.0


static func build(b, parent: Node3D, pos: Vector3) -> Node3D:
	var node := Node3D.new()
	node.name = "TorreCatedral"
	parent.add_child(node)
	var mesh = MESH.new(node, "Torre", MATERIALS.pieces())
	var w: float = LANDMARKS.CATHEDRAL_TOWER_WIDTH
	_first(mesh, pos, w)
	await b.respira()
	_second(mesh, pos, w * 0.9)
	await b.respira()
	_belfry(mesh, pos, w * 0.68)
	_pavilions(mesh, pos, w * 0.41)
	await b.respira()
	_dome(mesh, pos, w)
	mesh.commit()
	b.add_collision_box(node, Vector3(w, FIRST, w), pos + Vector3.UP * FIRST * 0.5, 0.0, "ColisioTorreCatedral")
	return node


## Marcs de les quatre cares d'un cos quadrat d'amplada `w`.
static func _faces(pos: Vector3, w: float) -> Array:
	return SIDES.map(func(n: Vector3) -> Transform3D: return STONE.frame(pos + n * w * 0.5, n))


## Cos quadrat: quatre cares de carreu, pilastres a les cantonades i cornisa.
static func _tier(mesh, pos: Vector3, w: float, y0: float, y1: float, pilaster: float, crown: float) -> void:
	for f: Transform3D in _faces(pos, w):
		STONE.wall(mesh, f, -w * 0.5, w * 0.5, y0, y1, &"carreu", GOLD)
		for s: float in [-1.0, 1.0]:
			STONE.box(mesh, &"obra", f, Vector3(s * (w * 0.5 - pilaster * 0.5 - 0.10), (y0 + y1) * 0.5, 0.08), Vector3(pilaster, y1 - y0 - 0.02, 0.26), PALE)
			STONE.box(mesh, &"obra", f, Vector3(s * (w * 0.5 - pilaster * 0.5 - 0.10), y1 - crown - 0.35, 0.13), Vector3(pilaster + 0.22, 0.5, 0.40), PALE)
	_ring(mesh, pos, w, y1 - crown, STONE.cornice(crown, 0.72), PALE)
	mesh.box(&"obra", pos + Vector3.UP * (y1 - 0.1), Vector3(w + 0.9, 0.16, w + 0.9), GOLD.darkened(0.12))


## Motllura que fa la volta a un cos quadrat, amb els angles a biaix.
static func _ring(mesh, pos: Vector3, w: float, y: float, profile: Array, color: Color) -> void:
	var rings: Array = []
	for k in 5:
		var diag := (Basis(Vector3.UP, PI * 0.5 * (k % 4)) * Vector3(-1.0, 0.0, 1.0))
		var ring: Array = []
		for p: Vector2 in profile:
			ring.append(pos + diag * (w * 0.5 + p.x) + Vector3.UP * (y + p.y))
		rings.append(ring)
	mesh.loft(&"obra", rings, color, true, false)


static func _first(mesh, pos: Vector3, w: float) -> void:
	_tier(mesh, pos, w, -0.06, FIRST, 1.25, 1.2)
	_ring(mesh, pos, w, -0.05, STONE.band(2.05, 0.34), GOLD.darkened(0.14))
	_ring(mesh, pos, w, 9.6, STONE.cornice(0.8, 0.50), PALE)
	for f: Transform3D in _faces(pos, w):
		# Plafons enfonsats, escut i finestra cega.
		_panel(mesh, f, Vector2(5.4, 5.6), 5.9)
		_panel(mesh, f, Vector2(5.4, 9.2), 15.5)
		var blind := STONE.opening(0.0, 2.1, 12.4, 4.9, 1.05, 12)
		STONE.fill(mesh, &"obra", f, blind, 0.03, DARK)
		STONE.trail(mesh, &"obra", f, blind, 0.34, -0.1, 0.36, PALE)
		STONE.box(mesh, &"obra", f, Vector3(0.0, 12.25, 0.24), Vector3(3.2, 0.32, 0.72), PALE)
		for s: float in [-1.0, 1.0]:
			STONE.column(mesh, f * Vector3(1.72 * s, 12.4, 0.36), 4.6, 0.20, PALE, f.basis, 1.0, 10)
		STONE.sweep(mesh, &"obra", f, STONE.straight(-2.3, 2.3, 0.10), 17.45, STONE.cornice(0.5, 0.55), PALE)
		_gable(mesh, f, 0.0, 17.95, 4.3, 1.3)
		_shield(mesh, f, Vector3(0.0, 6.1, 0.05), 1.5)
		var slit := STONE.opening(0.0, 0.62, 2.7, 1.5, 0.0)
		STONE.fill(mesh, &"obra", f, slit, 0.03, DARK)
		STONE.trail(mesh, &"obra", f, slit, 0.20, -0.1, 0.20, PALE)


static func _panel(mesh, f: Transform3D, size: Vector2, y: float) -> void:
	STONE.trail(mesh, &"obra", f, [Vector3(-size.x * 0.5, y - size.y * 0.5, 0), Vector3(-size.x * 0.5, y + size.y * 0.5, 0),
		Vector3(size.x * 0.5, y + size.y * 0.5, 0), Vector3(size.x * 0.5, y - size.y * 0.5, 0)], 0.22, -0.1, 0.14, PALE)
	STONE.box(mesh, &"obra", f, Vector3(0.0, y - size.y * 0.5 - 0.11, 0.02), Vector3(size.x + 0.44, 0.22, 0.23), PALE)


static func _gable(mesh, f: Transform3D, x: float, y: float, w: float, h: float) -> void:
	STONE.trail(mesh, &"obra", f, [Vector3(x - w * 0.5, y, 0), Vector3(x, y + h, 0), Vector3(x + w * 0.5, y, 0)], 0.26, -0.1, 0.52, PALE)


## Escut d'armes amb corona, sense cap símbol real.
static func _shield(mesh, f: Transform3D, c: Vector3, size: float) -> void:
	var path: Array = [Vector3(c.x - size * 0.42, c.y - size * 0.05, 0), Vector3(c.x - size * 0.45, c.y + size * 0.5, 0), Vector3(c.x + size * 0.45, c.y + size * 0.5, 0),
		Vector3(c.x + size * 0.42, c.y - size * 0.05, 0), Vector3(c.x + size * 0.22, c.y - size * 0.42, 0), Vector3(c.x, c.y - size * 0.56, 0), Vector3(c.x - size * 0.22, c.y - size * 0.42, 0)]
	path.append(path[0])
	STONE.trail(mesh, &"obra", f, path, 0.16, -0.05, c.z + 0.30, PALE)
	STONE.box(mesh, &"obra", f, Vector3(c.x, c.y + size * 0.05, c.z + 0.02), Vector3(size * 0.82, size * 0.86, 0.22), GOLD)
	STONE.box(mesh, &"obra", f, Vector3(c.x, c.y + size * 0.05, c.z + 0.12), Vector3(size * 0.12, size * 0.84, 0.10), PALE)
	STONE.box(mesh, &"obra", f, Vector3(c.x, c.y + size * 0.12, c.z + 0.115), Vector3(size * 0.80, size * 0.12, 0.10), PALE)
	for k in 5:
		STONE.lathe(mesh, &"obra", f * Vector3(c.x + (k - 2) * size * 0.20, c.y + size * 0.60, c.z + 0.12), [[0.11, 0.0], [0.05, 0.16], [0.10, 0.30], [0.004, 0.42]], PALE, 7)


static func _second(mesh, pos: Vector3, w: float) -> void:
	_tier(mesh, pos, w, FIRST - 0.2, SECOND, 1.0, 1.1)
	for f: Transform3D in _faces(pos, w):
		var hole := STONE.opening(0.0, 2.0, 24.4, 5.2, 1.0, 12)
		STONE.fill(mesh, &"obra", f, hole, 0.03, DARK)
		STONE.trail(mesh, &"obra", f, hole, 0.32, -0.1, 0.34, PALE)
		for s: float in [-1.0, 1.0]:
			STONE.box(mesh, &"obra", f, Vector3(s * 2.05, 27.2, 0.10), Vector3(0.56, 6.6, 0.32), PALE)
		STONE.sweep(mesh, &"obra", f, STONE.straight(-2.6, 2.6, 0.12), 30.5, STONE.cornice(0.5, 0.50), PALE)
		_gable(mesh, f, 0.0, 31.0, 4.8, 1.2)
		_balustrade(mesh, f, 3.0, 24.4, 0.55)
		# Rellotge aturat.
		var c := f * Vector3(0.0, 33.85, 0.0)
		var turned := f.basis * Basis(Vector3.RIGHT, PI * 0.5)
		mesh.loft(&"obra", [mesh.ring(c, 1.22, 20, turned), mesh.ring(c + f.basis.z * 0.26, 1.22, 20, turned), mesh.ring(c + f.basis.z * 0.26, 1.02, 20, turned), mesh.ring(c + f.basis.z * 0.12, 1.0, 20, turned), mesh.ring(c + f.basis.z * 0.12, 0.002, 20, turned)], PALE, true, false)
		for i in 12:
			var a := TAU * i / 12.0
			STONE.box(mesh, &"metall", f, Vector3(sin(a) * 0.86, 33.85 + cos(a) * 0.86, 0.15), Vector3(0.07, 0.07, 0.04), DARK)
		mesh.rod(&"metall", f * Vector3(0.0, 33.85, 0.17), f * Vector3(-0.42, 34.2, 0.17), 0.04, DARK, 4)
		mesh.rod(&"metall", f * Vector3(0.0, 33.85, 0.17), f * Vector3(0.18, 33.12, 0.17), 0.03, DARK, 4)


static func _balustrade(mesh, f: Transform3D, w: float, y: float, out: float) -> void:
	STONE.box(mesh, &"obra", f, Vector3(0.0, y - 0.10, out * 0.5), Vector3(w, 0.26, out + 0.2), PALE)
	STONE.box(mesh, &"obra", f, Vector3(0.0, y + 0.96, out), Vector3(w, 0.16, 0.30), PALE)
	for i in 7:
		STONE.lathe(mesh, &"obra", f * Vector3((i / 6.0 - 0.5) * (w - 0.3), y + 0.02, out), [[0.09, 0.0], [0.05, 0.12], [0.12, 0.34], [0.05, 0.66], [0.09, 0.88]], PALE, 6)


## Cos de campanes, amb els forats oberts de debò.
static func _belfry(mesh, pos: Vector3, w: float) -> void:
	var y0 := SECOND - 0.2
	for f: Transform3D in _faces(pos, w):
		for s: float in [-1.0, 1.0]:
			var hole := STONE.opening(s * w * 0.235, 1.75, y0 + 1.5, 4.9, 0.87, 10)
			STONE.pierced_wall(mesh, f, minf(0.0, s * w * 0.5), maxf(0.0, s * w * 0.5), y0, THIRD, hole, &"carreu", GOLD, 0.75, GOLD.darkened(0.2))
			STONE.trail(mesh, &"obra", f, hole, 0.22, -0.1, 0.20, PALE)
			STONE.box(mesh, &"obra", f, Vector3(s * (w * 0.5 - 0.34), (y0 + THIRD) * 0.5, 0.08), Vector3(0.52, THIRD - y0 - 0.02, 0.24), PALE)
			mesh.rod(&"obra", f * Vector3(s * w * 0.235 - 0.9, y0 + 5.2, -0.4), f * Vector3(s * w * 0.235 + 0.9, y0 + 5.2, -0.4), 0.10, Color(0.26, 0.17, 0.10), 6)
			STONE.lathe(mesh, &"obra", f * Vector3(s * w * 0.235, y0 + 3.5, -0.4), [[0.60, 0.0], [0.52, 0.14], [0.40, 0.55], [0.34, 1.05], [0.22, 1.35], [0.05, 1.45], [0.05, 1.7]], BRONZE, 12)
		STONE.box(mesh, &"obra", f, Vector3(0.0, (y0 + THIRD) * 0.5, 0.08), Vector3(0.50, THIRD - y0 - 0.02, 0.24), PALE)
	_ring(mesh, pos, w, THIRD - 1.0, STONE.cornice(1.0, 0.66), PALE)
	mesh.box(&"obra", pos + Vector3.UP * (THIRD - 0.12), Vector3(w + 0.8, 0.16, w + 0.8), GOLD.darkened(0.12))
	mesh.box(&"obra", pos + Vector3.UP * (y0 + 0.75), Vector3(w - 1.6, 1.4, w - 1.6), DARK)


## Els templets de les cantonades. En falta un: només en queda la base i una columna.
static func _pavilions(mesh, pos: Vector3, reach: float) -> void:
	for k in 4:
		var c := pos + Basis(Vector3.UP, PI * 0.5 * k) * Vector3(reach, SECOND - 0.05, reach)
		mesh.box(&"obra", c + Vector3.UP * 0.2, Vector3(1.8, 0.42, 1.8), PALE)
		var broken := k == 0
		for i in 4:
			if broken and i != 2:
				continue
			var q := c + Basis(Vector3.UP, PI * 0.5 * i) * Vector3(0.58, 0.4, 0.58)
			STONE.column(mesh, q, 2.2, 0.13, PALE, Basis.IDENTITY, 0.6 if broken else 1.0, 8)
		if broken:
			continue
		mesh.box(&"obra", c + Vector3.UP * 2.76, Vector3(1.75, 0.34, 1.75), PALE)
		STONE.lathe(mesh, &"obra", c + Vector3.UP * 2.9, [[0.80, 0.0], [0.76, 0.35], [0.55, 0.78], [0.18, 1.02], [0.10, 1.25], [0.16, 1.42], [0.004, 1.75]], GOLD, 12)


static func _dome(mesh, pos: Vector3, w: float) -> void:
	var r := w * 0.27
	STONE.lathe(mesh, &"obra", pos, [[r, THIRD - 0.2], [r, DRUM]], GOLD, 24)
	for i in 8:
		var turn := Basis(Vector3.UP, TAU * i / 8.0)
		var f := Transform3D(turn, pos + turn.z * (r - 0.03))
		var hole := STONE.opening(0.0, 0.95, THIRD + 1.2, 3.1, 0.47, 8)
		STONE.fill(mesh, &"obra", f, hole, 0.05, DARK)
		STONE.trail(mesh, &"obra", f, hole, 0.20, -0.1, 0.24, PALE)
		var between := Basis(Vector3.UP, TAU * (i + 0.5) / 8.0)
		mesh.box(&"obra", pos + between.z * (r + 0.06) + Vector3.UP * (THIRD + DRUM) * 0.5, Vector3(0.50, DRUM - THIRD, 0.34), PALE, between)
	STONE.lathe(mesh, &"obra", pos, [[r, DRUM - 0.7], [r + 0.22, DRUM - 0.55], [r + 0.26, DRUM - 0.3], [r + 0.55, DRUM - 0.15], [r + 0.55, DRUM + 0.05], [r * 0.9, DRUM + 0.12]], PALE, 24)
	# Cúpula nervada.
	var profile := [[r * 1.04, 0.0], [r * 1.08, 0.7], [r * 1.0, 1.5], [r * 0.80, 2.3], [r * 0.50, 2.95], [0.95, 3.2]]
	var top := pos + Vector3.UP * (DRUM + 0.08)
	STONE.lathe(mesh, &"obra", top, profile, TILE, 24)
	for i in 8:
		var turn := Basis(Vector3.UP, TAU * (i + 0.5) / 8.0)
		for k in profile.size() - 1:
			mesh.rod(&"obra", top + turn.z * float(profile[k][0]) + Vector3.UP * float(profile[k][1]), top + turn.z * float(profile[k + 1][0]) + Vector3.UP * float(profile[k + 1][1]), 0.13, PALE, 5)
	# Llanterna, bola i penell.
	STONE.lathe(mesh, &"obra", top, [[1.05, 3.1], [1.05, 3.35], [0.74, 3.4], [0.74, 5.2], [1.02, 5.3], [1.02, 5.5], [0.70, 5.9], [0.22, 6.3], [0.14, 6.6]], PALE, 12)
	for i in 6:
		var turn := Basis(Vector3.UP, TAU * i / 6.0)
		mesh.box(&"obra", top + turn.z * 0.70 + Vector3.UP * 4.3, Vector3(0.34, 1.35, 0.12), DARK, turn)
	STONE.lathe(mesh, &"llauto", top, [[0.05, 6.5], [0.30, 6.8], [0.30, 7.0], [0.05, 7.3], [0.05, 8.8], [0.004, 9.9]], Color.WHITE, 10)
	mesh.box(&"llauto", top + Vector3.UP * 8.7, Vector3(0.95, 0.09, 0.07), Color.WHITE)
