class_name HospitalDoors
extends RefCounted
## Portes interactives interiors de l'Hospital Central.
##
## Omple amb portes dobles HERO (`Door`, `RB_DoorClinic`) tots els marcs de
## `HospitalShell.build_door_frames()` i el de la consulta externa. Cada porta
## es col·loca centrada al gruix del mur, s'obre i es tanca amb [E] com les de
## la mansió i, mentre és tancada, la seva col·lisió bloqueja el pas. Totes
## s'obren cap al costat de la sala corresponent perquè cap fulla quedi dins
## una altra paret o moble.

const DOOR_SCRIPT := preload("res://scripts/door.gd")
const HOSPITAL_GROUND_FLOOR := preload("res://scripts/hospital_ground_floor.gd")

## Cada brancal d'acer ocupa 10 cm cap endins del buit; hi sumem 2 cm de marge
## per costat perquè la fulla no comparteixi cares amb el marc.
const SIDE_CLEARANCE := 0.12
## La llinda baixa fins a 10 cm per sota de `DOOR_HEIGHT`; hi deixem 1 cm.
const TOP_CLEARANCE := 0.11
## Els dos magatzems són tancats i s'han de forçar: porta → [pany, nivell]. Les
## dues portes del magatzem oest comparteixen el mateix pany.
const LOCKS := {
	"PortaMagatzemEst": [&"hospital_magatzem_est", DoorLock.EASY],
	"PortaMagatzemOest": [&"hospital_magatzem_oest", DoorLock.MEDIUM],
	"PortaMagatzemRecuperacio": [&"hospital_magatzem_oest", DoorLock.MEDIUM],
}
## 2,80 - 0,11 = 2,69 m d'alçada útil de la fulla.
const DOOR_HEIGHT_FIT := 2.69


static func build(host: Node3D, shell: HospitalShell) -> Node3D:
	var root := Node3D.new()
	root.name = "PortesInteriors"
	host.add_child(root)
	# Parets al llarg de Z (x fixa): s'obren cap a l'est (+x, yaw +90°) o cap a
	# l'oest (-x, yaw -90°) segons on hi hagi la sala.
	_place_x_gaps(root, shell, -8.0, HospitalShell.GAP_X_WEST, -PI * 0.5, [
		"PortaMagatzemOest", "PortaRecuperacioCorredor", "PortaRecuperacioSudCorredor",
	])
	_place_x_gaps(root, shell, 8.0, HospitalShell.GAP_X_EAST, PI * 0.5, [
		"PortaQuirofanCorredor", "PortaRecepcioCorredorNord",
		"PortaRecepcioCorredorSud", "PortaEsperaCorredor",
	])
	_place_x_gaps(root, shell, 20.0, HospitalShell.GAP_X_ROOM, -PI * 0.5, [
		"PortaMagatzemEst",
	])
	_place_x_gaps(root, shell, HOSPITAL_GROUND_FLOOR.CONSULTA_WALL_X,
		[Vector2(HOSPITAL_GROUND_FLOOR.CONSULTA_DOOR_Z0, HOSPITAL_GROUND_FLOOR.CONSULTA_DOOR_Z1)],
		-PI * 0.5, ["PortaConsultaExterna"])
	# Parets al llarg de X (z fixa): totes s'obren cap al sud (+z, yaw 0).
	_place_z_gaps(root, shell, -6.0, HospitalShell.GAP_Z_NORTH_WEST, 0.0, [
		"PortaMagatzemRecuperacio",
	])
	_place_z_gaps(root, shell, -6.0, HospitalShell.GAP_Z_NORTH_EAST, 0.0, [
		"PortaQuirofanRecepcio",
	])
	_place_z_gaps(root, shell, 14.0, HospitalShell.GAP_Z_SOUTH_WEST, 0.0, [
		"PortaRecuperacioConsulta",
	])
	_place_z_gaps(root, shell, 14.0, HospitalShell.GAP_Z_SOUTH_EAST, 0.0, [
		"PortaRecepcioEspera",
	])
	return root


static func _place_x_gaps(root: Node3D, shell: HospitalShell, wall_x: float,
		gaps: Array, yaw: float, names: Array) -> void:
	for i in range(gaps.size()):
		var gap: Vector2 = gaps[i]
		var width := gap.y - gap.x - SIDE_CLEARANCE * 2.0
		var pos := Vector3(wall_x, DOOR_HEIGHT_FIT * 0.5, (gap.x + gap.y) * 0.5)
		_spawn(root, shell, String(names[i]), pos, width, yaw)


static func _place_z_gaps(root: Node3D, shell: HospitalShell, wall_z: float,
		gaps: Array, yaw: float, names: Array) -> void:
	for i in range(gaps.size()):
		var gap: Vector2 = gaps[i]
		var width := gap.y - gap.x - SIDE_CLEARANCE * 2.0
		var pos := Vector3((gap.x + gap.y) * 0.5, DOOR_HEIGHT_FIT * 0.5, wall_z)
		_spawn(root, shell, String(names[i]), pos, width, yaw)


static func _spawn(root: Node3D, shell: HospitalShell, door_name: String,
		pos: Vector3, width: float, yaw: float) -> Door:
	var door := DOOR_SCRIPT.new()
	door.name = door_name
	door.width = width
	door.height = DOOR_HEIGHT_FIT
	# Porta batent de clínica, pintada i amb ulls de bou: es parteix en dues
	# fulles independents, com la de l'entrada del carrer.
	door.door_style = &"raso_clinic"
	door.position = pos
	door.rotation.y = yaw
	if LOCKS.has(door_name):
		door.lock = DoorLock.pickable(LOCKS[door_name][0], LOCKS[door_name][1])
	root.add_child(door)
	door.add_to_group(&"hospital_doors")
	return door
