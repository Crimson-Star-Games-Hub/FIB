class_name BunkerShell
extends "res://scripts/world_builder.gd"
## Arquitectura del búnker de l'Inhibidor: formigó armat vist, sòcol oliva i
## portals de seguretat. El que es veu són els models `BK_*Room`
## (`pilot_bunker_inside.py`); aquí hi ha les col·lisions i els paviments, amb
## les coordenades de sales i portes de sempre.

const ASSETS := preload("res://scripts/brutalist_assets.gd")

const FLOOR_H := 3.4
const WALL_T := 0.4
const TUNNEL_Z0 := 8.2
const TUNNEL_Z1 := 16.2
const LOBBY_Z0 := -6.2
const LOBBY_Z1 := 8.2
const CORRIDOR_Z0 := -12.2
const CORRIDOR_Z1 := -6.2
const CONTROL_Z0 := -28.2
const CONTROL_Z1 := -12.2
const PAVE_LIFT := 0.002

## Cada sala: model, llosa (centre i mida) i trams de mur. Un mur és
## [eix, posició, inici, final, cota de sota]: "x" va a X constant i "z" a Z
## constant; amb la cota de sota per sobre de zero és una llinda.
const ROOMS := {
	"TunelVentilacio": {"model": "BK_TunnelRoom", "slab": [0.0, 12.2, 4.4, 8.0], "walls": [
		["x", -2.2, TUNNEL_Z0, TUNNEL_Z1, 0.0], ["x", 2.2, TUNNEL_Z0, TUNNEL_Z1, 0.0],
		["z", TUNNEL_Z1, -2.2, -1.0, 0.0], ["z", TUNNEL_Z1, 1.0, 2.2, 0.0], ["z", TUNNEL_Z1, -1.0, 1.0, 2.6]]},
	"Vestibul": {"model": "BK_LobbyRoom", "slab": [0.0, 1.0, 16.4, 14.4], "walls": [
		["z", LOBBY_Z1, -8.2, -2.0, 0.0], ["z", LOBBY_Z1, 2.0, 8.2, 0.0], ["z", LOBBY_Z1, -2.0, 2.0, 2.85],
		["z", LOBBY_Z0, -8.2, -4.0, 0.0], ["z", LOBBY_Z0, 4.0, 8.2, 0.0], ["z", LOBBY_Z0, -4.0, 4.0, 2.90],
		["x", -8.2, -6.2, -2.0, 0.0], ["x", -8.2, 2.0, 8.2, 0.0], ["x", -8.2, -2.0, 2.0, 2.85],
		["x", 8.2, -6.2, -2.0, 0.0], ["x", 8.2, 2.0, 8.2, 0.0], ["x", 8.2, -2.0, 2.0, 2.85]]},
	"PassadisControl": {"model": "BK_CorridorRoom", "slab": [0.0, -9.2, 8.4, 6.0], "walls": [
		["x", -4.2, CONTROL_Z1 + 0.2, LOBBY_Z0 - 0.2, 0.0], ["x", 4.2, CONTROL_Z1 + 0.2, LOBBY_Z0 - 0.2, 0.0]]},
	"SalaControl": {"model": "BK_ControlRoom", "slab": [0.0, -20.2, 28.4, 16.0], "walls": [
		["z", CONTROL_Z1, -14.2, -4.0, 0.0], ["z", CONTROL_Z1, 4.0, 14.2, 0.0], ["z", CONTROL_Z1, -4.0, 4.0, 2.90],
		["x", -14.2, CONTROL_Z0, CONTROL_Z1, 0.0], ["x", 14.2, CONTROL_Z0, CONTROL_Z1, 0.0], ["z", CONTROL_Z0, -14.2, 14.2, 0.0]]},
	"Magatzem": {"model": "BK_StorageRoom", "slab": [-13.2, 0.0, 10.0, 12.4], "walls": [
		["x", -18.2, -6.2, 6.2, 0.0], ["z", -6.2, -18.2, -8.2, 0.0], ["z", 6.2, -18.2, -8.2, 0.0]]},
	"SalaGeneradors": {"model": "BK_GeneratorRoom", "slab": [13.2, 0.0, 10.0, 12.4], "walls": [
		["x", 18.2, -6.2, 6.2, 0.0], ["z", -6.2, 8.2, 18.2, 0.0], ["z", 6.2, 8.2, 18.2, 0.0]]},
}


func build_tunnel() -> Node3D:
	return _build_room("TunelVentilacio")


func build_lobby() -> Node3D:
	return _build_room("Vestibul")


func build_corridor() -> Node3D:
	return _build_room("PassadisControl")


func build_control_room() -> Node3D:
	return _build_room("SalaControl")


func build_storage_room() -> Node3D:
	return _build_room("Magatzem")


func build_generator_room() -> Node3D:
	return _build_room("SalaGeneradors")


func _build_room(room_name: String) -> Node3D:
	var spec: Dictionary = ROOMS[room_name]
	var root := Node3D.new()
	root.name = room_name
	scene_root.add_child(root)
	var s: Array = spec["slab"]
	var center := Vector3(s[0], 0.0, s[1])
	solid(Vector3(s[2], 0.4, s[3]), center + Vector3.DOWN * 0.2, root)
	solid(Vector3(s[2], 0.4, s[3]), center + Vector3.UP * (FLOOR_H + 0.2), root)
	CasaRasoFinishes.pave(root, s[0] - s[2] * 0.5, s[0] + s[2] * 0.5, s[1] - s[3] * 0.5, s[1] + s[3] * 0.5, PAVE_LIFT, BunkerFinishes.floor_material())
	for wall: Array in spec["walls"]:
		var length: float = wall[3] - wall[2]
		var mid: float = (wall[2] + wall[3]) * 0.5
		var bottom: float = wall[4]
		var h := FLOOR_H - bottom
		var along_x: bool = wall[0] == "z"
		var size := Vector3(length, h, WALL_T) if along_x else Vector3(WALL_T, h, length)
		var pos := Vector3(mid, bottom + h * 0.5, wall[1]) if along_x else Vector3(wall[1], bottom + h * 0.5, mid)
		solid(size, pos, root)
	var model := ASSETS.spawn_bunker(root, String(spec["model"]), Vector3.ZERO)
	if model != null:
		# No és un moble: les auditories la tracten com l'estructura.
		model.remove_meta(&"fib_asset")
		model.set_meta(&"fib_envelope", true)
		CasaRasoFinishes.apply(model, BunkerFinishes.materials())
	return root
