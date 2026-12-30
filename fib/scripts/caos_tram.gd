extends RefCounted
## Tramvia de dos cossos encallat a l'avinguda. Buc corbat fet amb seccions,
## finestres, portes, morros amb far, canelleta, manxa i pantògraf.

const SIGNS := preload("res://scripts/caos_signs.gd")

const LENGTH := 13.0
const WIDTH := 2.3
const FLOOR_Y := 0.34
const HEIGHT := 3.0
const CREAM := Color(0.72, 0.67, 0.55)
const GREEN := Color(0.16, 0.30, 0.22)
const DARK := Color(0.11, 0.11, 0.11)
const STEEL := Color(0.40, 0.39, 0.36)
const RUST := Color(0.33, 0.17, 0.09)
## Mitja secció: [mitja amplada, alçada], de baix a dalt.
const PROFILE := [[0.98, 0.0], [1.10, 0.12], [1.15, 0.45], [1.15, 1.02], [1.12, 1.10], [1.10, 2.20],
	[1.06, 2.42], [0.92, 2.62], [0.62, 2.72], [0.0, 2.75]]
## Morro: [distància a la punta, escala d'amplada, escala d'alçada].
const NOSE := [[0.0, 0.62, 0.72], [0.10, 0.76, 0.84], [0.32, 0.88, 0.93], [0.75, 0.97, 0.985], [1.30, 1.0, 1.0]]
const WINDOW_Y := 1.16
const WINDOW_H := 0.98
const BELLOWS := 0.45


static func build(node: Node3D, mesh, pos: Vector3) -> void:
	for dir: float in [-1.0, 1.0]:
		_car(node, mesh, pos, dir)
	# Manxa entre els dos cossos.
	for i in 6:
		var x := pos.x - BELLOWS + BELLOWS * 2.0 * (i + 0.5) / 6.0
		mesh.box(&"xapa", Vector3(x, pos.y + FLOOR_Y + 1.32, pos.z), Vector3(0.09, 2.46 - 0.10 * (i % 2), 2.12 - 0.10 * (i % 2)), DARK)
	_pantograph(mesh, pos + Vector3(-2.6, FLOOR_Y + 2.72, 0.0))
	for x: float in [2.2, 4.0]:
		mesh.box(&"xapa", pos + Vector3(x, FLOOR_Y + 2.84, 0.0), Vector3(1.4, 0.30, 1.2), CREAM.darkened(0.15))


static func _ring(x: float, pos: Vector3, sw: float, sh: float, from: int, to: int) -> Array:
	var out: Array = []
	for i in range(from, to + 1):
		out.append(pos + Vector3(x, FLOOR_Y + float(PROFILE[i][1]) * sh, -float(PROFILE[i][0]) * sw))
	for i in range(to, from - 1, -1):
		out.append(pos + Vector3(x, FLOOR_Y + float(PROFILE[i][1]) * sh, float(PROFILE[i][0]) * sw))
	return out


static func _car(node: Node3D, mesh, pos: Vector3, dir: float) -> void:
	var half := LENGTH * 0.5
	# Franja verda a baix i crema a dalt: dues pells que comparteixen l'aresta.
	for part: Array in [[0, 3, GREEN], [3, 9, CREAM]]:
		var rings: Array = []
		for station: Array in NOSE:
			rings.append(_ring(dir * (half - float(station[0])), pos, float(station[1]), float(station[2]), part[0], part[1]))
		rings.append(_ring(dir * BELLOWS, pos, 1.0, 1.0, part[0], part[1]))
		if dir > 0.0:
			rings.reverse()
		mesh.loft(&"xapa", rings, part[2], false)
	# Tapa del davant i parabrisa.
	var tip := pos + Vector3(dir * (half - 0.03), 0.0, 0.0)
	mesh.box(&"xapa", tip + Vector3(0.0, FLOOR_Y + 0.42, 0.0), Vector3(0.10, 0.72, 1.42), GREEN)
	mesh.box(&"xapa", tip + Vector3(-dir * 0.01, FLOOR_Y + 1.40, 0.0), Vector3(0.10, 1.30, 1.38), DARK)
	mesh.box(&"vidre", tip + Vector3(dir * 0.045, FLOOR_Y + 1.28, 0.0), Vector3(0.03, 0.86, 1.30), Color.WHITE)
	mesh.box(&"xapa", tip + Vector3(dir * 0.05, FLOOR_Y + 0.06, 0.0), Vector3(0.16, 0.22, 1.70), DARK)
	for s: float in [-1.0, 1.0]:
		var lamp := tip + Vector3(dir * 0.05, FLOOR_Y + 0.55, s * 0.50)
		mesh.box(&"metall", lamp, Vector3(0.05, 0.20, 0.30), STEEL)
		mesh.box(&"vidre", lamp + Vector3(dir * 0.02, 0.0, 0.0), Vector3(0.04, 0.14, 0.24), Color.WHITE)
	SIGNS.place(node, mesh, "1 PLAZA CIRCULAR", tip + Vector3(dir * 0.05, FLOOR_Y + 1.86, 0.0),
		Basis(Vector3(0, 0, -dir), Vector3.UP, Vector3(dir, 0, 0)), 1.28, 0.04)
	for s: float in [-1.0, 1.0]:
		var basis := Basis(Vector3(s, 0, 0), Vector3.UP, Vector3(0, 0, s))
		var z := pos.z + s * (WIDTH * 0.5 - 0.025)
		var x := 0.62
		for k in 4:
			var door := k == 1
			var w := 1.18 if door else 1.22
			var c := Vector3(pos.x + dir * (x + w * 0.5), pos.y + FLOOR_Y, z)
			if door:
				mesh.box(&"xapa", c + Vector3(0.0, 1.12, s * 0.008), Vector3(w, 2.10, 0.06), CREAM.darkened(0.45), basis)
				for e: float in [-1.0, 1.0]:
					mesh.box(&"vidre", c + Vector3(e * w * 0.24, 1.22, s * 0.024), Vector3(w * 0.38, 1.62, 0.04), Color.WHITE, basis)
			else:
				mesh.box(&"metall", c + Vector3(0.0, WINDOW_Y + WINDOW_H * 0.5, -s * 0.01), Vector3(w + 0.06, WINDOW_H + 0.08, 0.05), DARK, basis)
				mesh.box(&"vidre", c + Vector3(0.0, WINDOW_Y + WINDOW_H * 0.5, 0.0), Vector3(w, WINDOW_H, 0.05), Color.WHITE, basis)
				mesh.box(&"metall", c + Vector3(0.0, WINDOW_Y + WINDOW_H * 0.72, s * 0.02), Vector3(w - 0.02, 0.035, 0.03), STEEL, basis)
			x += w + 0.14
		SIGNS.place(node, null, "TRANVÍA DE LEVANTE", Vector3(pos.x + dir * 4.35, pos.y + FLOOR_Y + 0.72, pos.z + s * (WIDTH * 0.5 - 0.035)), basis, 2.3, 0.10)
	# Bogi amb rodes rovellades.
	for bx: float in [2.0, 4.6]:
		mesh.box(&"xapa", pos + Vector3(dir * bx, 0.27, 0.0), Vector3(1.9, 0.28, 1.5), DARK)
		for wx: float in [-0.6, 0.6]:
			for s: float in [-1.0, 1.0]:
				var hub := pos + Vector3(dir * bx + wx, 0.31, s * 0.70)
				mesh.rod(&"xapa", hub - Vector3(0, 0, 0.06), hub + Vector3(0, 0, 0.06), 0.29, RUST, 14)


static func _pantograph(mesh, base: Vector3) -> void:
	for s: float in [-0.5, 0.5]:
		mesh.rod(&"metall", base + Vector3(-0.5, 0.0, s), base + Vector3(0.55, 0.62, s * 0.8), 0.022, RUST, 5)
		mesh.rod(&"metall", base + Vector3(0.55, 0.62, s * 0.8), base + Vector3(-0.35, 1.18, s * 0.6), 0.018, RUST, 5)
	mesh.box(&"metall", base + Vector3(-0.35, 1.22, 0.0), Vector3(0.22, 0.05, 1.5), DARK)
	mesh.box(&"metall", base + Vector3(-0.2, 0.05, 0.0), Vector3(1.4, 0.08, 1.2), STEEL)
