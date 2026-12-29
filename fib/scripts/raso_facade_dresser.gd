class_name RasoFacadeDresser
extends RefCounted
## Gruix i serveis de les cases que donen a la zona pilot (`RasoPilotZone`):
## marcs de finestra amb fondària, persianes encallades, baixants, aparells
## d'aire i els cables que van dels pals a les façanes.
##
## Mides en coordenades de la casa (peces RB_HouseBlock1F / 2F): el totxo dels
## costats és a X ±4,75, el vidre hi surt fins a ±4,94 i els forjats, a ±5,075.

const RASO_ASSETS := preload("res://scripts/raso_assets.gd")
const TERRAIN_SCRIPT := preload("res://scripts/raso_terrain.gd")

const WALL_X := 4.75
const GLASS_X := 4.945
const FRAME_X := 5.03
const COLUMN_X := 5.06
const FRAME_W := 0.15
const WINDOW_ZS: Array = [-2.2, 2.2]
const WINDOW_SIZE := Vector2(1.15, 1.40)
const WINDOW_Y := 1.85
const FLOOR_H := 3.65
const SHUTTER_WIDTH := 1.04
const SHUTTER_HEIGHT := 1.07
const PIPE_TOP := 3.22
const PIPE_Z := -4.78
const AIRCON_Y := 2.75

## Cables: gruix, fletxa per metre de llum i trams.
const CABLE_RADIUS := 0.014
const CABLE_SAG := 0.022
const CABLE_STEPS := 14
const POLE_X := 10.5
const POLE_WIRE_Y := 6.55
const POLE_ZS: Array = [-20.0, 12.0, 46.0, 65.0]
const WIRE_OFFSETS: Array = [-0.9, 0.0, 0.9]
## Escomeses: [pal (Z), punt de la façana].
const SERVICE_DROPS: Array = [
	[46.0, Vector3(13.4, 3.5, 51.9)],
	[46.0, Vector3(-13.4, 3.5, 51.9)],
	[65.0, Vector3(13.4, 3.5, 62.1)],
]

var _w


func _init(world) -> void:
	_w = world


## Cases que es veuen des de la plaça o el carrer.
static func covers(center: Vector3) -> bool:
	var street := absf(center.z - 57.0) < 0.5 and absf(center.x) < 31.0
	var plaza := absf(center.x + 44.0) < 0.5 and center.z > -30.0 and center.z < 22.0
	return street or plaza


func dress_house(house: Node3D, floors: int, ruined: bool) -> void:
	var root := Node3D.new()
	root.name = "DetallsFacana"
	house.add_child(root)
	var seed_i := absi(int(house.position.x) * 3 + int(house.position.z) * 5)
	for side in [-1.0, 1.0]:
		for floor_i in range(floors):
			for k in range(WINDOW_ZS.size()):
				var center := Vector3(0.0, WINDOW_Y + FLOOR_H * float(floor_i), float(WINDOW_ZS[k]))
				_frame(root, side, center)
				var pick := (seed_i + floor_i * 3 + k * 2 + (5 if side > 0.0 else 0)) % 5
				if pick < 3 and not (ruined and pick == 0):
					_shutter(root, side, center, 1.0 if pick == 0 else 0.62)
		_downpipe(root, side, floors)
		if (seed_i + (1 if side > 0.0 else 0)) % 2 == 0:
			RASO_ASSETS.spawn(root, "facade_aircon", Vector3(side * WALL_X, AIRCON_Y, 0.0), side * 90.0)


## Marc de formigó al voltant del vidre: el vidre queda enfonsat 8 cm.
func _frame(parent: Node3D, side: float, center: Vector3) -> void:
	var depth := FRAME_X - WALL_X + 0.02
	var x := side * (FRAME_X - depth * 0.5)
	var mat: Material = _w._mat("brut_concrete")
	var half := WINDOW_SIZE * 0.5
	for s in [-1.0, 1.0]:
		_box(parent, Vector3(depth, WINDOW_SIZE.y + 0.10, FRAME_W),
			Vector3(x, center.y - 0.03, center.z + s * (half.x + FRAME_W * 0.5 - 0.01)), mat)
	_box(parent, Vector3(depth + 0.03, 0.17, WINDOW_SIZE.x + FRAME_W * 2.0 + 0.06),
		Vector3(x + side * 0.015, center.y + half.y + 0.075, center.z), mat)


func _shutter(parent: Node3D, side: float, center: Vector3, drop: float) -> void:
	var node := RASO_ASSETS.spawn(parent, "facade_shutter", center, side * 90.0)
	if node == null:
		return
	var height := WINDOW_SIZE.y * drop
	node.scale = Vector3(WINDOW_SIZE.x / SHUTTER_WIDTH, height / SHUTTER_HEIGHT, 1.0)
	node.position = Vector3(side * GLASS_X, center.y + (WINDOW_SIZE.y - height) * 0.5 - 0.02, center.z)


func _downpipe(parent: Node3D, side: float, floors: int) -> void:
	var x := side * COLUMN_X
	RASO_ASSETS.spawn(parent, "facade_downpipe", Vector3(x, 0.0, PIPE_Z), side * 90.0)
	var top := FLOOR_H * float(floors) + 0.1
	if top <= PIPE_TOP + 0.05:
		return
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactory.cylinder(0.05, top - PIPE_TOP + 0.02, 14)
	mi.material_override = RasoMaterialLibrary.get_material("MAT_DownpipeZinc")
	mi.position = Vector3(x + side * 0.10, (top + PIPE_TOP) * 0.5 - 0.01, PIPE_Z)
	parent.add_child(mi)


## Caixa sense bisell: `MeshFactory.beveled_box` no porta índexs i `StaticBatcher`
## la perd quan la fusiona amb malles que sí que en porten.
func _box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactory.box(size)
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)


## Tots els cables de la zona en una sola malla.
func build_cables(parent: Node3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(POLE_ZS.size() - 1):
		for off in WIRE_OFFSETS:
			_cable(st, Vector3(POLE_X + float(off), _pole_y(float(POLE_ZS[i])), float(POLE_ZS[i])),
				Vector3(POLE_X + float(off), _pole_y(float(POLE_ZS[i + 1])), float(POLE_ZS[i + 1])))
	for drop in SERVICE_DROPS:
		var z := float(drop[0])
		_cable(st, Vector3(POLE_X, _pole_y(z), z), drop[1])
	var mi := MeshInstance3D.new()
	mi.name = "CablesElectrics"
	st.index()
	mi.mesh = st.commit()
	mi.material_override = RasoMaterialLibrary.get_material("MAT_Rubber")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


func _pole_y(z: float) -> float:
	return TERRAIN_SCRIPT.height(POLE_X, z) + POLE_WIRE_Y


func _cable(st: SurfaceTool, a: Vector3, b: Vector3) -> void:
	var sag := a.distance_to(b) * CABLE_SAG
	var side := (b - a).cross(Vector3.UP).normalized()
	var prev: Array[Vector3] = []
	for i in range(CABLE_STEPS + 1):
		var t := float(i) / float(CABLE_STEPS)
		var p := a.lerp(b, t) + Vector3.DOWN * sag * 4.0 * t * (1.0 - t)
		var ring: Array[Vector3] = [p + Vector3.UP * CABLE_RADIUS,
			p + (side - Vector3.UP * 0.6) * CABLE_RADIUS, p + (-side - Vector3.UP * 0.6) * CABLE_RADIUS]
		if i > 0:
			for k in range(3):
				var n := (k + 1) % 3
				for v: Vector3 in [prev[k], ring[k], ring[n], prev[k], ring[n], prev[n]]:
					st.set_normal((v - p).normalized() if v in ring else (v - prev[0]).normalized() + Vector3.UP * 0.01)
					st.add_vertex(v)
		prev = ring
