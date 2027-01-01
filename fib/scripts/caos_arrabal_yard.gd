extends RefCounted
## **Pati de les Barracas del Barranco 2.0**: horts regats a galleda entre els
## blocs, roba estesa d'un pal a l'altre, figueres de pala, dipòsits d'aigua i
## barraques de xapa. Les tendes i la ferralla són a `caos_arrabal_buildings.gd`.

const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const FACE := preload("res://scripts/caos_facade_face.gd")
const LIFE := preload("res://scripts/caos_facade_life.gd")
const PLANTS := preload("res://scripts/caos_plants.gd")
const SCRAP := preload("res://scripts/caos_scrap.gd")

## Fileres d'hort: [x0, x1, z, amb canyes].
const ROWS := [
	[36.9, 41.6, -10.2, false], [36.9, 41.6, -8.8, true], [36.9, 41.6, -7.4, false], [36.9, 41.6, -6.0, true],
	[36.9, 41.6, -4.6, false], [36.9, 41.6, -3.2, false],
	[30.4, 34.0, 11.8, true], [30.4, 34.0, 13.2, false], [30.4, 34.0, 14.6, true],
]
## Estenedors: [x0, x1, z].
const LINES := [[24.4, 28.8, 14.6], [24.4, 28.8, 15.9], [26.8, 31.4, -1.4], [19.4, 24.0, -3.4]]
const LINE_Y := 2.05
## Figueres de pala: [x, z, mida].
const PEARS := [[41.4, 22.0, 1.5], [40.2, 23.6, 1.1], [35.6, -11.6, 1.3], [18.9, -4.9, 1.0], [27.2, 23.4, 1.2], [42.0, 0.2, 1.1]]
## Dipòsits d'aigua: [x, z].
const TANKS := [[35.2, -1.4], [28.6, 9.9]]
const TANK := Vector3(1.0, 1.0, 1.2)
const SHEET_BLUE := Color(0.26, 0.42, 0.55)
const TANK_WHITE := Color(0.66, 0.66, 0.60)

var _b
var _rng := RandomNumberGenerator.new()


func _init(builder) -> void:
	_b = builder
	_rng.seed = 30003


func build(root: Node3D) -> Node3D:
	var node := Node3D.new()
	node.name = "HuertosDelBarranco"
	root.add_child(node)
	var mesh = MESH.new(node, "Horts", MATERIALS.pieces())
	for r: Array in ROWS:
		await _b.respira()
		PLANTS.crop_row(mesh, Vector3(r[0], 0.0, r[2]), Vector3(r[1], 0.0, r[2]), r[3], _rng)
		if r[3]:
			_b.add_collision_box(node, Vector3(float(r[1]) - float(r[0]), 1.4, 0.5), Vector3((r[0] + r[1]) * 0.5, 0.7, r[2]), 0.0, "ColisioCanyes")
	for l: Array in LINES:
		await _b.respira()
		_washing(node, mesh, l[0], l[1], l[2])
	for p: Array in PEARS:
		await _b.respira()
		PLANTS.prickly_pear(mesh, Vector3(p[0], 0.0, p[1]), p[2], _rng)
		_b.add_collision_box(node, Vector3(1.0, 1.4, 1.0) * float(p[2]), Vector3(p[0], 0.7 * float(p[2]), p[1]), 0.0, "ColisioFigueraDePala")
	for t: Array in TANKS:
		await _b.respira()
		_tank(node, mesh, Vector3(t[0], 0.0, t[1]))
	await _b.respira()
	mesh.commit()
	return node


func _washing(node: Node3D, mesh, x0: float, x1: float, z: float) -> void:
	for x: float in [x0, x1]:
		mesh.rod(&"xapa", Vector3(x, 0.0, z), Vector3(x, LINE_Y + 0.15, z), 0.035, SCRAP.STEEL, 6)
		_b.add_collision_box(node, Vector3(0.14, 2.1, 0.14), Vector3(x, 1.05, z), 0.0, "ColisioEstenedor")
	var face = FACE.new(AABB(Vector3(x0, 0.0, z), Vector3(x1 - x0, LINE_Y, 0.0)), "s")
	LIFE.laundry(mesh, face, face.length * 0.5, LINE_Y, 0.0, face.length - 0.1, _rng)


## Dipòsit de plàstic en gàbia, sobre un palet, amb aixeta i garrafes.
func _tank(node: Node3D, mesh, pos: Vector3) -> void:
	for i in 3:
		mesh.box(&"obra", pos + Vector3(-0.42 + 0.42 * i, 0.07, 0.0), Vector3(0.12, 0.14, TANK.z), SCRAP.WOOD)
	mesh.box(&"obra", pos + Vector3(0.0, 0.16, 0.0), Vector3(TANK.x + 0.06, 0.04, TANK.z + 0.06), SCRAP.WOOD.lightened(0.1))
	mesh.box(&"xapa", pos + Vector3(0.0, 0.69, 0.0), TANK - Vector3(0.06, 0.0, 0.06), TANK_WHITE)
	mesh.cylinder(&"xapa", pos + Vector3(0.0, 1.18, 0.0), 0.12, 0.06, Color(0.14, 0.14, 0.14), 10)
	for k in 6:
		var y := 0.22 + 0.19 * k
		for s: float in [-1.0, 1.0]:
			mesh.rod(&"metall", pos + Vector3(-TANK.x * 0.5, y, s * TANK.z * 0.5), pos + Vector3(TANK.x * 0.5, y, s * TANK.z * 0.5), 0.012, LIFE.ALUMINIUM, 4)
			mesh.rod(&"metall", pos + Vector3(s * TANK.x * 0.5, y, -TANK.z * 0.5), pos + Vector3(s * TANK.x * 0.5, y, TANK.z * 0.5), 0.012, LIFE.ALUMINIUM, 4)
	mesh.rod(&"metall", pos + Vector3(0.0, 0.32, TANK.z * 0.5 - 0.04), pos + Vector3(0.0, 0.30, TANK.z * 0.5 + 0.16), 0.03, SHEET_BLUE, 6)
	for i in 3:
		var c := pos + Vector3(-0.42 + 0.36 * i, 0.0, TANK.z * 0.5 + 0.42 + 0.06 * (i % 2))
		mesh.cylinder(&"xapa", c, 0.125, 0.30, SHEET_BLUE if i != 1 else TANK_WHITE, 9)
		mesh.loft(&"xapa", [mesh.ring(c + Vector3.UP * 0.30, 0.125, 9), mesh.ring(c + Vector3.UP * 0.39, 0.035, 9), mesh.ring(c + Vector3.UP * 0.43, 0.035, 9)], SHEET_BLUE if i != 1 else TANK_WHITE)
	_b.add_collision_box(node, TANK + Vector3(0.1, 0.2, 0.1), pos + Vector3.UP * 0.6, 0.0, "ColisioDiposit")


## Pell de planxes desiguals per a una barraca: quatre parets i coberta.
static func clad_shack(parent: Node3D, size: Vector3, rng: RandomNumberGenerator) -> void:
	var mesh = MESH.new(parent, "Planxes", MATERIALS.pieces())
	var box := AABB(Vector3(-size.x * 0.5, 0.0, -size.z * 0.5), size)
	for side: String in ["n", "s", "e", "w"]:
		var face = FACE.new(box, side)
		SCRAP.patchwork(mesh, face.at(0.0, 0.02, 0.012), face.along * face.length, Vector3.UP * (size.y - 0.04), rng)
	SCRAP.patchwork(mesh, Vector3(-size.x * 0.5 - 0.25, size.y + 0.08, size.z * 0.5 + 0.3), Vector3.RIGHT * (size.x + 0.5),
		Vector3(0.0, 0.28, -size.z - 0.6), rng)
	# Pneumàtics i pedres perquè el vent no s'emporti la coberta.
	for i in 4:
		var c := Vector3(rng.randf_range(-0.4, 0.4) * size.x, size.y + 0.32, rng.randf_range(-0.3, 0.3) * size.z)
		mesh.loft(&"obra", [mesh.ring(c - Vector3.UP * 0.14, 0.10, 7), mesh.ring(c, 0.17, 7), mesh.ring(c + Vector3.UP * 0.10, 0.10, 7)], Color(0.46, 0.43, 0.38))
	mesh.commit()
