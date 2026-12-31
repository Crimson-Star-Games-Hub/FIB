class_name ClavegueramChambers
extends RefCounted
## Sales laterals d'exploració del clavegueram: sala de manteniment (est),
## magatzem de neteja (oest) i sala de decantació (nord). Completen el
## recorregut no lineal amb lloc per a botí bàsic i petits encontres abans de
## la zona de combat dels cadàvers i la porta del búnker.
##
## El que es veu són els models `CV_*Room`; aquí hi ha col·lisions i paviments.

const WALL_T := 0.5
const CEIL_H := 3.6

## Línies centre de les parets (x0, x1, z0, z1), cota del terra, model i parets
## pròpies; la que falta és la de la galeria, que ja és a `ClavegueramShell`.
const ROOMS := {
	"SalaManteniment": {"rect": [5.0, 13.0, 15.0, 23.0], "floor": ClavegueramShell.WALK_H, "model": "CV_MaintenanceRoom", "walls": "ens"},
	"MagatzemNeteja": {"rect": [-13.0, -5.0, 6.0, 14.0], "floor": ClavegueramShell.WALK_H, "model": "CV_CleaningRoom", "walls": "wns"},
	"SalaDecantacio": {"rect": [-5.0, 5.0, -36.0, -30.2], "floor": 0.0, "model": "CV_DecantRoom", "walls": "nwe"},
}

var _world: Node3D
var _shell: ClavegueramShell


func _init(world: Node3D, shell: ClavegueramShell) -> void:
	_world = world
	_shell = shell


func build() -> Dictionary:
	var out := {}
	for room_name in ROOMS:
		out[room_name] = _build_room(room_name, ROOMS[room_name])
	return out


func _build_room(room_name: String, spec: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = room_name
	_world.add_child(root)
	var r: Array = spec["rect"]
	var x0: float = r[0]
	var x1: float = r[1]
	var z0: float = r[2]
	var z1: float = r[3]
	var floor_y: float = spec["floor"]
	var top := CEIL_H + 0.45
	var mid := Vector3((x0 + x1) * 0.5, 0.0, (z0 + z1) * 0.5)
	_shell.solid(Vector3(x1 - x0 + 0.55, 0.4, z1 - z0), mid + Vector3.UP * (floor_y - 0.2), root)
	_shell.solid(Vector3(x1 - x0, 0.5, z1 - z0), mid + Vector3.UP * (CEIL_H + 0.25), root)
	var walls: String = spec["walls"]
	if walls.contains("w"):
		_shell.wall_box(root, Vector3(WALL_T, top, z1 - z0), Vector3(x0, 0.0, mid.z))
	if walls.contains("e"):
		_shell.wall_box(root, Vector3(WALL_T, top, z1 - z0), Vector3(x1, 0.0, mid.z))
	if walls.contains("n"):
		_shell.wall_box(root, Vector3(x1 - x0 + WALL_T, top, WALL_T), Vector3(mid.x, 0.0, z0))
	if walls.contains("s"):
		_shell.wall_box(root, Vector3(x1 - x0 + WALL_T, top, WALL_T), Vector3(mid.x, 0.0, z1))
	# El paviment entra sota el gruix del mur de la galeria, fins a la porta.
	_shell.pave(root, x0 + 0.02, x1 - 0.02, z0 + 0.02, z1 + (0.02 if walls.contains("s") else 0.28), floor_y, Vector2(1.0, 1.0))
	_shell.model(spec["model"], root)
	return root
