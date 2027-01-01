extends RefCounted
## **Edificis d'El Casco Viejo 2.0**: cases contínues de quatre a sis plantes,
## la Calle Mayor estreta, la Plaza del Cardenal tancada pels quatre costats, la
## torre de la catedral a l'esquerra, el **Pasaje del Cardenal** i la riba popular a
## l'altra banda del riu. L'aspecte de cada casa és a `caos_casco_looks.gd`.
##
## Les fitxes són dades de `caos_facade_kit.gd`; aquí no es modela cap edifici.

const KIT := preload("res://scripts/caos_facade_kit.gd")
const DETAIL := preload("res://scripts/caos_facade_detail.gd")
const LOOKS := preload("res://scripts/caos_casco_looks.gd")
const TOWER := preload("res://scripts/caos_casco_tower.gd")
const PASSAGE := preload("res://scripts/caos_casco_passage.gd")
const STREET := preload("res://scripts/caos_casco_street.gd")
const SIGNS := preload("res://scripts/caos_signs.gd")
const SCRAP := preload("res://scripts/caos_scrap.gd")
const SKYLINE := preload("res://scripts/caos_skyline.gd")
const RIVER := preload("res://scripts/caos_river.gd")

const BLOCKS: Array = [
	# Calle Mayor, del portal a la plaça.
	{"n": "MayorOestSud", "x": [-21.5, -3.5], "z": [28.0, 39.6], "pl": 3, "fam": &"historic", "cares": "es"},
	{"n": "MayorOestNord", "x": [-21.5, -3.6], "z": [17.0, 28.0], "pl": 4, "fam": &"historic", "cares": "en"},
	{"n": "MayorEstSud", "x": [3.6, 18.0], "z": [28.0, 39.6], "pl": 6, "fam": &"historic", "cares": "ws"},
	{"n": "EdificioModerno", "x": [3.5, 20.0], "z": [17.0, 28.0], "pl": 4, "fam": &"modern", "cares": "nw"},
	{"n": "RiberaEstA", "x": [18.0, 31.0], "z": [28.0, 39.6], "pl": 4, "fam": &"historic", "cares": "s"},
	{"n": "RiberaEstB", "x": [31.0, 46.0], "z": [28.0, 39.4], "pl": 5, "fam": &"historic", "cares": "s"},
	{"n": "RiberaEstC", "x": [46.0, 60.0], "z": [28.0, 41.0], "pl": 4, "fam": &"historic", "cares": "s"},
	# Costat de ponent de la plaça i vora de les Adoberías.
	{"n": "PlazaPonent", "x": [-21.5, -15.0], "z": [3.6, 14.4], "pl": 4, "fam": &"historic", "cares": "ewns"},
	{"n": "AdoberiasNord", "x": [-60.0, -44.0], "z": [4.0, 22.0], "pl": 4, "fam": &"historic", "cares": "en"},
	{"n": "AdoberiasSud", "x": [-60.0, -44.0], "z": [22.0, 41.0], "pl": 3, "fam": &"historic", "cares": "es"},
	{"n": "PonentNord", "x": [-60.0, -44.0], "z": [-38.0, -10.0], "pl": 5, "fam": &"historic", "cares": "es"},
	{"n": "FonsPalacio", "x": [-60.02, -12.0], "z": [-56.0, -38.0], "pl": 5, "fam": &"historic", "cares": "s"},
	{"n": "FonsCatedral", "x": [-12.0, 13.0], "z": [-62.0, -44.0], "pl": 5, "fam": &"historic", "cares": "s", "fons": true},
	# Llevant: carrer d'El Coso i el Pasaje del Cardenal.
	{"n": "CosoNord", "x": [13.0, 39.0], "z": [-58.0, -38.0], "pl": 6, "fam": &"historic", "cares": "s"},
	{"n": "CosoEst", "x": [39.0, 60.0], "z": [-58.0, -13.5], "pl": 5, "fam": &"historic", "cares": "ws"},
	{"n": "CalleCosoFons", "x": [44.0, 60.0], "z": [-13.48, -4.5], "pl": 6, "fam": &"historic", "cares": "w"},
	{"n": "HospitalEst", "x": [36.8, 60.0], "z": [-4.5, 10.8], "pl": 5, "fam": &"historic", "cares": "n"},
	{"n": "PasajeSud", "x": [20.0, 44.0], "z": [15.6, 28.0], "pl": 5, "fam": &"deco", "cares": "n"},
	{"n": "PasajeFons", "x": [44.0, 60.0], "z": [10.83, 28.0], "pl": 5, "fam": &"historic", "cares": "w"},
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
	"seed": 3103, "acabat": true,
	"hole": [-62.0, -64.0, 62.0, 136.0],
	"river": [RIVER.Z0, RIVER.Z1],
	"landmarks": {"concrete": Vector3(-150.0, 0.0, -14.0)},
}

## Plaques de carrer: [text, posició, cara].
const PLATES := [
	["CALLE MAYOR", Vector3(-7.2, 3.0, 41.25), "s"], ["PLAZA DEL CARDENAL", Vector3(-19.6, 5.0, 17.0), "n"],
	["CALLE DE LAS ADOBERÍAS", Vector3(-21.5, 5.0, 13.6), "w"], ["TRAVESÍA DEL OBISPO", Vector3(-20.6, 5.0, 3.6), "n"],
	["CALLE DEL COSO", Vector3(44.0, 5.0, -5.4), "w"], ["CALLE DE LA CARIDAD", Vector3(20.9, 5.6, -1.9), "w"],
	["PASEO DEL RÍO", Vector3(9.4, 3.0, 41.25), "s"], ["PUENTE DE LOS PELIGROS", Vector3(-7.0, 3.0, 92.0), "n"],
]
const PLATE_WIDTH := 1.3
## Tendals de façana a façana a la Calle Mayor: [z0, z1, color].
const SAILS := [[19.6, 22.4, 0], [24.0, 26.8, 5], [30.6, 33.2, 1], [34.4, 36.6, 0]]
const SAIL_X := Vector2(-2.7, 2.75)
const SAIL_Y := Vector2(8.9, 9.3)
const CABLES := [
	[Vector3(-3.4, 11.4, 29.0), Vector3(3.4, 11.8, 29.6), 0.5], [Vector3(-3.4, 11.0, 18.4), Vector3(3.4, 12.0, 18.0), 0.6],
	[Vector3(-15.0, 13.0, 13.6), Vector3(-3.7, 13.4, 17.2), 0.9], [Vector3(20.8, 8.4, 9.6), Vector3(19.8, 11.6, 17.2), 0.4],
	[Vector3(-21.6, 12.6, 5.0), Vector3(-43.9, 12.8, 7.4), 1.5],
]

var _b
var _kit


func _init(builder) -> void:
	_b = builder
	_kit = DETAIL.new(builder, LOOKS.LOOKS)


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "CasasDelCasco"
	parent.add_child(root)
	await _kit.build_all(root, BLOCKS)
	await _b.respira()
	await TOWER.build(_b, root, CATHEDRAL_TOWER_POS)
	await _b.respira()
	PASSAGE.build(_b, root)
	await _b.respira()
	await STREET.new(_b).build(root)
	await _b.respira()
	_street_life(root)
	await _b.respira()
	KIT.merge(root)
	await _b.respira()
	var bank := Node3D.new()
	bank.name = "RibaSud"
	parent.add_child(bank)
	await _kit.build_all(bank, SOUTH_BANK)
	await _b.respira()
	KIT.merge(bank)
	await _b.respira()
	await RIVER.new(_b).build(parent)
	await _b.respira()
	await SKYLINE.build(_b, parent, SKYLINE_CFG)
	await _b.respira()


## Plaques, tendals de façana a façana i cables.
func _street_life(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "VidaDelCarrer"
	root.add_child(node)
	var mesh = DETAIL.MESH.new(node, "CablesElectrics", DETAIL.MATERIALS.pieces())
	for p: Array in PLATES:
		var normal: Vector3 = {"n": Vector3.FORWARD, "s": Vector3.BACK, "e": Vector3.RIGHT, "w": Vector3.LEFT}[p[2]]
		SIGNS.place(node, mesh, p[0], p[1] + normal * 0.03, Basis(Vector3.UP.cross(normal), Vector3.UP, normal), PLATE_WIDTH, 0.05)
	for c: Array in CABLES:
		SCRAP.cable(mesh, c[0], c[1], c[2])
	for s: Array in SAILS:
		var a0 := Vector3(SAIL_X.x, SAIL_Y.x, s[1])
		var a1 := Vector3(SAIL_X.x, SAIL_Y.x, s[0])
		var b0 := Vector3(SAIL_X.y, SAIL_Y.y, s[1])
		var b1 := Vector3(SAIL_X.y, SAIL_Y.y, s[0])
		SCRAP.sail(mesh, a0, a1, b0, b1, 0.6, SCRAP.CLOTHS[s[2]])
		for pair: Array in [[a0, b0], [a1, b1]]:
			SCRAP.cable(mesh, pair[0] + Vector3.LEFT * 0.75, pair[0], 0.0)
			SCRAP.cable(mesh, pair[1], pair[1] + Vector3.RIGHT * 0.75, 0.0)
	mesh.commit()
