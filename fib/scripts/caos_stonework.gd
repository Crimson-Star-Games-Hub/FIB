extends RefCounted
## **Obra de pedra** de Ciudad Caos 2.0: arcs, cornises corbes, columnes, estàtues,
## teulades i murs trencats. Són funcions que afegeixen vèrtexs a una malla
## compartida (`caos_facade_mesh.gd`); les col·lisions les posa qui les crida.
##
## Les peces es dibuixen en un marc local (`frame()`): X al llarg de la paret, d'esquerra
## a dreta vista de fora, Y amunt i Z cap al carrer.

const MATERIALS := preload("res://scripts/caos_facade_materials.gd")

## Mil·límetres que un marc entra dins del seu forat.
const LIP := 0.012
const ARC_STEPS := 10
const TILE := 0.17
const TILE_LIFT := 0.055
const TERRACOTTA := Color(0.56, 0.31, 0.20)
const RUIN_STEP := 0.55


static func frame(origin: Vector3, normal: Vector3) -> Transform3D:
	return Transform3D(Basis(Vector3.UP.cross(normal), Vector3.UP, normal), origin)


## Tram de mur amb un estil de `caos_facade_materials.gd`, entre dues cotes.
static func wall(mesh, f: Transform3D, x0: float, x1: float, y0: float, y1: float, style: StringName,
		color: Color, seed_value := 0.3, out := 0.0) -> void:
	_skin(mesh, f, [Vector3(x0, y0, out), Vector3(x1, y0, out), Vector3(x1, y1, out), Vector3(x0, y1, out)], style, color, seed_value)


static func _skin(mesh, f: Transform3D, p: Array, style: StringName, color: Color, seed_value: float) -> void:
	mesh.quad(&"pell", f * (p[0] as Vector3), f * (p[1] as Vector3), f * (p[2] as Vector3), f * (p[3] as Vector3), color,
		Vector2(p[0].x / 4.0, p[0].y), Vector2(p[1].x / 4.0, p[2].y),
		Vector2(float(MATERIALS.style_index(style)) + clampf(seed_value, 0.0, 0.98), 4.0))


## Contorn d'una obertura, de baix a l'esquerra a baix a la dreta. `rise` és la fletxa
## de l'arc (zero, llinda recta; la meitat de l'amplada, mig punt).
static func opening(cx: float, w: float, sill: float, height: float, rise: float, steps := ARC_STEPS) -> Array:
	var hw := w * 0.5
	var spring := sill + height - rise
	var path: Array = [Vector3(cx - hw, sill, 0.0)]
	if rise <= 0.001:
		path.append_array([Vector3(cx - hw, spring, 0.0), Vector3(cx + hw, spring, 0.0)])
	else:
		for i in steps + 1:
			var a := PI * i / steps
			path.append(Vector3(cx - cos(a) * hw, spring + sin(a) * rise, 0.0))
	path.append(Vector3(cx + hw, sill, 0.0))
	return path


## Mur amb un forat de debò: el tram `x0`–`x1`, `y0`–`y1` menys l'obertura `path`.
static func pierced_wall(mesh, f: Transform3D, x0: float, x1: float, y0: float, y1: float, path: Array,
		style: StringName, color: Color, deep: float, reveal: Color, seed_value := 0.3, out := 0.0) -> void:
	var left: Vector3 = path[0]
	var right: Vector3 = path[-1]
	wall(mesh, f, x0, left.x, y0, y1, style, color, seed_value, out)
	wall(mesh, f, right.x, x1, y0, y1, style, color, seed_value, out)
	if left.y > y0 + 0.01:
		wall(mesh, f, left.x, right.x, y0, left.y, style, color, seed_value, out)
		mesh.quad(&"obra", f * Vector3(left.x, left.y, out), f * Vector3(right.x, left.y, out),
			f * Vector3(right.x, left.y, out - deep), f * Vector3(left.x, left.y, out - deep), reveal)
	for i in path.size() - 1:
		var p: Vector3 = path[i]
		var q: Vector3 = path[i + 1]
		if q.x - p.x > 0.001:
			_skin(mesh, f, [Vector3(p.x, p.y, out), Vector3(q.x, q.y, out), Vector3(q.x, y1, out), Vector3(p.x, y1, out)], style, color, seed_value)
		mesh.quad(&"obra", f * Vector3(p.x, p.y, out), f * Vector3(p.x, p.y, out - deep),
			f * Vector3(q.x, q.y, out - deep), f * Vector3(q.x, q.y, out), reveal)


## Tapa una obertura: porta, vidre o fosca.
static func fill(mesh, key: StringName, f: Transform3D, path: Array, out: float, color: Color) -> void:
	var sill: float = path[0].y
	for i in path.size() - 1:
		var p: Vector3 = path[i]
		var q: Vector3 = path[i + 1]
		if q.x - p.x > 0.001:
			mesh.quad(key, f * Vector3(p.x, sill, out), f * Vector3(q.x, sill, out), f * Vector3(q.x, q.y, out), f * Vector3(p.x, p.y, out), color)


## Motllura de secció rectangular que resseguix `path` per fora: `thick` d'ample i de
## `back` a `front` de fondària. Els marcs entren `LIP` dins del forat, i així no
## comparteixen pla amb els brancals.
static func trail(mesh, key: StringName, f: Transform3D, path: Array, thick: float, back: float, front: float, color: Color) -> void:
	var rings: Array = []
	for i in path.size():
		var before: Vector3 = path[maxi(0, i - 1)]
		var after: Vector3 = path[mini(path.size() - 1, i + 1)]
		var here: Vector3 = path[i]
		var d0 := (here - before) if i > 0 else (after - here)
		var d1 := (after - here) if i < path.size() - 1 else (here - before)
		var n0 := Vector3(-d0.y, d0.x, 0.0).normalized()
		var n1 := Vector3(-d1.y, d1.x, 0.0).normalized()
		var n := (n0 + n1).normalized()
		n /= maxf(0.5, n.dot(n0))
		if thick > 0.0:
			here -= n * LIP
		n *= thick
		rings.append([f * (here + Vector3(0, 0, back)), f * (here + n + Vector3(0, 0, back)),
			f * (here + n + Vector3(0, 0, front)), f * (here + Vector3(0, 0, front))])
	mesh.loft(key, rings, color, true, false)


## Motllura correguda: `plan` són punts en planta d'esquerra a dreta i `profile`, la
## secció [sortint, alçada] des de darrere a dalt cap enfora i avall.
static func sweep(mesh, key: StringName, f: Transform3D, plan: Array, y: float, profile: Array, color: Color) -> void:
	var rings: Array = []
	for i in plan.size():
		var along: Vector3 = (plan[mini(plan.size() - 1, i + 1)] - plan[maxi(0, i - 1)]).normalized()
		var out := Vector3(-along.z, 0.0, along.x)
		var ring: Array = []
		for p: Vector2 in profile:
			ring.append(f * ((plan[i] as Vector3) + out * p.x + Vector3.UP * (y + p.y)))
		rings.append(ring)
	mesh.loft(key, rings, color, true, false)
	_cap(mesh, key, rings[0], rings[1], color)
	_cap(mesh, key, rings[-1], rings[-2], color)


static func _cap(mesh, key: StringName, ring: Array, inner: Array, color: Color) -> void:
	var away: Vector3 = (ring[0] - inner[0]).normalized()
	for k in range(1, ring.size() - 1):
		var b: Vector3 = ring[k]
		var c: Vector3 = ring[k + 1]
		if (b - ring[0]).cross(c - ring[0]).dot(away) < 0.0:
			var swap := b
			b = c
			c = swap
		if (b - ring[0]).cross(c - ring[0]).length() > 1e-6:
			mesh.quad(key, ring[0], b, c, c, color, Vector2.ZERO, Vector2.ONE, Vector2.ZERO, away)


## Secció d'una cornisa clàssica d'`h` metres d'alt i `d` de sortint.
static func cornice(h: float, d: float) -> Array:
	return [Vector2(-0.12, h), Vector2(d, h), Vector2(d, h * 0.80), Vector2(d * 0.82, h * 0.68), Vector2(d * 0.52, h * 0.50),
		Vector2(d * 0.46, h * 0.28), Vector2(d * 0.20, h * 0.20), Vector2(d * 0.14, 0.0), Vector2(-0.12, 0.0)]


static func band(h: float, d: float) -> Array:
	return [Vector2(-0.12, h), Vector2(d * 0.6, h), Vector2(d, h * 0.84), Vector2(d, 0.0), Vector2(-0.12, 0.0)]


static func straight(x0: float, x1: float, z := 0.0) -> Array:
	return [Vector3(x0, 0.0, z), Vector3(x1, 0.0, z)]


static func box(mesh, key: StringName, f: Transform3D, pos: Vector3, size: Vector3, color: Color) -> void:
	mesh.box(key, f * pos, size, color, f.basis)


static func lathe(mesh, key: StringName, base: Vector3, profile: Array, color: Color, sides := 16) -> void:
	var rings: Array = []
	for p: Array in profile:
		rings.append(mesh.ring(base + Vector3.UP * float(p[1]), float(p[0]), sides))
	mesh.loft(key, rings, color)


## Com `lathe`, però al voltant de qualsevol eix: rodes, topalls, esferes de rellotge.
static func spin(mesh, key: StringName, center: Vector3, axis: Vector3, profile: Array, color: Color, sides := 16) -> void:
	var side := axis.cross(Vector3.UP if absf(axis.y) < 0.9 else Vector3.RIGHT).normalized()
	var turned := Basis(side, axis, side.cross(axis))
	var rings: Array = []
	for p: Array in profile:
		rings.append(mesh.ring(center + axis * float(p[1]), float(p[0]), sides, turned))
	for i in rings.size() - 1:
		# Els discs i els caps, amb la normal del pla: amb la radial semblen cons.
		var flat := absf(float(profile[i + 1][1]) - float(profile[i][1])) < 0.6 * absf(float(profile[i + 1][0]) - float(profile[i][0]))
		mesh.loft(key, [rings[i], rings[i + 1]], color, true, not flat)


## Pilastra amb l'estil de paret donat (maó vist) a les tres cares, de `y0` a `y1`.
static func pier(mesh, f: Transform3D, x: float, y0: float, y1: float, w: float, out: float, style: StringName, color: Color) -> void:
	wall(mesh, f, x - w * 0.5, x + w * 0.5, y0, y1, style, color, 0.45, out)
	for s: float in [-1.0, 1.0]:
		wall(mesh, Transform3D(f.basis * Basis(Vector3.UP, s * PI * 0.5), f * Vector3(x + s * w * 0.5, 0.0, 0.0)), -out if s > 0.0 else -0.05, 0.05 if s > 0.0 else out, y0, y1, style, color, 0.45)


## Columna amb base, fust i capitell de fulles. `broken` la talla a aquesta part de l'alçada.
static func column(mesh, base: Vector3, h: float, r: float, color: Color, basis := Basis.IDENTITY, broken := 1.0, sides := 12) -> void:
	mesh.box(&"obra", base + Vector3.UP * r * 0.22, Vector3(r * 2.9, r * 0.5, r * 2.9), color, basis)
	var top := h * broken
	var profile: Array = [[r * 1.34, r * 0.44], [r * 1.38, r * 0.62], [r * 1.08, r * 0.78], [r * 1.20, r * 0.98], [r, r * 1.16], [r * 1.02, minf(h * 0.35, top * 0.6)]]
	if broken < 1.0:
		profile.append_array([[r * 0.96, top], [r * 0.45, top + r * 0.5], [0.004, top + r * 0.35]])
		lathe(mesh, &"obra", base, profile, color, sides)
		return
	profile.append_array([[r * 0.86, h - r * 2.6], [r * 1.02, h - r * 2.5], [r * 0.88, h - r * 2.36], [r * 1.06, h - r * 1.5], [r * 1.42, h - r * 0.32]])
	lathe(mesh, &"obra", base, profile, color, sides)
	for i in 8:
		var turn := Basis(Vector3.UP, TAU * (i + 0.5) / 8.0)
		var low := i % 2 == 0
		mesh.box(&"obra", base + Vector3.UP * (h - r * (1.85 if low else 1.05)) + turn.z * r * (1.02 if low else 1.24),
			Vector3(r * 0.46, r * 0.95, r * 0.18), color.lightened(0.05), turn * Basis(Vector3.RIGHT, 0.36))
	mesh.box(&"obra", base + Vector3.UP * (h - r * 0.16), Vector3(r * 3.0, r * 0.36, r * 3.0), color, basis)


## Figura amb túnica, d'`h` metres. Sense cap si `headless`.
static func statue(mesh, base: Vector3, h: float, basis: Basis, color: Color, headless := false, arm := 1.0) -> void:
	var rings: Array = []
	for p: Array in [[0.0, 0.17, 0.15, 0.0], [0.10, 0.165, 0.14, 0.0], [0.34, 0.13, 0.12, 0.02], [0.55, 0.125, 0.105, 0.0], [0.72, 0.155, 0.10, -0.01], [0.80, 0.14, 0.085, 0.0], [0.835, 0.045, 0.045, 0.0]]:
		var ring: Array = []
		for k in 12:
			var a := -TAU * k / 12.0
			var fold := 1.0 + (0.09 if k % 2 == 0 else -0.05) * (1.0 - float(p[0]))
			ring.append(base + basis * Vector3(cos(a) * float(p[1]) * fold + float(p[3]), float(p[0]), sin(a) * float(p[2]) * fold) * h)
		rings.append(ring)
	mesh.loft(&"obra", rings, color)
	mesh.box(&"obra", base + Vector3.UP * 0.02, Vector3(h * 0.42, 0.14, h * 0.36), color, basis)
	if not headless:
		var c := base + basis * Vector3(0.0, 0.905, 0.01) * h
		mesh.loft(&"obra", [mesh.ring(c - Vector3.UP * h * 0.08, h * 0.026, 8), mesh.ring(c - Vector3.UP * h * 0.035, h * 0.050, 8),
			mesh.ring(c + Vector3.UP * h * 0.02, h * 0.056, 8), mesh.ring(c + Vector3.UP * h * 0.065, h * 0.012, 8)], color)
	var shoulder := base + basis * Vector3(0.13 * arm, 0.76, 0.02) * h
	var elbow := base + basis * Vector3(0.19 * arm, 0.60, 0.07) * h
	mesh.rod(&"obra", shoulder, elbow, h * 0.034, color, 6)
	mesh.rod(&"obra", elbow, base + basis * Vector3(0.10 * arm, 0.66, 0.17) * h, h * 0.028, color, 6)


## Teulada a quatre aigües sobre el rectangle `a`–`b` (planta), amb les canals marcades.
static func tile_roof(mesh, a: Vector2, b: Vector2, y: float, rise: float, over := 0.45, color := TERRACOTTA) -> void:
	var lo := a - Vector2.ONE * over
	var hi := b + Vector2.ONE * over
	var half := minf(hi.x - lo.x, hi.y - lo.y) * 0.5
	var corners := [Vector3(lo.x, y, hi.y), Vector3(hi.x, y, hi.y), Vector3(hi.x, y, lo.y), Vector3(lo.x, y, lo.y)]
	for side in 4:
		var from: Vector3 = corners[side]
		var to: Vector3 = corners[(side + 1) % 4]
		var length := from.distance_to(to)
		var dir := (to - from) / length
		var inward := Vector3.UP.cross(dir)
		var count := maxi(4, roundi(length / TILE / 2.0) * 2)
		var prev: Array = []
		for i in count + 1:
			var s := length * i / count
			var run := minf(minf(s, length - s), half)
			var low := from + dir * s + Vector3.UP * (TILE_LIFT if i % 2 == 1 else 0.0)
			var high := low + inward * run + Vector3.UP * rise * run / half
			if not prev.is_empty():
				mesh.quad(&"obra", prev[0], low, high, prev[1], color.darkened(0.16 * absf(sin(i * 12.9))))
			prev = [low, high]
		# Sota del ràfec.
		mesh.quad(&"obra", from + Vector3.DOWN * 0.03, from + inward * over + dir * over + Vector3.DOWN * 0.03,
			to + inward * over - dir * over + Vector3.DOWN * 0.03, to + Vector3.DOWN * 0.03, color.darkened(0.35))


## Mur trencat d'`a` a `b`: cares amb l'estil donat i la part de dalt dentada.
static func ruin(mesh, a: Vector3, b: Vector3, height: float, thick: float, style: StringName, color: Color, rng: RandomNumberGenerator) -> void:
	var dir := (b - a).normalized()
	var length := a.distance_to(b)
	var normal := dir.cross(Vector3.UP)
	var front := frame(a + normal * thick * 0.5, normal)
	var back := frame(b - normal * thick * 0.5, -normal)
	var count := maxi(3, roundi(length / RUIN_STEP))
	var tops: Array[float] = []
	for i in count + 1:
		var t := float(i) / count
		tops.append(maxf(0.35, height * (1.0 - 0.62 * t * t) + rng.randf_range(-0.28, 0.22)))
	for i in count:
		var x0 := length * i / count
		var x1 := length * (i + 1) / count
		var y0 := tops[i]
		var y1 := tops[i + 1]
		_skin(mesh, front, [Vector3(x0, -0.05, 0), Vector3(x1, -0.05, 0), Vector3(x1, y1, 0), Vector3(x0, y0, 0)], style, color, 0.4)
		_skin(mesh, back, [Vector3(length - x1, -0.05, 0), Vector3(length - x0, -0.05, 0), Vector3(length - x0, y0, 0), Vector3(length - x1, y1, 0)], style, color, 0.4)
		mesh.quad(&"obra", front * Vector3(x0, y0, 0), front * Vector3(x1, y1, 0), front * Vector3(x1, y1, -thick), front * Vector3(x0, y0, -thick), color.darkened(0.12))
	for end: Array in [[a, -dir, tops[0]], [b, dir, tops[-1]]]:
		wall(mesh, frame(end[0], end[1]), -thick * 0.5, thick * 0.5, -0.05, end[2], style, color)


## Finestra sencera: vidre, fusteria, marc de pedra i ampit. `shutter` hi afegeix
## porticons oberts.
static func window(mesh, f: Transform3D, path: Array, out: float, stone: Color, wood: Color, shutter := Color.TRANSPARENT) -> void:
	var a: Vector3 = path[0]
	var b: Vector3 = path[-1]
	var top := 0.0
	for p: Vector3 in path:
		top = maxf(top, p.y)
	var mid := (a.x + b.x) * 0.5
	fill(mesh, &"vidre", f, path, out + 0.02, Color.WHITE)
	trail(mesh, &"metall", f, path, -0.07, out - 0.03, out + 0.06, wood)
	box(mesh, &"metall", f, Vector3(mid, (a.y + top) * 0.5, out + 0.028), Vector3(0.09, top - a.y - 0.04, 0.05), wood)
	for t: float in [0.36, 0.70]:
		box(mesh, &"metall", f, Vector3(mid, lerpf(a.y, top, t), out + 0.026), Vector3(b.x - a.x - 0.06, 0.05, 0.045), wood)
	trail(mesh, &"obra", f, path, 0.20, out - 0.06, out + 0.12, stone)
	box(mesh, &"obra", f, Vector3(mid, a.y - 0.07, out + 0.10), Vector3(b.x - a.x + 0.56, 0.15, 0.36), stone)
	if shutter.a > 0.0:
		var h: float = (path[1] as Vector3).y - a.y
		for s: float in [-1.0, 1.0]:
			var w: float = (b.x - a.x) * 0.46
			box(mesh, &"metall", f, Vector3(mid + s * ((b.x - a.x) * 0.5 + 0.22 + w * 0.5), a.y + h * 0.5, out + 0.05), Vector3(w, h, 0.05), shutter)
			for k in 3:
				box(mesh, &"metall", f, Vector3(mid + s * ((b.x - a.x) * 0.5 + 0.22 + w * 0.5), a.y + h * (k + 0.5) / 3.0, out + 0.078), Vector3(w - 0.16, h / 3.0 - 0.14, 0.02), shutter.darkened(0.22))
