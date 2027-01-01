extends "res://scripts/caos_street.gd"
## **Terra de La Estación 2.0**: la plaça de viatgers amb palmeres i carril de taxis,
## l'andana de rajola amb la vora de pedra, i el pati de mercaderies de llambordes.

## [tipus, x0, z0, x1, z1]
const SURFACES := [
	[&"asfalt", -44.0, -56.0, 44.0, -41.6],
	[&"plaza", -44.0, -41.6, -26.0, -20.0],
	[&"plaza", -26.0, -41.6, 26.0, -33.0],
	[&"plaza", 26.0, -41.6, 44.0, -33.6],
	[&"plaza", 26.0, -33.6, 29.4, -20.0],
	[&"plaza", 29.4, -23.8, 44.0, -20.0],
	[&"plaza", -26.0, -23.0, 26.0, -20.0],
	[&"passeig", -6.0, -33.0, 6.0, -23.0],
	[&"vorera", -22.0, -20.0, 22.0, 7.2],
	[&"llambordins", -44.0, -20.0, -22.0, 7.2],
	[&"llambordins", 22.0, -20.0, 44.0, 7.2],
	[&"llambordins", -13.4, 31.0, 44.0, 44.0],
]
const KERBS := [[-44.0, 31.0, -2.4, 31.0], [2.4, 31.0, 44.0, 31.0], [-22.0, -20.0, -22.0, 7.2], [22.0, -20.0, 22.0, 7.2]]
## Cintes de llambordes que creuen la plaça de viatgers fins a l'arc.
const RIBBONS := [[-4.6, -41.6, -4.0, -33.4], [4.0, -41.6, 4.6, -33.4]]
const RIBBON_Y := 0.040
const EDGE_Z := Vector2(7.2, 8.14)
const EDGE_Y := 0.058
const STRIPE := Color(0.68, 0.55, 0.20)
const GRANITE := Color(0.62, 0.59, 0.53)

## [x, z, alçada, seca]
const PALMS := [
	[-8.4, -37.6, 10.6, false], [8.4, -37.6, 9.8, false], [-17.0, -37.6, 11.4, false], [24.6, -37.8, 10.4, true],
	[-25.4, -36.4, 9.4, true], [27.6, -27.6, 9.0, false], [-29.6, -24.4, 10.2, false],
]
## [x, z, radi, alçada del tronc]
const MULBERRIES := [[-41.6, -36.2, 1.9, 2.4], [41.4, -36.8, 1.9, 2.4], [-10.6, 38.8, 2.1, 2.5], [8.6, 41.2, 2.0, 2.4]]
const PEARS := [[-42.6, 43.0, 1.3], [-12.0, 43.2, 1.2], [13.2, 43.2, 1.4], [41.8, 42.6, 1.5], [-42.9, 33.2, 1.0]]
## Fanals de ferro: [x, z, gir, energia, abast].
const LANTERNS := [
	[-12.6, -36.6, 0.0, 2.1, 12.0], [12.6, -36.6, 0.0, 2.1, 12.0], [-28.0, -21.4, 0.0, 1.9, 11.0], [24.4, -21.4, 0.0, 1.9, 11.0],
	[-7.6, 32.4, PI * 0.5, 1.9, 11.0], [7.6, 32.4, PI * 0.5, 1.9, 11.0], [36.0, -21.8, 0.0, 1.8, 10.0],
]


func _init(builder) -> void:
	super(builder)
	_rng.seed = 3004


func build(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "CarrersDeLaEstacion"
	root.add_child(node)
	var mesh = _ground_mesh(node, {&"passeig": PILOT.paving(&"slabs")})
	_lay(mesh, SURFACES, KERBS)
	await _b.respira()
	for r: Array in RIBBONS:
		mesh.quad(&"llambordins", Vector3(r[0], RIBBON_Y, r[3]), Vector3(r[2], RIBBON_Y, r[3]), Vector3(r[2], RIBBON_Y, r[1]), Vector3(r[0], RIBBON_Y, r[1]), Color.WHITE)
	_platform_edge(mesh)
	await _b.respira()
	mesh.commit()
	await _b.respira()
	var trees = MESH.new(node, "Arbres", MATERIALS.pieces())
	for p: Array in PALMS:
		_pit(trees, p[0], p[1])
		PLANTS.palm(trees, Vector3(p[0], 0.0, p[1]), p[2], _rng, p[3])
		await _b.respira()
		_trunk(node, p[0], p[1])
	for t: Array in MULBERRIES:
		_pit(trees, t[0], t[1])
		PLANTS.mulberry(trees, Vector3(t[0], 0.0, t[1]), t[2], t[3], _rng)
		await _b.respira()
		_trunk(node, t[0], t[1])
	for c: Array in PEARS:
		PLANTS.prickly_pear(trees, Vector3(c[0], 0.0, c[1]), c[2], _rng)
		await _b.respira()
	trees.commit()
	await _b.respira()
	# Una malla per fanal: `StaticBatcher` les fusiona, i l'auditoria de rètols en té la caixa real.
	for i in LANTERNS.size():
		var l: Array = LANTERNS[i]
		var iron = MESH.new(node, "Fanal%d" % i, MATERIALS.pieces())
		_lantern(node, iron, Vector3(l[0], 0.0, l[1]), l[2], l[3], l[4])
		await _b.respira()
		iron.commit()
		await _b.respira()


## Vora de l'andana: lloses de granit d'un metre i la franja groga gastada.
func _platform_edge(mesh) -> void:
	var count := 88
	for i in count:
		var x := -44.0 + i + 0.5
		if absf(x) < 2.2:
			continue
		var drop := 0.006 * ((i * 5) % 3)
		mesh.box(&"formigo", Vector3(x, EDGE_Y * 0.5 - 0.03 - drop * 0.5, (EDGE_Z.x + EDGE_Z.y) * 0.5), Vector3(0.985, EDGE_Y + 0.06 - drop, EDGE_Z.y - EDGE_Z.x), GRANITE.darkened(0.05 * ((i * 7) % 4)))
		if (i * 11) % 17 < 13:
			mesh.quad(&"obra", Vector3(x - 0.48, EDGE_Y + 0.004, EDGE_Z.y - 0.34), Vector3(x + 0.48, EDGE_Y + 0.004, EDGE_Z.y - 0.34),
				Vector3(x + 0.48, EDGE_Y + 0.004, EDGE_Z.y - 0.50), Vector3(x - 0.48, EDGE_Y + 0.004, EDGE_Z.y - 0.50), STRIPE.darkened(0.08 * (i % 4)))
