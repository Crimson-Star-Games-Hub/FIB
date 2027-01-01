extends RefCounted
## **Edificis d'El Arrabal 2.0**: els blocs brutalistes que tanquen el barri per
## les quatre bandes. El Cobertizo i la Posada queden als baixos de dos blocs, i
## les Barracas al pati que hi ha entremig. Fase 3: acabats definitius.
##
## Les fitxes només diuen mides; l'aspecte és a `caos_arrabal_looks.gd`, els
## carrers a `caos_arrabal_street.gd` i els horts a `caos_arrabal_yard.gd`.

const KIT := preload("res://scripts/caos_facade_kit.gd")
const DETAIL := preload("res://scripts/caos_facade_detail.gd")
const LOOKS := preload("res://scripts/caos_arrabal_looks.gd")
const STREET := preload("res://scripts/caos_arrabal_street.gd")
const YARD := preload("res://scripts/caos_arrabal_yard.gd")
const SCRAP := preload("res://scripts/caos_scrap.gd")
const SIGNS := preload("res://scripts/caos_signs.gd")
const SKYLINE := preload("res://scripts/caos_skyline.gd")

const BLOCKS: Array = [
	# Ponent: el bloc del Cobertizo va sobre pilotis.
	{"n": "BlocCobertizo", "x": [-58.0, -33.4], "z": [-15.0, 21.0], "y": 5.6, "pl": 9, "fam": &"popular", "cares": "e", "peu": "e", "peu_salta": [-2.0, 11.0]},
	{"n": "BlocNordOest", "x": [-58.0, -34.0], "z": [-36.2, -15.0], "pl": 12, "fam": &"popular", "cares": "e"},
	{"n": "BlocPonentSud", "x": [-58.0, -33.0], "z": [21.0, 27.0], "pl": 11, "fam": &"popular", "cares": "e"},
	{"n": "BlocSudOest", "x": [-58.0, -11.5], "z": [27.0, 42.9], "pl": 8, "fam": &"popular", "cares": "ne", "moduls": 3},
	# Nord: blocs lineals de cinc plantes a banda i banda del pas al Casco.
	{"n": "LinealNordOest", "x": [-58.0, -5.2], "z": [-52.0, -36.4], "pl": 5, "fam": &"popular", "cares": "s"},
	{"n": "LinealNordEst", "x": [5.2, 58.0], "z": [-52.0, -36.4], "pl": 5, "fam": &"popular", "cares": "s"},
	{"n": "BlocPosada", "x": [9.6, 22.4], "z": [-34.6, -16.9], "y": 5.5, "pl": 5, "fam": &"popular", "cares": "swe"},
	# Llevant: el pati de les Barracas.
	{"n": "BlocNordEst", "x": [30.0, 60.0], "z": [-36.2, -13.2], "pl": 9, "fam": &"popular", "cares": "sw"},
	{"n": "BlocLlevant", "x": [44.0, 60.0], "z": [-13.2, 27.5], "pl": 12, "fam": &"popular", "cares": "w", "moduls": 3},
	{"n": "BlocSudEst", "x": [14.5, 60.0], "z": [27.5, 42.9], "pl": 10, "fam": &"popular", "cares": "nw", "moduls": 3},
	# Entre l'avinguda i el pati.
	{"n": "TorrePati", "x": [9.6, 17.4], "z": [-5.6, 3.2], "pl": 10, "fam": &"popular", "cares": "we"},
	{"n": "BlocPati", "x": [9.4, 15.6], "z": [13.6, 22.2], "pl": 6, "fam": &"popular", "cares": "we"},
]

## Baixos comercials sota el bloc del Cobertizo.
const BASEMENT := AABB(Vector3(-57.9, 0.0, -14.9), Vector3(13.5, 5.55, 35.8))
## Plaques de carrer: [text, posició, cara].
const PLATES := [
	["AVENIDA DE LA FAMA", Vector3(10.25, 2.60, 22.2), "s"], ["PLAZA DEL ARRABAL", Vector3(10.40, 2.75, 3.2), "s"],
	["CALLE DEL BARRANCO", Vector3(14.70, 2.60, 13.6), "n"], ["CALLE DE LA POSADA", Vector3(10.40, 2.75, -5.6), "n"],
]
const PLATE_WIDTH := 0.95
## Lones de l'avinguda, del mercat a la torre: [z0, z1, color de `SCRAP.CLOTHS`].
const SAILS := [[-4.9, -2.9, 1], [-2.5, -0.4, 0], [0.0, 2.0, 3]]
const SAIL_X := Vector2(-3.7, 8.42)
const SAIL_Y := Vector2(5.30, 5.75)
## Cables de la llum: [d'on, on, panxa].
const CABLES := [
	[Vector3(-28.6, 7.6, -4.2), Vector3(-33.0, 8.2, -9.0), 0.4], [Vector3(-28.6, 7.6, -4.2), Vector3(8.4, 8.8, -5.0), 1.6],
	[Vector3(26.6, 7.6, -6.6), Vector3(18.6, 8.6, -2.0), 0.5], [Vector3(26.6, 7.6, -6.6), Vector3(31.0, 8.4, -13.2), 0.4],
	[Vector3(10.4, 7.6, 35.0), Vector3(14.4, 8.4, 36.0), 0.3], [Vector3(10.4, 7.6, 35.0), Vector3(9.0, 8.2, 22.0), 0.8],
]

const SKYLINE_CFG := {
	"seed": 3102, "acabat": true,
	"hole": [-62.0, -54.0, 62.0, 48.0],
	"fields_from": 52.0,
	"landmarks": {"cathedral": Vector3(-15.6, 0.0, -158.0), "concrete": Vector3(-125.0, 0.0, -120.0)},
}

var _b
var _kit


func _init(builder) -> void:
	_b = builder
	_kit = DETAIL.new(builder, LOOKS.LOOKS)


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "BloquesDelArrabal"
	parent.add_child(root)
	await _kit.build_all(root, BLOCKS)
	await _b.respira()
	_kit.plinth(root, "BaixosPonent", BASEMENT, "e")
	await _b.respira()
	await STREET.new(_b).build(root)
	await _b.respira()
	_street_life(root)
	await _b.respira()
	KIT.merge(root)
	await _b.respira()
	# L'hort es fusiona a part: només es dibuixa quan es veu el pati.
	KIT.merge(await YARD.new(_b).build(parent))
	await _b.respira()
	await SKYLINE.build(_b, parent, SKYLINE_CFG)
	await _b.respira()


## Plaques, cables i les lones que travessen l'avinguda.
func _street_life(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "VidaDelCarrer"
	root.add_child(node)
	var mesh = DETAIL.MESH.new(node, "CablesElectrics", DETAIL.MATERIALS.pieces())
	for p: Array in PLATES:
		var normal := Vector3.BACK if p[2] == "s" else Vector3.FORWARD
		SIGNS.place(node, mesh, p[0], p[1] + normal * 0.03, Basis(Vector3.UP.cross(normal), Vector3.UP, normal), PLATE_WIDTH, 0.05)
	for c: Array in CABLES:
		SCRAP.cable(mesh, c[0], c[1], c[2])
	for s: Array in SAILS:
		var a0 := Vector3(SAIL_X.x, SAIL_Y.x, s[1])
		var a1 := Vector3(SAIL_X.x, SAIL_Y.x, s[0])
		var b0 := Vector3(SAIL_X.y, SAIL_Y.y, s[1])
		var b1 := Vector3(SAIL_X.y, SAIL_Y.y, s[0])
		SCRAP.sail(mesh, a0, a1, b0, b1, 0.55, SCRAP.CLOTHS[s[2]], int(s[2]) == 3)
		SCRAP.cable(mesh, a0, b0, 0.55)
	mesh.commit()
