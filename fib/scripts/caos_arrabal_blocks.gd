extends RefCounted
## **Edificis d'El Arrabal 2.0**: els blocs brutalistes que tanquen el barri per
## les quatre bandes. El Cobertizo i la Posada queden als baixos de dos blocs, i
## les Barracas al pati que hi ha entremig. Fase 1: volums grisos.
##
## Les fitxes són dades de `caos_facade_kit.gd`; aquí no es modela cap edifici.

const KIT := preload("res://scripts/caos_facade_kit.gd")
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

## Baixos massissos darrere el Cobertizo i la Posada: [mida, centre].
const BASES := [
	[Vector3(13.6, 5.7, 35.8), Vector3(-51.1, 2.85, 3.0)],
	[Vector3(12.4, 5.6, 7.8), Vector3(16.0, 2.8, -30.5)],
]

## Palmeres de l'Avenida de la Fama: [x, z].
const PALMS := [
	[-6.8, 28.0], [-6.8, 34.0], [-6.8, 39.6], [6.9, 22.6], [6.9, 33.6], [6.9, 39.6],
	[-5.4, -12.0], [-5.4, -20.0], [-5.4, -28.0], [5.6, -14.0], [5.6, -21.0], [5.6, -28.0],
]

const SKYLINE_CFG := {
	"seed": 3102,
	"hole": [-62.0, -54.0, 62.0, 48.0],
	"fields_from": 52.0,
	"landmarks": {"cathedral": Vector3(-15.6, 0.0, -158.0), "concrete": Vector3(-125.0, 0.0, -120.0)},
}

var _b
var _kit


func _init(builder) -> void:
	_b = builder
	_kit = KIT.new(builder)


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "BloquesDelArrabal"
	parent.add_child(root)
	_kit.build_all(root, BLOCKS)
	for spec: Array in BASES:
		_kit.block(root, spec[0], spec[1], 0.38)
	for spec: Array in PALMS:
		_kit.palm(root, float(spec[0]), float(spec[1]))
	KIT.merge(root)
	SKYLINE.build(_b, parent, SKYLINE_CFG)
