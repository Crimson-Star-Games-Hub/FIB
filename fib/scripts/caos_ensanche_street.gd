extends "res://scripts/caos_street.gd"
## **Terra i arbres d'El Ensanche 2.0**: calçada, voreres de panot, llosa de la
## plaça, vies amb llambordins, passeig polit de La Colonia, palmeres i tarongers.
## La manera de fer-los és a `caos_street.gd`.

const RAIL_TOP := 0.047
const RAIL_COLOR := Color(0.36, 0.25, 0.18)

## [x0, z0, x1, z1] de cada paviment.
const SURFACES := [
	[&"asfalt", -60.0, -5.4, -18.0, 5.4],
	[&"asfalt", -4.0, 20.0, 4.0, 60.0],
	[&"asfalt", -60.0, 21.6, -4.0, 25.0],
	[&"asfalt", 4.0, 21.6, 44.0, 25.0],
	[&"vorera", -60.0, -9.4, -18.0, -5.4],
	[&"vorera", -60.0, 5.4, -18.0, 9.4],
	[&"vorera", -9.4, 25.0, -4.0, 60.0],
	[&"vorera", 4.0, 25.0, 9.4, 60.0],
	[&"vorera", -44.0, 25.0, -9.4, 27.0],
	[&"vorera", 9.4, 25.0, 44.0, 27.0],
	[&"plaza", -18.0, -16.0, 24.0, 20.0],
	[&"plaza", -18.0, -20.6, -11.3, -16.0],
	[&"plaza", 11.3, -28.0, 24.0, -16.0],
	[&"passeig", -11.3, -29.5, 11.3, -16.0],
	[&"passeig", -42.4, -34.0, -11.9, -20.9],
]
## Vores entre calçada i vorera: [x0, z0, x1, z1] de l'eix.
const KERBS := [
	[-60.0, -5.4, -18.0, -5.4], [-60.0, 5.4, -18.0, 5.4],
	[-4.0, 25.0, -4.0, 60.0], [4.0, 25.0, 4.0, 60.0],
	[-44.0, 25.0, -4.0, 25.0], [4.0, 25.0, 44.0, 25.0],
]

const RAIL_X := [-60.0, 17.0]
const TRACKS_Z := [3.2, -3.2]
const RAIL_GAUGE := 0.72
const SETTS_HALF := 1.15

## [x, z, alçada]
const PALMS := [
	[-13.6, -13.4, 9.5], [13.0, -13.6, 11.0], [13.4, 14.2, 10.2], [-10.4, 19.2, 8.6],
	[-6.0, 30.5, 9.0], [6.0, 30.5, 10.4], [-6.0, 36.5, 11.0], [6.0, 36.5, 9.4],
]
## [x, z, radi de la copa]
const ORANGE_TREES := [
	[-35.4, -6.9, 1.05], [-23.6, -6.9, 1.10], [-20.6, -6.9, 0.95],
	[-33.6, 7.0, 1.05], [-30.6, 7.0, 0.95],
	[-9.2, -18.0, 1.15], [9.2, -18.0, 1.15], [9.2, -21.8, 1.20], [9.2, -25.6, 1.10],
]
static var _colonia_paving: ShaderMaterial = null


func _init(builder) -> void:
	super(builder)
	_rng.seed = 30001


func build(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "CarrersDelEnsanche"
	root.add_child(node)
	var mesh = _ground_mesh(node, {&"passeig": _polished()})
	_lay(mesh, SURFACES, KERBS)
	await _b.respira()
	_tracks(mesh)
	await _b.respira()
	mesh.commit()
	await _b.respira()
	var trees = MESH.new(node, "Arbres", MATERIALS.pieces())
	for p: Array in PALMS:
		_pit(trees, p[0], p[1])
		PLANTS.palm(trees, Vector3(p[0], 0.0, p[1]), p[2], _rng)
		await _b.respira()
		_trunk(node, p[0], p[1])
	for t: Array in ORANGE_TREES:
		_pit(trees, t[0], t[1])
		PLANTS.orange_tree(trees, Vector3(t[0], 0.0, t[1]), t[2], _rng)
		await _b.respira()
		_trunk(node, t[0], t[1])
	trees.commit()
	await _b.respira()


func _tracks(mesh) -> void:
	var length: float = RAIL_X[1] - RAIL_X[0]
	var cx: float = RAIL_X[0] + length * 0.5
	for z: float in TRACKS_Z:
		_plate(mesh, &"llambordins", RAIL_X[0], z - SETTS_HALF, RAIL_X[1], z + SETTS_HALF)
		for side: float in [-1.0, 1.0]:
			mesh.box(&"metall", Vector3(cx, RAIL_TOP - 0.05, z + side * RAIL_GAUGE), Vector3(length, 0.10, 0.07), RAIL_COLOR)


## Lloses grans, clares i netes: només les tenen el passeig del casino i La Colonia.
static func _polished() -> ShaderMaterial:
	if _colonia_paving == null:
		_colonia_paving = PILOT.paving(&"slabs").duplicate() as ShaderMaterial
		_colonia_paving.resource_name = "MAT_CaosPasseigPolit"
		_colonia_paving.set_shader_parameter("piece", Vector2(0.90, 0.90))
		_colonia_paving.set_shader_parameter("bond", 0.0)
		_colonia_paving.set_shader_parameter("joint", 0.004)
		_colonia_paving.set_shader_parameter("stone_color", Color(0.60, 0.55, 0.45))
		_colonia_paving.set_shader_parameter("band_every", 4.5)
		_colonia_paving.set_shader_parameter("dirt_amount", 0.10)
		_colonia_paving.set_shader_parameter("broken_amount", 0.0)
	return _colonia_paving
