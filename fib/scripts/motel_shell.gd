class_name MotelShell
extends RefCounted
## Estructura de l'interior del motel. L'aspecte (parets, sostres, arrambadors,
## marcs i escala) són els models `RB_MotelInsideA/B`; aquí hi ha les col·lisions
## de cada planta, amb la mateixa planta per a totes dues, i els paviments.

const RASO_ASSETS := preload("res://scripts/raso_assets.gd")

const HALF_T := MotelLayout.WALL_T * 0.5
## Cota dels paviments sobre la col·lisió del terra.
const FLOOR_TOP := 0.004
const OPENING_HALF := 3.0
## Beix que rebaixa el color de cada habitació a la moqueta.
const CARPET_BASE := Color(0.46, 0.40, 0.30)

var b: MotelBuilder


func _init(builder: MotelBuilder) -> void:
	b = builder


## Model d'una planta amb els acabats. No és un moble: les auditories l'han de
## tractar com l'estructura de l'edifici.
func build_model(alias: String, y: float, parent: Node) -> void:
	var shell := RASO_ASSETS.spawn(parent, alias, Vector3(0.0, y, 0.0))
	if shell == null:
		return
	shell.remove_meta(&"fib_asset")
	shell.set_meta(&"fib_envelope", true)
	MotelFinishes.apply(shell)


## Murs d'una planta. `west_door` és l'obertura de la façana (centre Z, amplada,
## alçada) i `portal_h`, l'alçada del pas cap al passadís.
func build_storey(y: float, h: float, west_door: Vector3, portal_h: float, parent: Node) -> void:
	var cx := (MotelLayout.X0 + MotelLayout.X1) * 0.5
	for z in [MotelLayout.Z0, MotelLayout.Z1]:
		b.solid(Vector3(MotelLayout.X1 - MotelLayout.X0 - MotelLayout.WALL_T, h, MotelLayout.WALL_T), Vector3(cx, y + h * 0.5, z), parent)
	b.solid(Vector3(MotelLayout.WALL_T, h, MotelLayout.Z1 - MotelLayout.Z0), Vector3(MotelLayout.X1, y + h * 0.5, 0.0), parent)
	_wall_z(MotelLayout.X0, MotelLayout.Z0, MotelLayout.Z1, west_door.x, west_door.y, west_door.z, y, h, parent)
	_wall_z(MotelLayout.CORRIDOR_X0, MotelLayout.Z0 + HALF_T, MotelLayout.Z1 - HALF_T, 0.0, OPENING_HALF * 2.0, portal_h, y, h, parent)
	for z in [MotelLayout.CORRIDOR_Z, -MotelLayout.CORRIDOR_Z]:
		_corridor_wall(z, y, h, parent)
	var depth := MotelLayout.Z1 - MotelLayout.CORRIDOR_Z - MotelLayout.WALL_T
	for x in [1.0, 8.0]:
		for side in [-1.0, 1.0]:
			b.solid(Vector3(MotelLayout.WALL_T, h, depth),
				Vector3(x, y + h * 0.5, side * (MotelLayout.CORRIDOR_Z + MotelLayout.Z1) * 0.5), parent)


## Paret al llarg de Z amb una obertura i la llinda.
func _wall_z(x: float, z0: float, z1: float, door_z: float, door_w: float, door_h: float,
		y: float, h: float, parent: Node) -> void:
	for seg in [Vector2(z0, door_z - door_w * 0.5), Vector2(door_z + door_w * 0.5, z1)]:
		b.solid(Vector3(MotelLayout.WALL_T, h, seg.y - seg.x), Vector3(x, y + h * 0.5, (seg.x + seg.y) * 0.5), parent)
	b.solid(Vector3(MotelLayout.WALL_T, h - door_h, door_w), Vector3(x, y + (h + door_h) * 0.5, door_z), parent)


## Paret del passadís amb les tres portes d'habitació.
func _corridor_wall(z: float, y: float, h: float, parent: Node) -> void:
	var gaps := door_gaps()
	for seg in MeshFactory.segments_outside(MotelLayout.CORRIDOR_X0 + HALF_T, MotelLayout.CORRIDOR_X1 - HALF_T, gaps):
		b.solid(Vector3(seg.y - seg.x, h, MotelLayout.WALL_T), Vector3((seg.x + seg.y) * 0.5, y + h * 0.5, z), parent)
	for gap in gaps:
		b.solid(Vector3(MotelLayout.DOOR_W, h - MotelLayout.DOOR_H, MotelLayout.WALL_T),
			Vector3((gap.x + gap.y) * 0.5, y + (h + MotelLayout.DOOR_H) * 0.5, z), parent)


## Obertures de les portes a les parets del passadís, en X.
static func door_gaps() -> Array:
	return MotelLayout.ROOM_CENTERS.map(func(cx): return Vector2(cx - MotelLayout.DOOR_W * 0.5, cx + MotelLayout.DOOR_W * 0.5))


## Terratzo a la recepció, moqueta d'hotel als espais comuns de dalt i als
## passadissos, i moqueta llisa a cada habitació.
func build_floors(rooms: Array, y: float, upper: bool, parent: Node) -> void:
	var top := y + FLOOR_TOP
	var x0 := MotelLayout.X0 + HALF_T
	var x1 := MotelLayout.CORRIDOR_X0
	var common := MotelFinishes.carpet()
	var lobby: Material = common if upper else MotelFinishes.terrazzo()
	CasaRasoFinishes.pave(parent, x0, x1, MotelLayout.STAIR_HOLE_Z1, MotelLayout.Z1 - HALF_T, top, lobby)
	CasaRasoFinishes.pave(parent, MotelLayout.STAIR_HOLE_X1 if upper else x0, x1, MotelLayout.Z0 + HALF_T, MotelLayout.STAIR_HOLE_Z1, top, lobby)
	CasaRasoFinishes.pave(parent, x1, MotelLayout.X1 - HALF_T, -MotelLayout.CORRIDOR_Z, MotelLayout.CORRIDOR_Z, top, common)
	for room in rooms:
		var z0 := MotelLayout.CORRIDOR_Z if int(room["side"]) > 0 else MotelLayout.Z0 + HALF_T
		var z1 := MotelLayout.Z1 - HALF_T if int(room["side"]) > 0 else -MotelLayout.CORRIDOR_Z
		var tint: Color = (room["color"] as Color).lerp(CARPET_BASE, 0.80)
		CasaRasoFinishes.pave(parent, float(room["x0"]) + HALF_T, float(room["x1"]) - HALF_T, z0, z1, top,
			MotelFinishes.plain_carpet(tint))
