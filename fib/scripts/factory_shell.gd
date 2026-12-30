class_name FactoryShell
extends FactoryBuilder
## Arquitectura de les tres fàbriques bessones d'El Raso: nau de maó pintat i
## formigó amb coberta de dents de serra vidriades, encavallades d'acer,
## finestrals alts, sala de serveis i moll. L'aspecte són els models
## `FB_Plant*` (`pilot_factory_inside.py`) amb els acabats de `FactoryFinishes`;
## aquí hi ha les col·lisions, els paviments i els rètols.

const ASSETS := preload("res://scripts/factory_assets.gd")

const X_HALF := FactoryLayout.X_HALF
const Z_HALF := FactoryLayout.Z_HALF
const FLOOR_H := FactoryLayout.FLOOR_H
const WALL_T := FactoryLayout.WALL_T
const SERVICE_Z := FactoryLayout.SERVICE_Z
const ENTRANCE_X := FactoryLayout.ENTRANCE_X
const DOOR_W := FactoryLayout.DOOR_W
const DOOR_H := FactoryLayout.DOOR_H
const DOCK_W := FactoryLayout.DOCK_W
const DOCK_H := FactoryLayout.DOCK_H
const INNER_DOOR_W := FactoryLayout.INNER_DOOR_W
const INNER_DOOR_H := FactoryLayout.INNER_DOOR_H
const OFFICE_X := FactoryLayout.OFFICE_X
const VESTIDOR_X := FactoryLayout.VESTIDOR_X
const TECH_X := FactoryLayout.TECH_X
const OFFICE_DOOR_X := FactoryLayout.OFFICE_DOOR_X
const VESTIDOR_DOOR_X := FactoryLayout.VESTIDOR_DOOR_X
const TECH_DOOR_X := FactoryLayout.TECH_DOOR_X

const SERVICE_H := 3.6
const DOOR_SIGN_Y := 3.12
## Pendent de cada dent de la coberta (5 dents de 6 m).
const ROOF_ANGLE_DEG := 18.0
const ROOF_BAY := 6.0
## Cota dels paviments sobre la col·lisió del terra.
const FLOOR_TOP := 0.004
## Alçada del gruix que fa ombra: queda per sota dels finestrals.
const SHADOW_H := 6.4

var theme: String = "conserves"


func _init(root: Node3D = null, theme_name: String = "conserves") -> void:
	super._init(root)
	theme = theme_name


## Peça de l'edifici amb els acabats de la fàbrica. No és un moble: les
## auditories l'han de tractar com l'estructura.
func _model(file: String, parent: Node3D) -> void:
	var node := ASSETS.spawn(parent, file, Vector3.ZERO)
	if node == null:
		return
	node.remove_meta(&"fib_asset")
	node.set_meta(&"fib_envelope", true)
	CasaRasoFinishes.apply(node, FactoryFinishes.materials(theme))


func build_floor() -> void:
	var root := _node(scene_root, "Terra")
	solid(Vector3(X_HALF * 2.0, 0.4, Z_HALF * 2.0), Vector3(0.0, -0.2, 0.0), root)
	var inner := WALL_T * 0.5
	var hall := FactoryFinishes.hall_floor(theme)
	var z0 := SERVICE_Z - inner
	CasaRasoFinishes.pave(root, -X_HALF, X_HALF, z0, Z_HALF, FLOOR_TOP, hall)
	for span in [Vector2(VESTIDOR_X, TECH_X), Vector2(TECH_X, X_HALF)]:
		CasaRasoFinishes.pave(root, span.x, span.y, -Z_HALF, z0, FLOOR_TOP, hall)
	CasaRasoFinishes.pave(root, -X_HALF, OFFICE_X, -Z_HALF, z0, FLOOR_TOP, FactoryFinishes.room_floor(theme, false))
	CasaRasoFinishes.pave(root, OFFICE_X, VESTIDOR_X, -Z_HALF, z0, FLOOR_TOP, FactoryFinishes.room_floor(theme, true))


func build_outer_walls() -> void:
	var root := _node(scene_root, "MursExteriors")
	var cy := FLOOR_H * 0.5
	for sx in [-1.0, 1.0]:
		solid(Vector3(WALL_T, FLOOR_H, Z_HALF * 2.0), Vector3(sx * X_HALF, cy, 0.0), root)
	solid(Vector3(X_HALF * 2.0 - WALL_T, FLOOR_H, WALL_T), Vector3(0.0, cy, Z_HALF), root)
	_wall_x(root, -Z_HALF, [Vector3(ENTRANCE_X, DOOR_W, DOOR_H), Vector3(0.0, DOCK_W, DOCK_H)])
	# Persiana metàl·lica tancada del moll
	solid(Vector3(DOCK_W, DOCK_H, 0.18), Vector3(0.0, DOCK_H * 0.5, -Z_HALF + 0.16), root)
	# Les finestres altes (high_window) formen part de la nau
	_model("FB_PlantHall", root)
	_shadow_walls(root)


## Gruix invisible darrere dels murs: el model només té la cara de dins i el
## sol s'hi colaria per les juntes.
func _shadow_walls(parent: Node3D) -> void:
	for side in [-1.0, 1.0]:
		for spec in [[Vector3(WALL_T, SHADOW_H, Z_HALF * 2.0 + 1.0), Vector3(side * (X_HALF + 0.02), 0.0, 0.0)],
				[Vector3(X_HALF * 2.0 + 1.0, SHADOW_H, WALL_T), Vector3(0.0, 0.0, side * (Z_HALF + 0.02))]]:
			if side < 0.0 and absf((spec[1] as Vector3).z) > 1.0:
				continue
			_shadow_box(parent, spec[0], (spec[1] as Vector3) + Vector3.UP * (SHADOW_H * 0.5 - 0.5))


func _shadow_box(parent: Node3D, size: Vector3, pos: Vector3) -> void:
	var mi := MeshInstance3D.new()
	mi.name = "Ombra"
	mi.mesh = MeshFactory.box(size)
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	mi.set_meta(StaticBatcher.DYNAMIC_META, true)
	parent.add_child(mi)


func build_service_walls() -> void:
	var root := _node(scene_root, "Serveis")
	_wall_x(root, SERVICE_Z, [Vector3(OFFICE_DOOR_X, INNER_DOOR_W, INNER_DOOR_H), Vector3(VESTIDOR_DOOR_X, INNER_DOOR_W, INNER_DOOR_H),
		Vector3(0.0, DOCK_W, DOCK_H), Vector3(TECH_DOOR_X, INNER_DOOR_W, INNER_DOOR_H)])
	var depth := Z_HALF + SERVICE_Z - WALL_T
	for x in [OFFICE_X, VESTIDOR_X, TECH_X]:
		solid(Vector3(WALL_T, FLOOR_H, depth), Vector3(x, FLOOR_H * 0.5, (SERVICE_Z - Z_HALF) * 0.5), root)
	_model("FB_PlantRooms", root)
	_shadow_slabs(root)


## El mateix damunt dels forjats de l'oficina i de la sala tècnica.
func _shadow_slabs(parent: Node3D) -> void:
	for span in [Vector2(-X_HALF, VESTIDOR_X), Vector2(TECH_X, X_HALF)]:
		_shadow_box(parent, Vector3(span.y - span.x, 0.35, Z_HALF + SERVICE_Z + WALL_T), Vector3((span.x + span.y) * 0.5, SERVICE_H + 0.25, (SERVICE_Z - Z_HALF) * 0.5))


## Paret al llarg de X amb obertures (centre X, amplada, alçada) i llindes.
func _wall_x(parent: Node3D, z: float, openings: Array) -> void:
	var lo := -FactoryLayout.INNER_X
	for o: Vector3 in openings:
		_wall_piece(parent, z, lo, o.x - o.y * 0.5, 0.0)
		_wall_piece(parent, z, o.x - o.y * 0.5, o.x + o.y * 0.5, o.z)
		lo = o.x + o.y * 0.5
	_wall_piece(parent, z, lo, FactoryLayout.INNER_X, 0.0)


func _wall_piece(parent: Node3D, z: float, x0: float, x1: float, y0: float) -> void:
	if x1 - x0 > 0.01:
		solid(Vector3(x1 - x0, FLOOR_H - y0, WALL_T), Vector3((x0 + x1) * 0.5, (FLOOR_H + y0) * 0.5, z), parent)


## Forjats dels serveis: el moll queda obert fins a la coberta.
func build_service_ceilings() -> void:
	var root := _node(scene_root, "SostresServeis")
	for span in [Vector2(-X_HALF, VESTIDOR_X), Vector2(TECH_X, X_HALF)]:
		solid(Vector3(span.y - span.x, 0.4, Z_HALF + SERVICE_Z), Vector3((span.x + span.y) * 0.5, SERVICE_H + 0.25, (SERVICE_Z - Z_HALF) * 0.5), root)


## Coberta de dents de serra vidriades a llevant. La quarta dent dels tèxtils
## és esfondrada i s'hi veu el cel.
func build_roof() -> void:
	var root := _node(scene_root, "Coberta")
	var slope := deg_to_rad(ROOF_ANGLE_DEG)
	for i in range(int(X_HALF * 2.0 / ROOF_BAY)):
		if theme == "textiles" and i == 3:
			continue
		solid(Vector3(ROOF_BAY / cos(slope), 0.12, Z_HALF * 2.0),
			Vector3(-X_HALF + ROOF_BAY * (float(i) + 0.5), FLOOR_H + ROOF_BAY * 0.5 * tan(slope) + 0.12, 0.0), root, Vector3(0.0, 0.0, slope))
	_model("FB_PlantRoof", root)
	_model("FB_PlantBayRuin" if theme == "textiles" else "FB_PlantBay", root)


## Rètols de placa d'acer.
func build_signs() -> void:
	var root := _node(scene_root, "Retols")
	var details := _node(scene_root, "DetallsParets")
	sign_plate(String(FactoryLayout.THEMES[theme]["title"]), Vector3(0.0, 5.95, Z_HALF - WALL_T * 0.5 - 0.01), PI, 42, root)
	sign_plate("MUELLE DE CARGA", Vector3(0.0, 6.93, -Z_HALF + WALL_T * 0.5 + 0.01), 0.0, 22, details, Color(0.88, 0.80, 0.62))
	for spec in [["OFICINA", OFFICE_DOOR_X], ["VESTUARIO", VESTIDOR_DOOR_X]]:
		sign_plate(String(spec[0]), Vector3(float(spec[1]), DOOR_SIGN_Y, SERVICE_Z + WALL_T * 0.5 + 0.01), 0.0, 20, details)


func _node(parent: Node3D, node_name: String) -> Node3D:
	var node := Node3D.new()
	node.name = node_name
	parent.add_child(node)
	return node
