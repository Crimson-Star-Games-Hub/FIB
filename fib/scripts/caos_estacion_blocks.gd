extends RefCounted
## **Edificis de La Estación 2.0**: els darreres dels blocs populars a llevant i
## ponent, el final de l'Ensanche al nord, el dipòsit d'aigua i, al sud, la tàpia,
## l'horta morta i la serra. L'aspecte de cada casa és a `caos_estacion_looks.gd`.
##
## Les fitxes són dades de `caos_facade_kit.gd`; aquí no es modela cap edifici.

const KIT := preload("res://scripts/caos_facade_kit.gd")
const DETAIL := preload("res://scripts/caos_facade_detail.gd")
const LOOKS := preload("res://scripts/caos_estacion_looks.gd")
const TOWER := preload("res://scripts/caos_concrete_tower.gd")
const TANK := preload("res://scripts/caos_estacion_tank.gd")
const STREET := preload("res://scripts/caos_estacion_street.gd")
const STONE := preload("res://scripts/caos_stonework.gd")
const SCRAP := preload("res://scripts/caos_scrap.gd")
const SIGNS := preload("res://scripts/caos_signs.gd")
const PLANTS := preload("res://scripts/caos_plants.gd")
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

## Tàpia que separa el pati de l'horta: [des de, fins a].
const YARD_WALLS := [
	[Vector3(-44.1, 0.0, 30.9), Vector3(-44.1, 0.0, 44.1)],
	[Vector3(-44.3, 0.0, 44.3), Vector3(44.3, 0.0, 44.3)],
	[Vector3(44.1, 0.0, 44.1), Vector3(44.1, 0.0, 30.9)],
]
const WALL_HEIGHT := 2.2
const WALL_THICK := 0.4
const WALL_PIER_EVERY := 4.9
const LIME := Color(0.74, 0.66, 0.52)
const BARE := Color(0.48, 0.32, 0.23)
const COPING := Color(0.50, 0.33, 0.24)

## Plaques de carrer: [text, posició, cara].
const PLATES := [
	["PLAZA DE LA ESTACIÓN", Vector3(30.6, 5.0, -33.6), "n"], ["CALLE DE LOS FERROVIARIOS", Vector3(42.2, 5.0, -23.8), "s"],
	["CALLE DE LA INDUSTRIA", Vector3(29.4, 3.4, -28.7), "w"],
]
const PLATE_WIDTH := 1.3

## La torre de l'Ensanche és a dos carrers: va amb els acabats bons.
const CONCRETE_TOWER_POS := Vector3(48.0, 0.0, -84.0)
const HAZE := Color(0.62, 0.62, 0.62)
const SKYLINE_CFG := {
	"seed": 3104, "acabat": true,
	"hole": [-62.0, -114.0, 62.0, 46.0],
	"fields_from": 46.0,
	"landmarks": {"cathedral": Vector3(-130.0, 0.0, -130.0)},
}

var _b
var _kit
var _rng := RandomNumberGenerator.new()


func _init(builder) -> void:
	_b = builder
	_kit = DETAIL.new(builder, LOOKS.LOOKS)
	_rng.seed = 4404


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "BloquesDeLaEstacion"
	parent.add_child(root)
	await _kit.build_all(root, BLOCKS)
	await _b.respira()
	TANK.build(_b, root, TANK_POS)
	await _b.respira()
	await STREET.new(_b).build(root)
	await _b.respira()
	_yard_wall(root)
	await _b.respira()
	_street_life(root)
	await _b.respira()
	KIT.merge(root)
	await _b.respira()
	var far := await SKYLINE.build(_b, parent, SKYLINE_CFG)
	TOWER.build(_b, far, CONCRETE_TOWER_POS)
	await _b.respira()
	_clear_sierra(far)
	await _b.respira()


## Al sud la serra queda a contrallum: sense ombra pròpia no hi surten taques.
func _clear_sierra(far: Node3D) -> void:
	for mi: MeshInstance3D in far.find_children("Sierra*", "MeshInstance3D", true, false):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := mi.material_override.duplicate() as ShaderMaterial
		mat.set_shader_parameter("haze", (mat.get_shader_parameter("haze") as Color).lerp(HAZE, 0.6))
		mat.set_shader_parameter("haze_high", 0.62)
		mi.material_override = mat


## Tàpia de maó arrebossada: l'arrebossat ha caigut a trossos i hi puja la buguenvíl·lea.
func _yard_wall(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "TapiaDelPati"
	root.add_child(node)
	var mesh = DETAIL.MESH.new(node, "Tapia", DETAIL.MATERIALS.pieces())
	for w: Array in YARD_WALLS:
		var a: Vector3 = w[0]
		var b: Vector3 = w[1]
		var length := a.distance_to(b)
		var dir := (b - a) / length
		var normal := dir.cross(Vector3.UP)
		var inside := -normal if normal.dot(-(a + b)) < 0.0 else normal
		var c := (a + b) * 0.5
		var spans := roundi(length / WALL_PIER_EVERY)
		for i in spans:
			var mid := c + dir * (length * ((i + 0.5) / spans - 0.5))
			var half := length / spans * 0.5
			var bare := (i * 5 + spans) % 4 == 1
			for n: Vector3 in [inside, -inside]:
				STONE.wall(mesh, STONE.frame(mid + n * WALL_THICK * 0.5, n), -half, half, -0.06, WALL_HEIGHT, &"maons" if bare else &"mitgera",
					BARE if bare else LIME.darkened(0.04 * (i % 3)), 0.1 + 0.13 * (i % 6))
		for i in spans + 1:
			var p := a + dir * clampf(length * i / spans, 0.255, length - 0.255)
			mesh.box(&"obra", p + Vector3.UP * (WALL_HEIGHT * 0.5 + 0.10), Vector3(0.48, WALL_HEIGHT + 0.30, 0.58), BARE.darkened(0.1), Basis(dir, Vector3.UP, dir.cross(Vector3.UP)))
			mesh.box(&"obra", p + Vector3.UP * (WALL_HEIGHT + 0.30), Vector3(0.60, 0.12, 0.70), COPING, Basis(dir, Vector3.UP, dir.cross(Vector3.UP)))
		mesh.box(&"obra", c + Vector3.UP * (WALL_HEIGHT + 0.05), Vector3(length - 0.06, 0.15, WALL_THICK + 0.14), COPING, Basis(dir, Vector3.UP, dir.cross(Vector3.UP)))
		var size := Vector3(absf(dir.x) * length + absf(dir.z) * WALL_THICK, WALL_HEIGHT, absf(dir.z) * length + absf(dir.x) * WALL_THICK)
		_b.add_collision_box(node, size, c + Vector3.UP * WALL_HEIGHT * 0.5, 0.0, "ColisioTapia")
	for x: Array in [[-7.5, -2.0], [9.0, 13.0], [39.0, 43.0]]:
		PLANTS.bougainvillea(mesh, Vector3(x[0], 2.4, 44.06), Vector3(x[1], 2.4, 44.06), Vector3.FORWARD, 1.7, _rng)
	mesh.commit()


func _street_life(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "VidaDelCarrer"
	root.add_child(node)
	var mesh = DETAIL.MESH.new(node, "CablesElectrics", DETAIL.MATERIALS.pieces())
	for p: Array in PLATES:
		var normal: Vector3 = {"n": Vector3.FORWARD, "s": Vector3.BACK, "e": Vector3.RIGHT, "w": Vector3.LEFT}[p[2]]
		SIGNS.place(node, mesh, p[0], p[1] + normal * 0.03, Basis(Vector3.UP.cross(normal), Vector3.UP, normal), PLATE_WIDTH, 0.05)
	SCRAP.cable(mesh, Vector3(26.2, 8.2, -27.0), Vector3(29.3, 8.6, -27.6), 0.25)
	SCRAP.cable(mesh, Vector3(-26.1, 8.2, -25.0), Vector3(-32.4, 12.6, -28.0), 0.5)
	mesh.commit()
