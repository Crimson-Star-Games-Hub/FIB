extends RefCounted
## **Edificis d'El Casco Viejo 2.0**: cases contínues de quatre a sis plantes,
## la Calle Mayor estreta, la Plaza del Cardenal tancada pels quatre costats, la
## torre de la catedral a l'esquerra, El Coso de tres pisos, el **Pasaje del
## Cardenal** i la riba popular a l'altra banda del riu. Fase 1: volums grisos.
##
## Les fitxes són dades de `caos_facade_kit.gd`; aquí no es modela cap edifici.

const KIT := preload("res://scripts/caos_facade_kit.gd")
const LANDMARKS := preload("res://scripts/caos_landmarks.gd")
const SKYLINE := preload("res://scripts/caos_skyline.gd")
const RIVER := preload("res://scripts/caos_river.gd")
const BARRIOS := preload("res://scripts/caos_casco_barrios.gd")

const BLOCKS: Array = [
	# Calle Mayor, del portal a la plaça.
	{"n": "MayorOestSud", "x": [-21.5, -3.5], "z": [28.0, 39.6], "pl": 3, "fam": &"historic", "cares": "e"},
	{"n": "MayorOestNord", "x": [-21.5, -3.6], "z": [17.0, 28.0], "pl": 4, "fam": &"historic", "cares": "en"},
	{"n": "MayorEstSud", "x": [3.6, 18.0], "z": [28.0, 39.6], "pl": 6, "fam": &"historic", "cares": "w"},
	{"n": "EdificioModerno", "x": [3.5, 20.0], "z": [17.0, 28.0], "pl": 4, "fam": &"modern", "cares": "nw"},
	{"n": "RiberaEstA", "x": [18.0, 31.0], "z": [28.0, 39.6], "pl": 4, "fam": &"historic", "cares": "s"},
	{"n": "RiberaEstB", "x": [31.0, 46.0], "z": [28.0, 39.4], "pl": 5, "fam": &"historic", "cares": "s"},
	{"n": "RiberaEstC", "x": [46.0, 60.0], "z": [28.0, 41.0], "pl": 4, "fam": &"historic", "cares": "s"},
	# Costat de ponent de la plaça i vora de les Adoberías.
	{"n": "PlazaPonent", "x": [-21.5, -15.0], "z": [3.6, 14.4], "pl": 4, "fam": &"historic", "cares": "ew"},
	{"n": "AdoberiasNord", "x": [-60.0, -44.0], "z": [4.0, 22.0], "pl": 4, "fam": &"historic", "cares": "en"},
	{"n": "AdoberiasSud", "x": [-60.0, -44.0], "z": [22.0, 41.0], "pl": 3, "fam": &"historic", "cares": "e"},
	{"n": "PonentNord", "x": [-60.0, -44.0], "z": [-38.0, -10.0], "pl": 5, "fam": &"historic", "cares": "es"},
	{"n": "FonsPalacio", "x": [-60.0, -12.0], "z": [-56.0, -38.0], "pl": 5, "fam": &"historic", "cares": "s"},
	{"n": "FonsCatedral", "x": [-12.0, 13.0], "z": [-62.0, -44.0], "pl": 5, "fam": &"historic", "cares": "s", "fons": true},
	# Llevant: carrer d'El Coso i el Pasaje del Cardenal.
	{"n": "CosoNord", "x": [13.0, 39.0], "z": [-58.0, -38.0], "pl": 6, "fam": &"historic", "cares": "s"},
	{"n": "CosoEst", "x": [39.0, 60.0], "z": [-58.0, -13.5], "pl": 5, "fam": &"historic", "cares": "ws"},
	{"n": "CalleCosoFons", "x": [44.0, 60.0], "z": [-13.5, -4.5], "pl": 6, "fam": &"historic", "cares": "w"},
	{"n": "HospitalEst", "x": [36.8, 60.0], "z": [-4.5, 10.8], "pl": 5, "fam": &"historic", "cares": "n"},
	{"n": "PasajeSud", "x": [20.0, 44.0], "z": [15.6, 28.0], "pl": 5, "fam": &"deco", "cares": "n"},
	{"n": "PasajeFons", "x": [44.0, 60.0], "z": [10.8, 28.0], "pl": 5, "fam": &"historic", "cares": "w"},
]

## Riba sud: la ciutat popular, a l'altra banda de l'aigua.
const SOUTH_BANK: Array = [
	{"n": "RibaSudA", "x": [-60.0, -34.0], "z": [92.2, 110.0], "pl": 9, "fam": &"popular", "cares": "n", "moduls": 2},
	{"n": "RibaSudB", "x": [-34.0, -7.0], "z": [92.0, 110.0], "pl": 7, "fam": &"popular", "cares": "ne"},
	{"n": "RibaSudC", "x": [7.0, 34.0], "z": [92.0, 110.0], "pl": 8, "fam": &"popular", "cares": "nw"},
	{"n": "RibaSudD", "x": [34.0, 60.0], "z": [92.2, 110.0], "pl": 11, "fam": &"popular", "cares": "n", "moduls": 2},
	{"n": "RibaSudFons", "x": [-14.0, 14.0], "z": [122.0, 134.0], "pl": 12, "fam": &"popular", "cares": "n", "fons": true},
]

const CATHEDRAL_TOWER_POS := Vector3(-15.6, 0.0, -31.2)
const SKYLINE_CFG := {
	"seed": 3103,
	"hole": [-62.0, -64.0, 62.0, 136.0],
	"river": [RIVER.Z0, RIVER.Z1],
	"landmarks": {"concrete": Vector3(-150.0, 0.0, -14.0)},
}

## Segon i tercer pis d'El Coso, damunt de l'anell de maó existent.
const COSO_TOP := 13.6
const COSO_GREY := 0.7

## Porta del passatge: es veu des de fora, però no s'hi entra.
const PASSAGE_X := 21.6
const PASSAGE_Z := [10.8, 15.5]
const PASSAGE_RIBS := 5

var _b
var _kit


func _init(builder) -> void:
	_b = builder
	_kit = KIT.new(builder)


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "CasasDelCasco"
	parent.add_child(root)
	_kit.build_all(root, BLOCKS)
	_build_cathedral_tower(root)
	_build_coso_floors(root)
	_build_passage(root)
	KIT.merge(root)
	var bank := Node3D.new()
	bank.name = "RibaSud"
	parent.add_child(bank)
	_kit.build_all(bank, SOUTH_BANK)
	KIT.merge(bank)
	RIVER.new(_b).build(parent)
	SKYLINE.build(_b, parent, SKYLINE_CFG)


func _build_cathedral_tower(root: Node3D) -> void:
	# Cos baix de la dreta: la façana real només té una torre.
	_kit.block(root, Vector3(4.9, 14.5, 6.0), Vector3(8.2, 7.25, -29.4), 0.62, false)
	LANDMARKS.cathedral_tower(_b, root, CATHEDRAL_TOWER_POS)
	var w := LANDMARKS.CATHEDRAL_TOWER_WIDTH
	_b.add_collision_box(root, Vector3(w, 22.0, w), CATHEDRAL_TOWER_POS + Vector3(0.0, 11.0, 0.0),
		0.0, "ColisioTorreCatedral")


func _build_coso_floors(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "PisosDelCoso"
	root.add_child(node)
	var mat := KIT.grey(COSO_GREY)
	var radius := BARRIOS.COSO_RADIUS - 0.5
	var segments := BARRIOS.COSO_SEGMENTS
	var y0 := BARRIOS.COSO_HEIGHT + 0.4
	var length := 2.0 * radius * tan(PI / segments) + 0.06
	for i in segments:
		var a := TAU * i / segments
		var p := BARRIOS.COSO_CENTER + Vector3(sin(a), 0.0, cos(a)) * radius
		_b.add_mesh_box(Vector3(length, COSO_TOP - y0, 0.9), Vector3(p.x, (COSO_TOP + y0) * 0.5, p.z),
			mat, Vector3(0.0, a, 0.0), node)
		for y: float in [(COSO_TOP + y0) * 0.5, COSO_TOP]:
			_b.add_mesh_box(Vector3(length + 0.1, 0.35, 1.35), Vector3(p.x, y, p.z), mat,
				Vector3(0.0, a, 0.0), node)


func _build_passage(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "PasajeDelCardenal"
	root.add_child(node)
	var z0 := float(PASSAGE_Z[0])
	var z1 := float(PASSAGE_Z[1])
	var cz := (z0 + z1) * 0.5
	var width := z1 - z0
	for z: float in [z0 + 0.35, z1 - 0.3]:
		_kit.block(node, Vector3(0.9, 8.4, 0.7), Vector3(PASSAGE_X, 4.2, z), 0.8)
	_kit.block(node, Vector3(0.8, 1.6, width - 0.1), Vector3(PASSAGE_X, 7.6, cz), 0.8, false)
	for i in 9:
		_b.add_mesh_box(Vector3(0.07, 4.2, 0.07),
			Vector3(PASSAGE_X, 2.1, z0 + 0.95 + (width - 1.85) * i / 8.0), KIT.grey(0.3),
			Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(0.3, 4.4, width), Vector3(PASSAGE_X, 2.2, cz), 0.0,
		"ColisioReixaPasaje")
	# Costelles de la volta de vidre.
	for i in PASSAGE_RIBS:
		_b.add_mesh_box(Vector3(0.35, 0.35, width + 0.2), Vector3(PASSAGE_X + 4.0 + 4.0 * i, 9.2, cz + 0.12),
			KIT.grey(0.8), Vector3.ZERO, node)
