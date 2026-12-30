class_name RasoHouses
extends RefCounted
## Cases d'El Raso: quin model toca a cada solar, el seu color, les col·lisions,
## les finestres que s'encenen, el fum i la porta.
##
## Els models són a `raso_brutalist_source/pilot_houses.py`, amb la façana a
## local z = +5 i la porta a x = 0, dins d'un nínxol. `LAYOUTS` descriu els seus
## volums: si un model canvia, s'ha de canviar també aquí. La versió `M` de cada
## tipus és el mateix model emmirallat i les mides es giren soles.

const RASO_ASSETS := preload("res://scripts/raso_assets.gd")
const PILOT := preload("res://scripts/raso_pilot_zone.gd")
const HOUSE_DOOR_SCRIPT := preload("res://scripts/house_door.gd")

const FRONT_Z := 5.0
## Nínxol de la porta: mitja amplada, fondària i alçada lliure.
const NICHE_HALF_W := 0.81
const NICHE_DEPTH := 0.42
const NICHE_H := 2.46
const DOOR_SIZE := Vector2(1.5, 2.4)
const DOOR_POS := Vector3(0.0, 1.25, 4.80)
## La llum d'una finestra encesa va just davant del vidre.
const GLOW_INSET := 0.224

## Per cada tipus:
## - `blocks`: caixes [x0, x1, z0, z1, alçada]; la primera porta el nínxol.
## - `windows`: finestres que s'encenen [x, y, amplada, alçada, pla de la paret].
## - `smoke`: boca de la xemeneia.
const LAYOUTS := {
	&"CasaBalco": {
		"floors": 2, "smoke": Vector3(-3.7, 8.8, -1.7),
		"blocks": [[-5.0, 1.6, -5.0, 5.0, 6.3], [1.6, 5.0, -4.6, 2.7, 4.0],
			[1.62, 4.98, 4.62, 4.85, 1.12], [4.74, 4.97, 2.7, 4.85, 1.12]],
		"windows": [[-2.95, 1.55, 1.0, 1.25, 5.0], [-1.75, 4.62, 1.05, 2.2, 5.0],
			[3.35, 1.5, 1.25, 1.2, 2.7]],
	},
	&"CasaParra": {
		"floors": 1, "smoke": Vector3(5.1, 6.2, 1.0),
		"blocks": [[-5.0, 5.0, -4.7, 5.0, 3.0], [4.9, 5.42, 0.1, 1.9, 4.9],
			[-4.63, -4.47, 6.37, 6.53, 2.5], [-2.83, -2.67, 6.37, 6.53, 2.5],
			[-1.23, -1.07, 6.37, 6.53, 2.5], [-3.85, -2.15, 5.24, 5.6, 0.49]],
		"windows": [[-3.0, 1.5, 1.15, 1.25, 5.0], [2.95, 1.5, 1.15, 1.25, 5.0]],
	},
	&"CasaPorxo": {
		"floors": 2, "smoke": Vector3(-3.7, 8.1, -2.4),
		"blocks": [[-5.0, 1.0, -5.0, 5.0, 5.6], [1.0, 5.0, -5.0, 1.9, 4.3],
			[1.0, 1.32, 4.26, 4.62, 3.0], [2.78, 3.19, 4.26, 4.62, 3.0],
			[4.64, 5.0, 3.8, 4.62, 3.0], [4.64, 5.0, 1.9, 2.3, 3.0]],
		"windows": [[-3.15, 1.55, 1.15, 1.3, 5.0], [-2.0, 4.45, 1.15, 1.45, 5.0],
			[3.4, 1.5, 1.2, 1.25, 1.9]],
	},
	&"CasaPati": {
		"floors": 1, "smoke": Vector3(-3.9, 5.3, -3.7),
		"blocks": [[-1.4, 5.0, -0.6, 5.0, 3.1], [0.5, 5.0, -5.0, -0.55, 5.9],
			[-5.0, 0.5, -5.0, 0.9, 3.7], [-4.98, -1.4, 4.66, 4.92, 2.15],
			[-4.98, -4.72, 0.9, 4.92, 2.1]],
		"windows": [[2.75, 1.5, 1.2, 1.25, 5.0], [1.75, 4.75, 0.95, 1.1, -0.55],
			[3.75, 4.75, 0.95, 1.1, -0.55]],
	},
	&"CasaRuinaBaixa": {
		"floors": 1, "smoke": Vector3.ZERO, "windows": [],
		"blocks": [[-5.0, 1.35, -5.0, 5.0, 3.1], [1.35, 5.0, -5.0, 5.0, 2.0]],
	},
	&"CasaRuinaAlta": {
		"floors": 2, "smoke": Vector3.ZERO, "windows": [],
		"blocks": [[-5.0, 0.9, -5.0, 5.0, 6.1], [0.9, 5.0, -5.0, 5.0, 3.7]],
	},
}

const WHITE := "MAT_TownWallWhite"
const CREAM := "MAT_TownWallCream"
const OCHRE := "MAT_TownWallOchre"
const ROSE := "MAT_TownWallRose"
## [posició, orientació (graus), tipus, emmirallada, paret, fusteria, propietari, qui hi viu].
## Les cases amb propietari tenen interior (`house_registry.gd`); les altres, la
## porta clavada amb taulons.
const PLOTS: Array = [
	# Barri oest, façana al carrer (est)
	[Vector3(-44, 0, -24), 90.0, &"CasaBalco", false, WHITE, "Green", &"", &"generic:oest_nord"],
	[Vector3(-44, 0, -12), 90.0, &"CasaRuinaBaixa", false, OCHRE, "Brown", &"roque", &""],
	[Vector3(-44, 0, 0), 90.0, &"CasaPorxo", false, CREAM, "Blue", &"remedios", &"remedios"],
	[Vector3(-44, 0, 12), 90.0, &"CasaPati", false, WHITE, "Red", &"gabriel", &"gabriel"],
	[Vector3(-44, 0, 24), 90.0, &"CasaRuinaAlta", false, ROSE, "Green", &"", &""],
	[Vector3(-44, 0, 36), 90.0, &"CasaParra", false, OCHRE, "Blue", &"", &"generic:oest_sud"],
	# Barri sud, davant del Carrer Major
	[Vector3(-42, 0, 57), 180.0, &"CasaParra", false, ROSE, "Cream", &"", &"generic:sud_lluny"],
	[Vector3(-30, 0, 57), 180.0, &"CasaPorxo", true, OCHRE, "Green", &"", &"generic:sud_oest"],
	[Vector3(-18, 0, 57), 180.0, &"CasaParra", true, WHITE, "Blue", &"pilar", &"pilar"],
	[Vector3(18, 0, 57), 180.0, &"CasaRuinaAlta", true, CREAM, "Red", &"tono", &""],
	[Vector3(30, 0, 57), 180.0, &"CasaPati", true, ROSE, "Brown", &"", &"generic:sud_est"],
	# Barri est, al sud del mercat
	[Vector3(44, 0, 56), -90.0, &"CasaBalco", true, OCHRE, "Brown", &"joaquin", &"joaquin"],
	[Vector3(44, 0, 68), -90.0, &"CasaRuinaAlta", false, WHITE, "Blue", &"", &""],
	# Aïllades a prop de l'hospital. La de l'oest deixa net el vial (x = -70).
	[Vector3(-54, 0, -44), 90.0, &"CasaRuinaBaixa", true, CREAM, "Green", &"", &""],
	[Vector3(42, 0, -52), -90.0, &"CasaBalco", false, CREAM, "Red", &"", &"generic:aillada_est"],
]

var _w


func _init(world) -> void:
	_w = world


func build(parent: Node3D) -> void:
	for plot in PLOTS:
		_build_house(plot, parent)


## Nom del GLB d'un solar.
static func asset_for(kind: StringName, mirrored: bool) -> String:
	return "RB_" + String(kind) + ("M" if mirrored else "")


## Volums d'un tipus ja girats si és la versió emmirallada, amb la caixa de la
## porta partida perquè el nínxol quedi lliure: [centre, mida].
static func collision_boxes(kind: StringName, mirrored: bool) -> Array:
	var out: Array = []
	var blocks: Array = LAYOUTS[kind]["blocks"]
	for i in range(blocks.size()):
		var b: Array = blocks[i]
		if i > 0:
			_push_box(out, b[0], b[1], b[2], b[3], 0.0, b[4], mirrored)
			continue
		var back := FRONT_Z - NICHE_DEPTH
		_push_box(out, b[0], b[1], b[2], back, 0.0, b[4], mirrored)
		_push_box(out, b[0], -NICHE_HALF_W, back, b[3], 0.0, b[4], mirrored)
		_push_box(out, NICHE_HALF_W, b[1], back, b[3], 0.0, b[4], mirrored)
		_push_box(out, -NICHE_HALF_W, NICHE_HALF_W, back, b[3], NICHE_H, b[4], mirrored)
	return out


static func _push_box(out: Array, x0: float, x1: float, z0: float, z1: float,
		y0: float, y1: float, mirrored: bool) -> void:
	var cx := (x0 + x1) * 0.5 * (-1.0 if mirrored else 1.0)
	out.append([Vector3(cx, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(x1 - x0, y1 - y0, z1 - z0)])


## Finestres i fum en el format de `RasoDailyLife.register_house`.
static func daily_layout(kind: StringName, mirrored: bool) -> Dictionary:
	var side := -1.0 if mirrored else 1.0
	var windows: Array = []
	for w in LAYOUTS[kind]["windows"]:
		windows.append([float(w[0]) * side, w[1], w[2], w[3], float(w[4]) - GLOW_INSET])
	var smoke: Vector3 = LAYOUTS[kind]["smoke"]
	return {"windows": windows, "smoke": Vector3(smoke.x * side, smoke.y, smoke.z)}


func _build_house(plot: Array, parent: Node3D) -> void:
	var center: Vector3 = plot[0]
	var yaw := deg_to_rad(float(plot[1]))
	var kind: StringName = plot[2]
	var mirrored: bool = plot[3]
	var floors: int = LAYOUTS[kind]["floors"]
	var joinery := RasoMaterialLibrary.get_material("MAT_Joinery" + String(plot[5]))
	var house_id: StringName = plot[6]
	var resident: StringName = plot[7]
	var house := Node3D.new()
	house.position = center
	house.rotation.y = yaw
	house.set_meta("floors", floors)
	house.set_meta("house_kind", kind)
	parent.add_child(house)
	var model := RASO_ASSETS.spawn(house, asset_for(kind, mirrored), Vector3.ZERO)
	PILOT.paint_walls(model, String(plot[4]))
	PILOT.paint_joinery(model, joinery)
	for box in collision_boxes(kind, mirrored):
		_w._collision_box(box[1], box[0], house)
	if house_id != &"":
		_owned_door(house, house_id, joinery)
	else:
		_sealed_door(house, joinery)
	if resident != &"" and _w._daily_life != null:
		_w._daily_life.register_house(center, yaw, floors, resident, daily_layout(kind, mirrored))


## Porta funcional d'una casa propietat d'un veí. Carrega l'interior
## reutilitzable de `scenes/casa_raso.tscn`. No posa cap rètol a la façana: les
## cases dels veïns es reconeixen per la porta i pel diàleg.
func _owned_door(house: Node3D, house_id: StringName, joinery: Material) -> void:
	var spec := HouseRegistry.get_house(house_id)
	var door := HOUSE_DOOR_SCRIPT.new()
	door.name = "PortaCasa"
	door.house_id = house_id
	door.owner_name = String(spec.get("owner", ""))
	door.width = DOOR_SIZE.x
	door.height = DOOR_SIZE.y
	door.position = DOOR_POS
	door.door_style = &"raso_panelled"
	door.panel_material = joinery
	door.scene_path = SceneTransitions.scene_path("casa_raso")
	door.transition_title = String(spec.get("title", "CASA DE EL RASO"))
	door.arrival_id = &"casa_raso"
	door.prompt_text = String(spec.get("prompt", "Entrar a la casa [E]"))
	house.add_child(door)


## Porta clavada amb taulons de les cases sense interior: es veu que no s'hi pot
## entrar, sense prompt ni missatge.
func _sealed_door(house: Node3D, joinery: Material) -> void:
	var root := Node3D.new()
	root.name = "PortaTapiada"
	house.add_child(root)
	PILOT.paint_door(RASO_ASSETS.spawn(root, "door_plank", DOOR_POS), joinery)
	RASO_ASSETS.spawn(root, "door_boards", Vector3(0.0, 0.0, FRONT_Z))
	_w._collision_box(Vector3(NICHE_HALF_W * 2.0, NICHE_H, 0.3), Vector3(0.0, NICHE_H * 0.5, 4.86), root)
