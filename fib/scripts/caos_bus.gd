extends RefCounted
## Autobús urbà abandonat a l'Avenida de la Fama: buc de xapa rovellada, vidres
## que falten, portes obertes i rodes desinflades. Es dibuixa al llarg de l'eix Z,
## amb el morro cap al nord (−Z).

const SIGNS := preload("res://scripts/caos_signs.gd")

const LENGTH := 10.6
const WIDTH := 2.45
const HEIGHT := 2.95
const FLOOR_Y := 0.30
const RED := Color(0.48, 0.15, 0.11)
const CREAM := Color(0.68, 0.62, 0.50)
const RUST := Color(0.34, 0.19, 0.11)
const DARK := Color(0.09, 0.09, 0.09)
const STEEL := Color(0.42, 0.41, 0.38)
const RUST_PATCHES := 26
const WINDOWS := 7
const WINDOW_Y := 1.32
const WINDOW_H := 0.88
const WHEELS := [-2.72, 2.75]
## Mitja secció: [mitja amplada, alçada sobre el pis].
const PROFILE := [[1.16, 0.0], [1.215, 0.10], [1.225, 0.92], [1.19, 2.22], [1.08, 2.50], [0.86, 2.62], [0.0, 2.66]]
const NOSE := [[0.0, 0.90, 0.955], [0.09, 0.955, 0.98], [0.28, 0.99, 0.995], [0.60, 1.0, 1.0]]


static func build(node: Node3D, mesh, pos: Vector3, rng: RandomNumberGenerator) -> void:
	var half := LENGTH * 0.5
	for part: Array in [[0, 2, RED], [2, 6, CREAM]]:
		var rings: Array = []
		for s: Array in NOSE:
			rings.append(_ring(pos, -half + float(s[0]), s[1], s[2], part[0], part[1]))
		for i in range(NOSE.size() - 1, -1, -1):
			rings.append(_ring(pos, half - float(NOSE[i][0]), NOSE[i][1], NOSE[i][2], part[0], part[1]))
		mesh.loft(&"xapa", rings, part[2], false)
	for dir: float in [-1.0, 1.0]:
		_end(node, mesh, pos + Vector3(0.0, FLOOR_Y, dir * (half - 0.02)), dir)
	for side: float in [-1.0, 1.0]:
		_side(node, mesh, pos, side, rng)
	mesh.box(&"xapa", pos + Vector3(0.0, 0.34, 0.0), Vector3(1.9, 0.22, LENGTH - 0.8), DARK)
	# Rovell que puja des dels baixos i alguna rascada.
	for i in RUST_PATCHES:
		var side := -1.0 if i % 2 == 0 else 1.0
		var low := i < RUST_PATCHES - 6
		var size := Vector3(0.012, rng.randf_range(0.10, 0.30) if low else 0.035, rng.randf_range(0.25, 0.9))
		mesh.box(&"xapa", pos + Vector3(side * (1.224 + 0.0014 * i), FLOOR_Y + (0.092 + 0.0013 * i + size.y * 0.5 if low else rng.randf_range(0.32, 0.48)), rng.randf_range(-half + 0.9, half - 0.9)), size, RUST.darkened(rng.randf() * 0.2))
	mesh.box(&"xapa", pos + Vector3(0.1, FLOOR_Y + 2.73, 1.6), Vector3(1.3, 0.20, 1.9), CREAM.darkened(0.3))


static func _ring(pos: Vector3, z: float, sw: float, sh: float, from: int, to: int) -> Array:
	var out: Array = []
	for i in range(to, from - 1, -1):
		out.append(pos + Vector3(-float(PROFILE[i][0]) * sw, FLOOR_Y + float(PROFILE[i][1]) * sh, z))
	for i in range(from, to + 1):
		out.append(pos + Vector3(float(PROFILE[i][0]) * sw, FLOOR_Y + float(PROFILE[i][1]) * sh, z))
	if from == 0:
		# La meitat de baix va d'un costat a l'altre per sota; la de dalt, per sobre.
		return out
	var over: Array = []
	for i in range(from, to + 1):
		over.append(pos + Vector3(float(PROFILE[i][0]) * sw, FLOOR_Y + float(PROFILE[i][1]) * sh, z))
	for i in range(to - 1, from - 1, -1):
		over.append(pos + Vector3(-float(PROFILE[i][0]) * sw, FLOOR_Y + float(PROFILE[i][1]) * sh, z))
	return over


static func _end(node: Node3D, mesh, c: Vector3, dir: float) -> void:
	mesh.box(&"xapa", c + Vector3(0.0, 0.52, -dir * 0.05), Vector3(2.10, 0.98, 0.10), RED)
	mesh.box(&"xapa", c + Vector3(0.0, 1.70, -dir * 0.06), Vector3(2.06, 1.42, 0.10), CREAM.darkened(0.1))
	mesh.box(&"metall", c + Vector3(0.0, 1.50, -dir * 0.045), Vector3(1.94, 0.98, 0.10), DARK)
	mesh.box(&"vidre", c + Vector3(-0.48, 1.50, -dir * 0.02), Vector3(0.92, 0.90, 0.08), Color.WHITE)
	if dir > 0.0:
		mesh.box(&"vidre", c + Vector3(0.48, 1.50, -dir * 0.02), Vector3(0.92, 0.90, 0.08), Color.WHITE)
	mesh.box(&"metall", c + Vector3(0.0, 1.50, -dir * 0.01), Vector3(0.05, 0.98, 0.09), DARK)
	mesh.box(&"xapa", c + Vector3(0.0, 0.08, dir * 0.03), Vector3(2.22, 0.24, 0.16), STEEL.darkened(0.3))
	for s: float in [-1.0, 1.0]:
		mesh.box(&"metall", c + Vector3(s * 0.80, 0.48, dir * 0.01), Vector3(0.34, 0.22, 0.05), STEEL)
		mesh.box(&"vidre", c + Vector3(s * 0.80, 0.48, dir * 0.03), Vector3(0.28, 0.16, 0.05), Color.WHITE)
	var basis := Basis(Vector3(dir, 0, 0), Vector3.UP, Vector3(0, 0, dir))
	SIGNS.place(node, mesh, "26 LA FAMA", c + Vector3(0.0, 2.21, dir * 0.0), basis, 1.55, 0.05)


static func _side(node: Node3D, mesh, pos: Vector3, side: float, rng: RandomNumberGenerator) -> void:
	var x := pos.x + side * 1.195
	var span := LENGTH - 1.5
	for i in WINDOWS:
		var z := pos.z - span * 0.5 + span * (i + 0.5) / WINDOWS
		var w := span / WINDOWS - 0.12
		# Les dues portes són al costat de la vorera (llevant).
		if side > 0.0 and i in [0, 4]:
			mesh.box(&"metall", Vector3(x, pos.y + FLOOR_Y + 1.10, z), Vector3(0.07, 2.06, w), DARK)
			for e: float in [-1.0, 1.0]:
				# Fulles plegades cap enfora.
				var leaf := Basis(Vector3.UP, e * 0.9)
				mesh.box(&"xapa", Vector3(x + 0.16, pos.y + FLOOR_Y + 1.08, z + e * (w * 0.5 - 0.10)), Vector3(0.04, 1.98, 0.40), CREAM.darkened(0.35), leaf)
			continue
		mesh.box(&"metall", Vector3(x, pos.y + FLOOR_Y + WINDOW_Y + 0.12, z), Vector3(0.05, WINDOW_H + 0.06, w + 0.05), DARK)
		if rng.randf() > 0.38:
			mesh.box(&"vidre", Vector3(x + side * 0.012, pos.y + FLOOR_Y + WINDOW_Y + 0.12, z), Vector3(0.05, WINDOW_H, w), Color.WHITE)
	SIGNS.place(node, null, "AUTOBUSES DE LA HUERTA", Vector3(pos.x + side * 1.182, pos.y + FLOOR_Y + 0.66, pos.z + 0.35),
		Basis(Vector3(0, 0, -side), Vector3.UP, Vector3(side, 0, 0)), 2.6, 0.10)
	for wz: float in WHEELS:
		var hub := pos + Vector3(side * 1.02, 0.40, wz)
		_disc(mesh, hub + Vector3(side * 0.238, 0.06, 0.0), side, 0.56, 0.54, DARK)
		_disc(mesh, hub + Vector3(side * 0.262, 0.0, 0.0), side, 0.41, 0.30, Color(0.14, 0.13, 0.12))
		_disc(mesh, hub + Vector3(side * 0.276, 0.0, 0.0), side, 0.25, 0.10, RUST)


## Disc bisellat que mira cap a `side` (±X): vora, bisell i tapa.
static func _disc(mesh, center: Vector3, side: float, radius: float, inner: float, color: Color) -> void:
	var turn := Basis(Vector3.BACK, -PI * 0.5 * side)
	mesh.loft(&"xapa", [mesh.ring(center - Vector3(side * 0.20, 0, 0), radius, 18, turn), mesh.ring(center, radius, 18, turn),
		mesh.ring(center + Vector3(side * 0.012, 0, 0), inner, 18, turn), mesh.ring(center + Vector3(side * 0.013, 0, 0), 0.01, 18, turn)], color, true, false)
