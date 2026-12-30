extends RefCounted
## **Edificis de La Estación 2.0**: els darreres dels blocs populars a llevant i
## ponent, el final de l'Ensanche al nord, el dipòsit d'aigua i, al sud, l'horta
## morta i la serra. Fase 1: volums grisos.
##
## Les fitxes són dades de `caos_facade_kit.gd`; aquí no es modela cap edifici.

const KIT := preload("res://scripts/caos_facade_kit.gd")
const LANDMARKS := preload("res://scripts/caos_landmarks.gd")
const SKYLINE := preload("res://scripts/caos_skyline.gd")

const BLOCKS: Array = [
	{"n": "DarreresPonent", "x": [-60.0, -44.0], "z": [-44.0, 31.0], "pl": 8, "fam": &"popular", "cares": "e", "moduls": 5},
	{"n": "DarreresLlevant", "x": [44.0, 60.0], "z": [-44.0, 31.0], "pl": 10, "fam": &"popular", "cares": "w", "moduls": 5},
	{"n": "EnsancheOest", "x": [-60.0, -9.0], "z": [-62.0, -44.4], "pl": 8, "fam": &"popular", "cares": "s", "moduls": 4},
	{"n": "EnsancheEst", "x": [9.0, 60.0], "z": [-62.0, -44.4], "pl": 10, "fam": &"popular", "cares": "s", "moduls": 4},
	{"n": "EnsancheFons", "x": [-16.0, 16.0], "z": [-112.0, -98.0], "pl": 9, "fam": &"avinguda", "cares": "s", "fons": true},
	{"n": "OficinasEstacion", "x": [29.4, 43.4], "z": [-33.6, -23.8], "pl": 3, "fam": &"historic", "cares": "ns"},
]

const TANK_POS := Vector3(-36.0, 0.0, -28.6)
const TANK_FOOT := 3.0

## Tàpia baixa que separa el pati de l'horta: [mida, centre].
const YARD_WALLS := [
	[Vector3(0.4, 2.2, 13.4), Vector3(-44.1, 1.1, 37.6)],
	[Vector3(0.4, 2.2, 13.4), Vector3(44.1, 1.1, 37.6)],
	[Vector3(88.6, 2.25, 0.4), Vector3(0.0, 1.125, 44.3)],
]

const SKYLINE_CFG := {
	"seed": 3104,
	"hole": [-62.0, -114.0, 62.0, 46.0],
	"fields_from": 46.0,
	"landmarks": {"concrete": Vector3(48.0, 0.0, -84.0), "cathedral": Vector3(-130.0, 0.0, -130.0)},
}

var _b
var _kit


func _init(builder) -> void:
	_b = builder
	_kit = KIT.new(builder)


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "BloquesDeLaEstacion"
	parent.add_child(root)
	_kit.build_all(root, BLOCKS)
	LANDMARKS.water_tank(_b, root, TANK_POS)
	_b.add_cylinder_collision(root, TANK_POS, TANK_FOOT, 6.0, "ColisioDiposit")
	for spec: Array in YARD_WALLS:
		_kit.block(root, spec[0], spec[1], 0.42)
	KIT.merge(root)
	SKYLINE.build(_b, parent, SKYLINE_CFG)
