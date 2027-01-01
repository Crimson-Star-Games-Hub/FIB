extends RefCounted
## **Edificis d'El Ensanche 2.0**: l'avinguda de façanes contínues, els blocs
## populars del sud, l'única obra aturada, la torre de formigó i **La Colonia**,
## La Colonia i el casino en ruïnes. Fase 2: acabats definitius.
##
## Les fitxes només diuen mides; l'aspecte és a `caos_ensanche_looks.gd`, el
## carrer a `caos_ensanche_street.gd` i el jardí a `caos_colonia.gd`.

const KIT := preload("res://scripts/caos_facade_kit.gd")
const DETAIL := preload("res://scripts/caos_facade_detail.gd")
const LOOKS := preload("res://scripts/caos_ensanche_looks.gd")
const TOWER := preload("res://scripts/caos_concrete_tower.gd")
const COLONIA := preload("res://scripts/caos_colonia.gd")
const STREET := preload("res://scripts/caos_ensanche_street.gd")
const TRAM := preload("res://scripts/caos_tram.gd")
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
	{"n": "LlevantEst", "x": [41.0, 60.0], "z": [-48.0, -7.4], "pl": 9, "fam": &"popular", "cares": "w"},
	{"n": "LlevantNord", "x": [16.0, 41.0], "z": [-50.0, -35.2], "pl": 8, "fam": &"avinguda", "cares": "s"},
	{"n": "FonsCasino", "x": [-14.0, 16.0], "z": [-64.0, -48.0], "pl": 10, "fam": &"avinguda", "cares": "s", "fons": true},
	# L'antic Casino, al nord de la plaça: va cremar i mitja façana és a terra.
	{"n": "CasinoEnRuines", "x": [-14.0, 14.0], "z": [-42.0, -28.0], "pl": 5, "fam": &"deco", "cares": "s"},
	# La Colonia: edificis baixos, simètrics i esglaonats, i un de sol a llevant.
	{"n": "ColoniaPonent", "x": [-60.0, -42.0], "z": [-34.4, -21.2], "pl": 4, "fam": &"deco", "cares": "e"},
	{"n": "ColoniaNordA", "x": [-42.0, -28.6], "z": [-48.0, -34.2], "pl": 6, "fam": &"deco", "cares": "s"},
	{"n": "ColoniaNordB", "x": [-28.0, -14.6], "z": [-48.0, -34.0], "pl": 5, "fam": &"deco", "cares": "s"},
	{"n": "ColoniaLlevant", "x": [15.2, 22.8], "z": [-35.0, -17.6], "pl": 5, "fam": &"deco", "cares": "se"},
]

const CONCRETE_TOWER_POS := Vector3(48.0, 0.0, 1.0)
const SKYLINE_CFG := {
	"seed": 3101, "acabat": true,
	"hole": [-62.0, -66.0, 62.0, 54.0],
	"landmarks": {"cathedral": Vector3(-150.0, 0.0, -24.0)},
}

## Tramvia encallat a la via sud de l'avinguda.
const TRAM_POS := Vector3(-26.5, 0.0, 3.2)

var _b
var _kit


func _init(builder) -> void:
	_b = builder
	_kit = DETAIL.new(builder, LOOKS.LOOKS)


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "BloquesDelEnsanche"
	parent.add_child(root)
	await _kit.build_all(root, BLOCKS)
	await _b.respira()
	TOWER.build(_b, root, CONCRETE_TOWER_POS)
	await _b.respira()
	await COLONIA.new(_b).build(root)
	await _b.respira()
	await STREET.new(_b).build(root)
	await _b.respira()
	_build_tram(root)
	await _b.respira()
	KIT.merge(root)
	await _b.respira()
	await SKYLINE.build(_b, parent, SKYLINE_CFG)
	await _b.respira()


func _build_tram(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "TranviaVarado"
	root.add_child(node)
	var mesh = DETAIL.MESH.new(node, "Tramvia", DETAIL.MATERIALS.pieces())
	TRAM.build(node, mesh, TRAM_POS)
	mesh.commit()
	var size := Vector3(TRAM.LENGTH, TRAM.HEIGHT, TRAM.WIDTH)
	_b.add_collision_box(node, size, TRAM_POS + Vector3.UP * (size.y * 0.5 + 0.05), 0.0, "ColisioTramvia")
