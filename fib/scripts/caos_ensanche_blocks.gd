extends RefCounted
## **Edificis d'El Ensanche 2.0**: l'avinguda de façanes contínues, els blocs
## populars del sud, l'única obra aturada, la torre de formigó i **La Colonia**,
## l'illa rica Art Déco al voltant de l'Embaixada. Fase 1: volums grisos.
##
## Les fitxes són dades de `caos_facade_kit.gd`; aquí no es modela cap edifici.

const KIT := preload("res://scripts/caos_facade_kit.gd")
const LANDMARKS := preload("res://scripts/caos_landmarks.gd")
const SKYLINE := preload("res://scripts/caos_skyline.gd")

const BLOCKS: Array = [
	# Avenida de la Reconstrucción: secció de Gran Vía, de portal a plaça.
	{"n": "AvenidaNordA", "x": [-60.0, -44.0], "z": [-21.0, -9.0], "pl": 10, "fam": &"avinguda", "cares": "s"},
	{"n": "AvenidaNordB", "x": [-44.0, -31.0], "z": [-21.0, -8.8], "pl": 12, "fam": &"avinguda", "cares": "s"},
	{"n": "ObraAturada", "x": [-30.6, -19.0], "z": [-20.0, -9.2], "pl": 5, "fam": &"avinguda", "estat": &"esquelet"},
	{"n": "AvenidaSudA", "x": [-60.0, -44.0], "z": [9.0, 20.0], "pl": 9, "fam": &"avinguda", "cares": "n"},
	{"n": "AvenidaSudB", "x": [-44.0, -31.5], "z": [8.8, 20.0], "pl": 11, "fam": &"avinguda", "cares": "ns"},
	{"n": "AvenidaSudC", "x": [-31.5, -19.0], "z": [9.2, 19.8], "pl": 9, "fam": &"avinguda", "cares": "nes"},
	# Blocs populars habitats, a banda i banda del pas cap a La Estación.
	{"n": "PopularSudOest", "x": [-60.0, -9.0], "z": [26.0, 52.0], "pl": 8, "fam": &"popular", "cares": "ne", "moduls": 4},
	{"n": "PopularTancaOest", "x": [-60.0, -44.0], "z": [20.0, 26.0], "pl": 7, "fam": &"popular", "cares": "e"},
	{"n": "PopularSudEst", "x": [9.0, 60.0], "z": [26.0, 52.0], "pl": 10, "fam": &"popular", "cares": "nw", "moduls": 4},
	{"n": "PopularTancaEst", "x": [44.0, 60.0], "z": [9.5, 26.0], "pl": 9, "fam": &"popular", "cares": "w"},
	# Llevant de la plaça: la Casa de Canvi queda als baixos d'un edifici vell.
	{"n": "PlazaSudEst", "x": [25.0, 44.0], "z": [11.9, 20.0], "pl": 8, "fam": &"avinguda", "cares": "ws"},
	{"n": "CasaDeCambioAlta", "x": [23.4, 35.7], "z": [-1.7, 11.7], "y": 5.3, "pl": 3, "fam": &"historic", "cares": "w"},
	{"n": "PlazaNordEst", "x": [24.0, 40.8], "z": [-9.6, -1.9], "pl": 6, "fam": &"avinguda", "cares": "wn"},
	{"n": "TecnatEst", "x": [41.0, 60.0], "z": [-48.0, -7.4], "pl": 9, "fam": &"popular", "cares": "w"},
	{"n": "TecnatNord", "x": [16.0, 41.0], "z": [-50.0, -35.2], "pl": 8, "fam": &"avinguda", "cares": "s"},
	{"n": "FonsEmbajada", "x": [-14.0, 16.0], "z": [-64.0, -48.0], "pl": 10, "fam": &"avinguda", "cares": "s", "fons": true},
	# La Colonia: edificis baixos, simètrics i esglaonats, i un de sol a llevant.
	{"n": "ColoniaPonent", "x": [-60.0, -42.0], "z": [-34.4, -21.2], "pl": 4, "fam": &"deco", "cares": "e"},
	{"n": "ColoniaNordA", "x": [-42.0, -28.6], "z": [-48.0, -34.2], "pl": 6, "fam": &"deco", "cares": "s"},
	{"n": "ColoniaNordB", "x": [-28.0, -14.6], "z": [-48.0, -34.0], "pl": 5, "fam": &"deco", "cares": "s"},
	{"n": "ColoniaLlevant", "x": [15.2, 22.8], "z": [-35.0, -17.6], "pl": 5, "fam": &"deco", "cares": "se"},
]

const CONCRETE_TOWER_POS := Vector3(48.0, 0.0, 1.0)
const SKYLINE_CFG := {
	"seed": 3101,
	"hole": [-62.0, -66.0, 62.0, 54.0],
	"landmarks": {"cathedral": Vector3(-150.0, 0.0, -24.0)},
}

## Jardí de La Colonia: tanca, porta oberta al passeig, font i tarongers.
const GARDEN_WALL_Z := -20.7
const GARDEN_WALL_X := -11.6
const GARDEN_GATE := [-26.4, -22.2]
const GARDEN_FOUNTAIN := Vector3(-26.5, 0.0, -27.4)
const GARDEN_TREES := [
	[-38.5, -24.2], [-38.5, -30.6], [-32.5, -24.2], [-32.5, -30.6],
	[-20.5, -24.2], [-20.5, -30.6], [-15.6, -30.6], [-15.6, -23.4],
]
const WALL_HEIGHT := 2.6

## Tramvia encallat i vies al costat sud de la calçada.
const TRAM_POS := Vector3(-26.5, 0.0, 3.2)
const TRAM_SIZE := Vector3(13.0, 3.0, 2.3)
const RAIL_X := [-60.0, 17.0]
const TRACKS_Z := [3.2, -3.2]
const RAIL_GAUGE := 0.72

var _b
var _kit


func _init(builder) -> void:
	_b = builder
	_kit = KIT.new(builder)


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "BloquesDelEnsanche"
	parent.add_child(root)
	_kit.build_all(root, BLOCKS)
	_build_concrete_tower(root)
	_build_colonia_garden(root)
	_build_tram(root)
	KIT.merge(root)
	SKYLINE.build(_b, parent, SKYLINE_CFG)


func _build_concrete_tower(root: Node3D) -> void:
	LANDMARKS.concrete_tower(_b, root, CONCRETE_TOWER_POS)
	var size := Vector3(LANDMARKS.CONCRETE_SIZE.x, 40.0, LANDMARKS.CONCRETE_SIZE.y)
	_b.add_collision_box(root, size, CONCRETE_TOWER_POS + Vector3(0.0, 20.0, 0.0), 0.0,
		"ColisioTorreDeFormigo")


func _build_colonia_garden(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "LaColonia"
	root.add_child(node)
	var grey := 0.8
	var y := WALL_HEIGHT * 0.5
	_kit.block(node, Vector3(19.5, WALL_HEIGHT, 0.4), Vector3(-21.25, y, GARDEN_WALL_Z), grey)
	for span: Array in [[-28.0, GARDEN_GATE[0]], [GARDEN_GATE[1], GARDEN_WALL_Z + 0.2]]:
		var length := float(span[1]) - float(span[0])
		_kit.block(node, Vector3(0.42, WALL_HEIGHT - 0.03, length),
			Vector3(GARDEN_WALL_X, y, float(span[0]) + length * 0.5), grey)
	_kit.block(node, Vector3(2.4, WALL_HEIGHT - 0.06, 0.38), Vector3(-12.72, y, -28.1), grey)
	for z: float in GARDEN_GATE:
		_kit.block(node, Vector3(0.9, 4.6, 0.9), Vector3(GARDEN_WALL_X, 2.3, z), grey)
	_b.add_mesh_cylinder(2.4, 0.6, GARDEN_FOUNTAIN + Vector3(0.0, 0.3, 0.0), KIT.grey(grey),
		Vector3.ZERO, node)
	_b.add_mesh_cylinder(0.4, 2.6, GARDEN_FOUNTAIN + Vector3(0.0, 1.3, 0.0), KIT.grey(grey),
		Vector3.ZERO, node)
	_b.add_cylinder_collision(node, GARDEN_FOUNTAIN, 2.4, 1.0, "ColisioFontColonia")
	for spec: Array in GARDEN_TREES:
		_kit.round_tree(node, float(spec[0]), float(spec[1]))


func _build_tram(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "TranviaVarado"
	root.add_child(node)
	var length := float(RAIL_X[1]) - float(RAIL_X[0])
	for track: float in TRACKS_Z:
		for side: float in [-1.0, 1.0]:
			_b.add_mesh_box(Vector3(length, 0.05, 0.08),
				Vector3(float(RAIL_X[0]) + length * 0.5, 0.0, track + side * RAIL_GAUGE),
				KIT.grey(0.22), Vector3.ZERO, node)
	_kit.block(node, TRAM_SIZE, TRAM_POS + Vector3(0.0, TRAM_SIZE.y * 0.5 + 0.35, 0.0), 0.62)
	for x: float in [-4.0, 4.0]:
		_kit.block(node, Vector3(2.6, 0.5, 1.7), TRAM_POS + Vector3(x, 0.24, 0.0), 0.25, false)
