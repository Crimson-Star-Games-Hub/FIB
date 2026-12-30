extends "res://scripts/caos_street.gd"
## **Carrers d'El Casco Viejo 2.0**: llambordes a la Calle Mayor, lloses a la plaça,
## el passeig del riu amb palmeres, tarongers i fanals de ferro forjat.

## [tipus, x0, z0, x1, z1]
const SURFACES := [
	[&"plaza", -26.0, -26.4, 16.4, -9.6],
	[&"plaza", -15.0, -9.6, 18.4, 17.0],
	[&"plaza", 16.4, -14.0, 44.0, -9.6],
	[&"plaza", 18.4, -9.6, 44.0, -5.0],
	[&"plaza", 18.4, -5.0, 20.7, 17.0],
	[&"llambordins", -3.6, 17.0, 3.6, 41.2],
	[&"llambordins", -44.0, -9.6, -15.0, 3.6],
	[&"llambordins", -44.0, 3.6, -40.0, 38.8],
	[&"llambordins", -25.4, 3.6, -21.5, 38.8],
	[&"passeig", -60.0, 41.2, 60.0, 49.4],
	[&"vorera", -60.0, 78.6, -3.6, 92.0],
	[&"vorera", 3.6, 78.6, 60.0, 92.0],
	[&"llambordins", -3.6, 78.6, 3.6, 92.0],
	[&"asfalt", -3.6, 92.0, 3.6, 122.0],
]
const KERBS := [[-3.6, 78.6, -3.6, 91.9], [3.6, 78.6, 3.6, 91.9]]
## Cintes de llambordes que quadriculen la plaça: [x0, z0, x1, z1].
const RIBBONS := [
	[-26.0, -14.3, 16.4, -13.7], [-15.0, -6.3, 20.6, -5.7], [-15.0, 1.7, 20.6, 2.3], [-15.0, 13.4, 20.6, 14.0],
]
const RIBBON_Y := 0.039
## Les tres cintes que van cap a la catedral, una mica més altes que les altres.
const LONG_RIBBONS := [-4.3, 4.3, 12.4]
const LONG_Y := 0.042

## [x, z, radi]
const ORANGES := [
	[-9.8, 14.6, 1.35], [9.8, 14.6, 1.45], [-11.8, -3.6, 1.35], [-11.8, -10.4, 1.45], [12.4, -2.6, 1.40], [12.4, -10.6, 1.35],
	[-24.4, 5.0, 1.30], [35.4, -8.6, 1.30], [40.6, -8.6, 1.40],
]
## [x, z, alçada, seca]
const PALMS := [
	[-13.0, 47.4, 10.4, false], [-21.0, 47.4, 9.2, false], [-29.0, 47.4, 11.0, true], [-37.0, 47.4, 9.8, false],
	[13.0, 47.4, 9.6, false], [21.0, 47.4, 11.2, false], [29.0, 47.4, 9.0, true], [37.0, 47.4, 10.6, false],
	[-14.0, 81.0, 9.4, false], [-24.0, 81.0, 10.8, false], [16.0, 81.0, 10.2, false], [26.0, 81.0, 9.0, true],
	[-21.4, -13.6, 11.6, false],
]
## Fanals: [x, z, gir, energia, abast]. Tenen quatre fanalets i un sol llum.
const LANTERNS := [
	[2.9, 33.0, 0.0, 2.2, 12.0], [-2.9, 24.0, 0.0, 2.2, 12.0], [-12.6, 12.6, 0.0, 2.0, 11.5], [12.6, 12.6, 0.0, 2.0, 11.5],
	[-17.0, -6.0, 0.0, 2.0, 11.0], [17.4, -8.6, 0.0, 2.0, 11.0], [-23.4, 8.4, 0.0, 1.9, 10.5],
	[-9.0, 47.6, 0.0, 2.0, 12.0], [9.0, 47.6, 0.0, 2.0, 12.0], [-8.0, 82.0, 0.0, 2.0, 12.0],
	# Damunt dels ampits, al mig del pont.
	[-4.375, 64.0, PI * 0.5, 1.8, 13.0], [4.375, 64.0, PI * 0.5, 1.8, 13.0],
]
const LANTERN_HEIGHT := 3.5
const IRON := Color(0.11, 0.13, 0.12)
const WARM := Color(1.0, 0.72, 0.42)


func _init(builder) -> void:
	super(builder)
	_rng.seed = 1318


func build(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "CarrersDelCasco"
	root.add_child(node)
	var mesh = _ground_mesh(node, {&"passeig": PILOT.paving(&"slabs")})
	_lay(mesh, SURFACES, KERBS)
	for r: Array in RIBBONS:
		mesh.quad(&"llambordins", Vector3(r[0], RIBBON_Y, r[3]), Vector3(r[2], RIBBON_Y, r[3]), Vector3(r[2], RIBBON_Y, r[1]), Vector3(r[0], RIBBON_Y, r[1]), Color.WHITE)
	for x: float in LONG_RIBBONS:
		mesh.quad(&"llambordins", Vector3(x - 0.3, LONG_Y, 17.0), Vector3(x + 0.3, LONG_Y, 17.0), Vector3(x + 0.3, LONG_Y, -25.0), Vector3(x - 0.3, LONG_Y, -25.0), Color.WHITE)
	mesh.commit()
	var trees = MESH.new(node, "Arbres", MATERIALS.pieces())
	for t: Array in ORANGES:
		_pit(trees, t[0], t[1])
		PLANTS.orange_tree(trees, Vector3(t[0], 0.0, t[1]), t[2], _rng)
		_trunk(node, t[0], t[1])
	for p: Array in PALMS:
		_pit(trees, p[0], p[1])
		PLANTS.palm(trees, Vector3(p[0], 0.0, p[1]), p[2], _rng, p[3])
		_trunk(node, p[0], p[1])
	trees.commit()
	var iron = MESH.new(node, "Fanals", MATERIALS.pieces())
	for l: Array in LANTERNS:
		_lantern(node, iron, Vector3(l[0], 0.0, l[1]), l[2], l[3], l[4])
	iron.commit()


## Fanal fernandí: peu de ferro colat, dos braços amb fanalet i un al cap.
func _lantern(node: Node3D, mesh, pos: Vector3, turn: float, energy: float, reach: float) -> void:
	var h := LANTERN_HEIGHT
	_turned(mesh, pos, [[0.26, -0.03], [0.26, 0.10], [0.20, 0.16], [0.17, 0.55], [0.21, 0.62], [0.13, 0.72], [0.075, 1.0], [0.10, 1.06], [0.065, 1.14],
		[0.05, h - 0.75], [0.09, h - 0.68], [0.05, h - 0.58], [0.05, h - 0.02], [0.10, h]])
	var side := Basis(Vector3.UP, turn).x
	for s: float in [-1.0, 1.0]:
		var prev := pos + Vector3.UP * (h - 0.95)
		for i in 5:
			var t := (i + 1) / 5.0
			var p := pos + side * s * 0.62 * t + Vector3.UP * (h - 0.95 + 0.34 * sin(t * PI * 0.5) * (1.0 if t < 1.0 else 0.92))
			mesh.rod(&"metall", prev, p, 0.022, IRON, 6)
			prev = p
		_lamp(mesh, prev)
	_lamp(mesh, pos + Vector3.UP * h)
	var light := OmniLight3D.new()
	light.name = "LlumFanal"
	light.position = pos + Vector3.UP * (h + 0.35)
	light.light_color = WARM
	light.light_energy = energy
	light.omni_range = reach
	light.shadow_enabled = false
	node.add_child(light)
	_b.night_lights.append({"light": light, "energy": energy, "range": reach})
	_b.add_collision_box(node, Vector3(0.42, h, 0.42), pos + Vector3.UP * h * 0.5, 0.0, "ColisioFanal")


## Fanalet de quatre vidres amb caputxó.
func _lamp(mesh, foot: Vector3) -> void:
	var rings: Array = []
	for p: Vector2 in [Vector2(0.085, 0.05), Vector2(0.15, 0.42)]:
		rings.append([foot + Vector3(-p.x, p.y, -p.x), foot + Vector3(-p.x, p.y, p.x), foot + Vector3(p.x, p.y, p.x), foot + Vector3(p.x, p.y, -p.x)])
	mesh.loft(&"llum", rings, Color.WHITE, true, false)
	for k in 4:
		mesh.rod(&"metall", rings[0][k], rings[1][k], 0.014, IRON, 4)
	_turned(mesh, foot, [[0.05, 0.0], [0.13, 0.03], [0.13, 0.06], [0.05, 0.07]], 8)
	_turned(mesh, foot, [[0.23, 0.40], [0.24, 0.44], [0.13, 0.60], [0.05, 0.66], [0.07, 0.71], [0.004, 0.82]], 8)


func _turned(mesh, base: Vector3, profile: Array, sides := 10) -> void:
	mesh.loft(&"metall", profile.map(func(p: Array) -> Array: return mesh.ring(base + Vector3.UP * float(p[1]), p[0], sides)), IRON)
