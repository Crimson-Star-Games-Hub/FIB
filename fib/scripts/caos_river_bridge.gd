extends RefCounted
## **Puente de los Peligros**: pont de pedra de dos arcs amb tallamars, barana de
## ferro i la capelleta de la Verge a l'entrada sud, amb el llum encara encès.

const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const STONE := preload("res://scripts/caos_stonework.gd")
const PILOT := preload("res://scripts/raso_pilot_zone.gd")

const Z0 := 50.0
const Z1 := 78.0
const BED_Y := -4.4
const HALF_WIDTH := 4.6
const TOP := 0.03
const PIER := 2.6
const RISE := 3.4
const THICK := 0.45
const BARRIER_HEIGHT := 3.4
const CHAPEL := Vector3(6.8, 0.0, Z1 + 1.9)
const CHAPEL_SIZE := Vector3(3.2, 5.2, 2.6)

const GOLD := Color(0.70, 0.62, 0.47)
const PALE := Color(0.78, 0.72, 0.59)
const ROSE := Color(0.72, 0.50, 0.42)
const WARM := Color(1.0, 0.70, 0.38)

var _b


func _init(builder) -> void:
	_b = builder


func build(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "PuenteDeLosPeligros"
	root.add_child(node)
	var mats := MATERIALS.pieces().duplicate()
	mats[&"llambordins"] = PILOT.paving(&"setts")
	mats[&"vorera"] = PILOT.paving(&"panot")
	var mesh = MESH.new(node, "Pont", mats)
	_arches(mesh)
	await _b.respira()
	_deck(node, mesh)
	await _b.respira()
	_chapel(node, mesh)
	await _b.respira()
	mesh.commit()
	await _b.respira()


func _arches(mesh) -> void:
	var span := (Z1 - Z0 - PIER) * 0.5
	var mid := (Z0 + Z1) * 0.5
	for side: float in [-1.0, 1.0]:
		var f := STONE.frame(Vector3(side * (HALF_WIDTH - 0.05), 0.0, mid), Vector3(side, 0.0, 0.0))
		for s: float in [-1.0, 1.0]:
			var cx := s * (PIER + span) * 0.5
			var hole := STONE.opening(cx, span - 0.26, BED_Y - 0.1, RISE + 0.4, RISE, 18)
			# Només una de les dues cares fa l'intradós sencer.
			STONE.pierced_wall(mesh, f, minf(0.0, s * (PIER * 0.5 + span)), maxf(0.0, s * (PIER * 0.5 + span)), BED_Y - 0.1, 0.0, hole,
				&"carreu", GOLD, HALF_WIDTH - 0.05, GOLD.darkened(0.25), 0.45)
			STONE.trail(mesh, &"obra", f, hole, 0.46, -0.2, 0.12, PALE)
			for k in 13:
				var a := PI * (k + 0.5) / 13.0
				STONE.box(mesh, &"obra", f, Vector3(cx - cos(a) * (span * 0.5 + 0.23), BED_Y + 0.3 + sin(a) * (RISE + 0.23), 0.05), Vector3(0.10, 0.10, 0.20), GOLD.darkened(0.45))
		STONE.box(mesh, &"obra", f, Vector3(0.0, -0.15, 0.10), Vector3(Z1 - Z0, 0.30, 0.34), PALE)
		# Tallamar ogival amb caputxó de pedra.
		var x := side * (HALF_WIDTH - 0.11)
		var rings: Array = []
		for level: Array in [[BED_Y - 0.1, 1.0], [-1.9, 1.0], [-1.75, 1.12], [-1.6, 1.12], [-0.7, 0.05]]:
			var g: float = level[1]
			var ring: Array = []
			for p: Vector2 in [Vector2(0.0, -1.2), Vector2(0.9, -0.85), Vector2(1.7, 0.0), Vector2(0.9, 0.85), Vector2(0.0, 1.2)]:
				ring.append(Vector3(x + side * p.x * g, level[0], mid - side * p.y * g))
			rings.append(ring)
		mesh.loft(&"obra", rings, GOLD.darkened(0.06), true, false)


func _deck(node: Node3D, mesh) -> void:
	var z0 := Z0 - 0.6
	var z1 := Z1 + 0.6
	var length := z1 - z0
	var cz := (z0 + z1) * 0.5
	var width := HALF_WIDTH * 2.0
	mesh.quad(&"llambordins", Vector3(-3.0, TOP, z1), Vector3(3.0, TOP, z1), Vector3(3.0, TOP, z0), Vector3(-3.0, TOP, z0), Color.WHITE)
	_b.add_collision_box(node, Vector3(width, 0.5, length), Vector3(0.0, -0.25, cz), 0.0, "ColisioPont")
	for side: float in [-1.0, 1.0]:
		var x := side * (HALF_WIDTH - THICK * 0.5)
		var inner := side * 3.0
		var outer := side * (HALF_WIDTH - THICK + 0.05)
		var y := TOP + 0.05
		mesh.quad(&"vorera", Vector3(minf(inner, outer), y, z1), Vector3(maxf(inner, outer), y, z1), Vector3(maxf(inner, outer), y, z0), Vector3(minf(inner, outer), y, z0), Color.WHITE)
		mesh.box(&"formigo", Vector3(inner, 0.02, cz), Vector3(0.16, 0.14, length - 0.02), Color(0.56, 0.53, 0.47))
		var f := STONE.frame(Vector3(x, 0.0, cz), Vector3(side, 0.0, 0.0))
		STONE.box(mesh, &"obra", f, Vector3(0.0, 0.17, 0.0), Vector3(length - 0.1, 0.50, THICK), GOLD)
		STONE.box(mesh, &"obra", f, Vector3(0.0, 0.47, 0.0), Vector3(length - 0.06, 0.12, THICK + 0.12), PALE)
		(load("res://scripts/caos_river.gd") as GDScript).rail(mesh, f, -length * 0.5 + 0.35, length * 0.5 - 0.35, 0.51)
		_b.add_collision_box(node, Vector3(THICK, BARRIER_HEIGHT, length),
			Vector3(x, BARRIER_HEIGHT * 0.5, cz), 0.0, "ColisioBaranaPont")


## Capelleta neoclàssica: el nínxol mira cap al pas, amb vidre i un llum.
func _chapel(node: Node3D, mesh) -> void:
	var c := CHAPEL
	var s := CHAPEL_SIZE
	var top := s.y
	for side: Array in [[Vector3.LEFT, s.x, s.z], [Vector3.RIGHT, s.x, s.z], [Vector3.FORWARD, s.z, s.x], [Vector3.BACK, s.z, s.x]]:
		var n: Vector3 = side[0]
		var f := STONE.frame(c + n * float(side[1]) * 0.5, n)
		var half := float(side[2]) * 0.5
		var front := n.x < -0.5
		if front:
			var niche := STONE.opening(0.0, 1.25, 1.35, 2.5, 0.62, 12)
			STONE.pierced_wall(mesh, f, -half, half, -0.05, top, niche, &"mitgera", ROSE, 0.75, PALE, 0.2)
			STONE.fill(mesh, &"obra", f, niche, -0.74, Color(0.16, 0.24, 0.36))
			STONE.trail(mesh, &"obra", f, niche, 0.20, -0.05, 0.14, PALE)
			STONE.box(mesh, &"obra", f, Vector3(0.0, 1.27, 0.08), Vector3(1.85, 0.18, 0.36), PALE)
			STONE.statue(mesh, f * Vector3(0.0, 1.38, -0.40), 1.75, f.basis, Color(0.80, 0.77, 0.70))
			for k in 5:
				STONE.lathe(mesh, &"obra", f * Vector3((k - 2) * 0.24, 1.36, -0.08), [[0.035, 0.0], [0.035, 0.10 + 0.05 * (k % 3)], [0.002, 0.11 + 0.05 * (k % 3)]], PALE.lightened(0.1), 6)
				mesh.box(&"llum", f * Vector3((k - 2) * 0.24, 1.49 + 0.05 * (k % 3), -0.08), Vector3(0.018, 0.045, 0.018), Color.WHITE)
			for x: float in [-1.0, 1.0]:
				STONE.column(mesh, f * Vector3(x * 0.98, 0.72, 0.18), 3.5, 0.15, PALE, f.basis)
				STONE.box(mesh, &"obra", f, Vector3(x * 0.98, 0.35, 0.18), Vector3(0.44, 0.80, 0.42), PALE.darkened(0.1))
		else:
			STONE.wall(mesh, f, -half, half, -0.05, top, &"mitgera", ROSE, 0.2)
			STONE.trail(mesh, &"obra", f, [Vector3(-half + 0.4, 1.0, 0), Vector3(-half + 0.4, 3.9, 0), Vector3(half - 0.4, 3.9, 0), Vector3(half - 0.4, 1.0, 0)], 0.12, -0.05, 0.06, PALE)
		STONE.sweep(mesh, &"obra", f, STONE.straight(-half - 0.02, half + 0.02), -0.05, STONE.band(0.75, 0.12), GOLD.darkened(0.1))
		STONE.sweep(mesh, &"obra", f, STONE.straight(-half - 0.2, half + 0.2), 4.3, STONE.cornice(0.55, 0.42), PALE)
		# Frontó baix a cada cara.
		STONE.fill(mesh, &"obra", f, [Vector3(-half, top - 0.35, 0), Vector3(0.0, top + 0.55, 0), Vector3(half, top - 0.35, 0)], 0.10, ROSE)
		STONE.trail(mesh, &"obra", f, [Vector3(-half - 0.15, top - 0.35, 0), Vector3(0.0, top + 0.6, 0), Vector3(half + 0.15, top - 0.35, 0)], 0.16, -0.4, 0.34, PALE)
	STONE.lathe(mesh, &"obra", c + Vector3.UP * (top - 0.05), [[1.15, 0.0], [1.15, 0.55], [1.25, 0.62], [1.22, 0.75]], PALE, 8)
	STONE.lathe(mesh, &"xapa", c + Vector3.UP * (top + 0.68), [[1.12, 0.0], [1.05, 0.40], [0.72, 0.90], [0.22, 1.20], [0.12, 1.45], [0.004, 1.7]], Color(0.22, 0.34, 0.40), 16)
	mesh.box(&"metall", c + Vector3.UP * (top + 2.65), Vector3(0.05, 0.75, 0.05), Color(0.16, 0.15, 0.14))
	mesh.box(&"metall", c + Vector3.UP * (top + 2.78), Vector3(0.05, 0.05, 0.42), Color(0.16, 0.15, 0.14))
	_b.add_collision_box(node, s, c + Vector3.UP * s.y * 0.5, 0.0, "ColisioCapella")
	var light := OmniLight3D.new()
	light.name = "LlumCapella"
	light.position = c + Vector3(-1.75, 2.6, 0.0)
	light.light_color = WARM
	light.light_energy = 1.7
	light.omni_range = 7.0
	light.shadow_enabled = false
	node.add_child(light)
	_b.night_lights.append({"light": light, "energy": 1.7, "range": 7.0})
