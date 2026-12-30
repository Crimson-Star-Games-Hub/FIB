extends RefCounted
## **Obra feta a casa** de Ciudad Caos 2.0: xapa ondulada, encavallades soldades,
## lones, cables amb bombetes i parades. Són funcions que afegeixen vèrtexs a una
## malla compartida (`caos_facade_mesh.gd`); les col·lisions les posa qui les crida.

const SHEETS: Array[Color] = [Color(0.46, 0.25, 0.14), Color(0.50, 0.49, 0.46), Color(0.36, 0.20, 0.12),
	Color(0.25, 0.38, 0.45), Color(0.42, 0.42, 0.40), Color(0.30, 0.40, 0.29), Color(0.58, 0.52, 0.40),
	Color(0.50, 0.21, 0.16)]
const CLOTHS: Array[Color] = [Color(0.74, 0.66, 0.50), Color(0.58, 0.20, 0.16), Color(0.24, 0.40, 0.50),
	Color(0.72, 0.50, 0.20), Color(0.28, 0.42, 0.30), Color(0.70, 0.68, 0.62)]
const FRUIT: Array[Color] = [Color(0.86, 0.42, 0.08), Color(0.85, 0.70, 0.16), Color(0.66, 0.13, 0.08),
	Color(0.38, 0.50, 0.16), Color(0.40, 0.16, 0.26)]
const STEEL := Color(0.24, 0.18, 0.14)
const WOOD := Color(0.36, 0.26, 0.17)
## La cara de sota només rep llum rebotada.
const UNDERSIDE := 0.30
const RIB := 0.15
const RIB_DEEP := 0.032
const SHEET_WIDTH := 0.95
const SHEET_LENGTH := 2.8
const OVERLAP := 0.14
const WHITE := Color.WHITE
const STALL := Vector3(2.3, 0.86, 1.05)


## Una planxa ondulada: `a`–`b` és la vora on corren les ones i `run`, la llargada.
static func sheet(mesh, a: Vector3, b: Vector3, run: Vector3, color: Color) -> void:
	var up := (b - a).cross(run).normalized()
	var width := a.distance_to(b)
	var ribs := maxi(2, roundi(width / RIB) * 2)
	var prev := a
	for i in range(1, ribs + 1):
		var p := a.lerp(b, float(i) / ribs) + up * (RIB_DEEP if i % 2 == 1 else 0.0)
		mesh.quad(&"xapa", prev, p, p + run, prev + run, color)
		mesh.quad(&"xapa", p, prev, prev + run, p + run, color.lightened(UNDERSIDE))
		prev = p


## Superfície de planxes desiguals sobre el parallelogram `origin`, `across`,
## `run`. `gaps` és la part de planxes que falten.
static func patchwork(mesh, origin: Vector3, across: Vector3, run: Vector3, rng: RandomNumberGenerator,
		gaps := 0.0) -> void:
	var up := across.cross(run).normalized()
	var cols := maxi(1, roundi(across.length() / SHEET_WIDTH))
	var rows := maxi(1, roundi(run.length() / SHEET_LENGTH))
	for r in rows:
		for c in cols:
			var missing := rng.randf() < gaps
			var color := SHEETS[rng.randi() % SHEETS.size()].darkened(rng.randf() * 0.18)
			var lift := up * (0.012 * ((c + r * 2) % 4) + rng.randf() * 0.006)
			if missing:
				continue
			var from := origin + across * (float(c) / cols) + run * (float(r) / rows) + lift
			sheet(mesh, from, from + across / cols * 1.03, run / rows + run.normalized() * OVERLAP * float(r < rows - 1), color)


## Encavallada plana entre dos punts, amb diagonals.
static func truss(mesh, a: Vector3, b: Vector3, height := 0.55, color := STEEL) -> void:
	var up := Vector3.UP * height
	mesh.rod(&"xapa", a, b, 0.035, color, 5)
	mesh.rod(&"xapa", a + up, b + up, 0.035, color, 5)
	var steps := maxi(2, roundi(a.distance_to(b) / 1.1))
	for i in steps:
		var p := a.lerp(b, float(i) / steps)
		var q := a.lerp(b, float(i + 1) / steps)
		mesh.rod(&"metall", p + (up if i % 2 == 0 else Vector3.ZERO), q + (Vector3.ZERO if i % 2 == 0 else up), 0.018, color, 4)


## Pilar de gelosia de quatre muntants.
static func lattice_post(mesh, foot: Vector3, height: float, width := 0.42) -> void:
	var h := width * 0.5
	mesh.box(&"formigo", foot + Vector3.UP * 0.16, Vector3(width + 0.3, 0.42, width + 0.3), Color(0.48, 0.46, 0.42))
	for k in 4:
		var turn := Basis(Vector3.UP, PI * 0.5 * k)
		var corner := foot + turn * Vector3(h, 0.0, h)
		var other := foot + turn * Vector3(h, 0.0, -h)
		mesh.rod(&"xapa", corner + Vector3.UP * 0.3, corner + Vector3.UP * height, 0.032, STEEL, 5)
		var steps := maxi(2, roundi(height / 0.7))
		for i in steps:
			var y0 := 0.36 + (height - 0.4) * i / steps
			var y1 := 0.36 + (height - 0.4) * (i + 1) / steps
			mesh.rod(&"metall", (corner if i % 2 == 0 else other) + Vector3.UP * y0, (other if i % 2 == 0 else corner) + Vector3.UP * y1, 0.012, STEEL, 4)


static func _hang(a: Vector3, b: Vector3, t: float, sag: float) -> Vector3:
	return a.lerp(b, t) + Vector3.DOWN * sag * 4.0 * t * (1.0 - t)


static func cable(mesh, a: Vector3, b: Vector3, sag: float, radius := 0.012) -> void:
	var steps := maxi(4, roundi(a.distance_to(b) / 1.6))
	for i in steps:
		mesh.rod(&"metall", _hang(a, b, float(i) / steps, sag), _hang(a, b, float(i + 1) / steps, sag), radius, Color(0.08, 0.08, 0.08), 3)


## Cable amb bombetes.
static func bulbs(mesh, a: Vector3, b: Vector3, sag: float, every := 1.5) -> void:
	cable(mesh, a, b, sag, 0.008)
	var count := maxi(2, roundi(a.distance_to(b) / every))
	for i in range(1, count):
		var p := _hang(a, b, float(i) / count, sag)
		mesh.cylinder(&"metall", p + Vector3.DOWN * 0.09, 0.022, 0.09, Color(0.10, 0.10, 0.10), 6)
		mesh.loft(&"llum", [mesh.ring(p + Vector3.DOWN * 0.19, 0.016, 6), mesh.ring(p + Vector3.DOWN * 0.14, 0.040, 6),
			mesh.ring(p + Vector3.DOWN * 0.085, 0.020, 6)], WHITE)


## Lona estesa entre dues vores (`a0`–`a1` i `b0`–`b1`), amb panxa.
static func sail(mesh, a0: Vector3, a1: Vector3, b0: Vector3, b1: Vector3, sag: float, color: Color, stripes := false) -> void:
	var steps := 7
	for i in steps:
		var t0 := float(i) / steps
		var t1 := float(i + 1) / steps
		var tone := color if not stripes or i % 2 == 0 else Color(0.76, 0.72, 0.62)
		mesh.quad(&"tela", _hang(a0, b0, t0, sag), _hang(a0, b0, t1, sag), _hang(a1, b1, t1, sag * 1.25), _hang(a1, b1, t0, sag * 1.25),
			tone.darkened(0.06 * (i % 2)))


## Parada de carrer: taulell amb faldó, quatre pals, tendal i caixes de fruita.
## Mira cap a `basis.z`. Retorna la mida que ocupa a terra.
static func stall(mesh, pos: Vector3, basis: Basis, color: Color, rng: RandomNumberGenerator) -> Vector3:
	var at := func(x: float, y: float, z: float) -> Vector3: return pos + basis * Vector3(x, y, z)
	mesh.box(&"obra", at.call(0.0, STALL.y - 0.03, 0.0), Vector3(STALL.x, 0.05, STALL.z), WOOD, basis)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var tall := 2.15 if sz > 0.0 else 2.55
			mesh.rod(&"xapa", at.call(sx * (STALL.x * 0.5 + 0.04), 0.0, sz * (STALL.z * 0.5 + 0.05)),
				at.call(sx * (STALL.x * 0.5 + 0.04), tall, sz * (STALL.z * 0.5 + 0.05)), 0.024, STEEL, 5)
	# Faldó de roba amb plecs.
	var folds := 9
	for i in folds:
		var x0 := -STALL.x * 0.5 + STALL.x * i / folds
		var x1 := x0 + STALL.x / folds
		var z0 := STALL.z * 0.5 + (0.015 if i % 2 == 0 else 0.05)
		var z1 := STALL.z * 0.5 + (0.05 if i % 2 == 0 else 0.015)
		mesh.quad(&"tela", at.call(x0, 0.10, z0), at.call(x1, 0.10, z1), at.call(x1, STALL.y, z1), at.call(x0, STALL.y, z0), color.darkened(0.18))
	# Tendal de ratlles.
	var bands := 8
	for i in bands:
		var x0 := -STALL.x * 0.5 - 0.15 + (STALL.x + 0.3) * i / bands
		var x1 := x0 + (STALL.x + 0.3) / bands
		var tone := color if i % 2 == 0 else Color(0.78, 0.74, 0.64)
		mesh.quad(&"tela", at.call(x0, 2.05, 1.05), at.call(x1, 2.05, 1.05), at.call(x1, 2.58, -0.75), at.call(x0, 2.58, -0.75), tone)
		mesh.quad(&"tela", at.call(x0, 1.86, 1.06), at.call(x1, 1.86, 1.06), at.call(x1, 2.05, 1.05), at.call(x0, 2.05, 1.05), tone.darkened(0.08))
	for k in 3:
		crate_of_fruit(mesh, at.call(-0.74 + 0.74 * k, STALL.y, 0.12), basis, FRUIT[rng.randi() % FRUIT.size()], rng)
	return Vector3(STALL.x + 0.2, 1.0, STALL.z + 0.2)


## Caixa de fusta plena, una mica inclinada cap al client.
static func crate_of_fruit(mesh, pos: Vector3, basis: Basis, color: Color, rng: RandomNumberGenerator) -> void:
	var tilt := basis * Basis(Vector3.RIGHT, 0.22)
	var c := pos + Vector3.UP * 0.14
	mesh.box(&"obra", c - tilt.y * 0.05, Vector3(0.62, 0.03, 0.44), WOOD.lightened(0.15), tilt)
	for s: float in [-1.0, 1.0]:
		mesh.box(&"obra", c + tilt.z * 0.215 * s + tilt.y * 0.03, Vector3(0.62, 0.13, 0.018), WOOD.lightened(0.22), tilt)
		mesh.box(&"obra", c + tilt.x * 0.305 * s + tilt.y * 0.032, Vector3(0.018, 0.13, 0.41), WOOD.lightened(0.18), tilt)
	for i in 6:
		for j in 4:
			var r := rng.randf_range(0.044, 0.054)
			var p := c + tilt * Vector3(-0.25 + 0.10 * i, 0.065 + rng.randf() * 0.022, -0.15 + 0.10 * j)
			mesh.loft(&"menut", [mesh.ring(p, r, 5), mesh.ring(p + Vector3.UP * r * 0.75, r * 0.62, 5),
				mesh.ring(p + Vector3.UP * r, 0.008, 5)], color.darkened(rng.randf() * 0.22))
