class_name MotelBuildRoom
extends RefCounted
## Habitació 6 del Motel: la primera zona de construcció (`BuildZone`). Era la
## sala destrossada; els seus mobles són peces que el jugador pot moure, desar
## o desmuntar des del primer moment. Són fixos la finestra, el radiador, el
## llum de sostre i el carro d'eines.

const ZONE_ID := &"motel_habitacio_6"
const TITLE := "Habitació 6"
## Cel ras vist i pas de la porta que ha de quedar lliure (amb la fulla oberta).
const CEILING := 3.90
const DOOR_CLEARANCE := Vector3(1.5, 2.4, 1.35)
## Volum del llum de sostre, que penja al centre de la sala.
const LAMP_BOX := Vector3(0.7, 0.8, 0.7)
## Carro d'eines, al costat de la porta (coordenades de la zona).
const STATION_POS := Vector3(2.55, 0.0, 4.95)
const STATION_YAW := 180.0


## Crea la zona a `room_root`. `fixtures` són els elements fixos de la sala.
static func build(room: Dictionary, room_root: Node3D, fixtures: Array) -> BuildZone:
	var half := MotelLayout.WALL_T * 0.5
	var side := float(room["side"])
	var x0 := float(room["x0"]) + half
	var x1 := float(room["x1"]) - half
	var depth := MotelLayout.Z1 - MotelLayout.CORRIDOR_Z - MotelLayout.WALL_T
	var size := Vector3(x1 - x0, CEILING, depth)
	var door_z := -side * (depth - DOOR_CLEARANCE.z) * 0.5
	var zone := BuildZone.create(room_root, {
		"id": ZONE_ID, "title": TITLE, "size": size,
		"pos": Vector3((x0 + x1) * 0.5, 0.0, side * (MotelLayout.CORRIDOR_Z + MotelLayout.Z1) * 0.5),
		"defaults": default_pieces(),
		"clear_boxes": [
			AABB(Vector3(-DOOR_CLEARANCE.x * 0.5, 0.0, door_z - DOOR_CLEARANCE.z * 0.5), DOOR_CLEARANCE),
			AABB(Vector3(-LAMP_BOX.x * 0.5, CEILING - LAMP_BOX.y, -LAMP_BOX.z * 0.5), LAMP_BOX),
		],
	})
	for node in fixtures:
		zone.add_obstacle(node)
	zone.add_obstacle(BuildStation.create(zone, zone, STATION_POS, STATION_YAW))
	return zone


## Mobles que hi havia: la mateixa disposició que les altres habitacions, amb el
## matalàs a terra i la cadira trencada. L'origen és el centre de la sala, la
## finestra és a -Z i la porta a +Z.
static func default_pieces() -> Array:
	var out: Array = []
	for item in [
		[&"raso/bed", Vector3(-0.45, 0.0, -3.95), 0.0],
		[&"raso/nightstand", Vector3(1.05, 0.0, -4.73), 0.0],
		[&"raso/motel_painting_b", Vector3(3.347, 1.95, 0.0), -90.0],
		[&"raso/armchair", Vector3(2.45, 0.0, -3.0), -115.0],
		[&"raso/motel_floor_lamp", Vector3(2.95, 0.0, -4.6), 0.0],
		[&"raso/motel_mattress", Vector3(0.0, 0.0, 2.9), 180.0],
		[&"casa/chair_broken", Vector3(-2.55, 0.0, 4.45), 35.0],
	]:
		out.append({"id": item[0], "pos": item[1], "yaw": deg_to_rad(item[2]), "original": true})
	return out
