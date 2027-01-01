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


func _init(builder) -> void:
	super(builder)
	_rng.seed = 1318


func build(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "CarrersDelCasco"
	root.add_child(node)
	var mesh = _ground_mesh(node, {&"passeig": PILOT.paving(&"slabs")})
	_lay(mesh, SURFACES, KERBS)
	await _b.respira()
	for r: Array in RIBBONS:
		mesh.quad(&"llambordins", Vector3(r[0], RIBBON_Y, r[3]), Vector3(r[2], RIBBON_Y, r[3]), Vector3(r[2], RIBBON_Y, r[1]), Vector3(r[0], RIBBON_Y, r[1]), Color.WHITE)
	for x: float in LONG_RIBBONS:
		mesh.quad(&"llambordins", Vector3(x - 0.3, LONG_Y, 17.0), Vector3(x + 0.3, LONG_Y, 17.0), Vector3(x + 0.3, LONG_Y, -25.0), Vector3(x - 0.3, LONG_Y, -25.0), Color.WHITE)
	mesh.commit()
	await _b.respira()
	var trees = MESH.new(node, "Arbres", MATERIALS.pieces())
	for t: Array in ORANGES:
		_pit(trees, t[0], t[1])
		PLANTS.orange_tree(trees, Vector3(t[0], 0.0, t[1]), t[2], _rng)
		await _b.respira()
		_trunk(node, t[0], t[1])
	for p: Array in PALMS:
		_pit(trees, p[0], p[1])
		PLANTS.palm(trees, Vector3(p[0], 0.0, p[1]), p[2], _rng, p[3])
		await _b.respira()
		_trunk(node, p[0], p[1])
	trees.commit()
	await _b.respira()
	var iron = MESH.new(node, "Fanals", MATERIALS.pieces())
	for l: Array in LANTERNS:
		_lantern(node, iron, Vector3(l[0], 0.0, l[1]), l[2], l[3], l[4])
		await _b.respira()
	iron.commit()
	await _b.respira()
