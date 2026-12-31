class_name MotelLocks
extends RefCounted
## Panys del Motel: totes les habitacions i la porta del balcó són tancades. Només
## la recepció és oberta. Dues tenen clau, i les dona l'Elías: la 3, que cal per
## a «El rescat del Motel», i la 6, on es pot construir. La resta s'han de forçar.

const KEY_ROOM_3 := &"clau_motel_3"
const KEY_ROOM_6 := &"clau_motel_6"
const BALCONY_ID := &"motel_balco"
const ROOM_3_REASON := "Tancat amb clau. En Jonatan sentiria la ganzúa: cal la clau de l'Elías."

## Habitació → Mecànica que demana. La 3 no hi és: només s'obre amb la clau.
const LEVELS := {
	1: DoorLock.EASY,
	2: DoorLock.MEDIUM,
	4: DoorLock.EASY,
	5: DoorLock.HARD,
	6: DoorLock.EXPERT,
	7: DoorLock.EASY,
	8: DoorLock.MEDIUM,
	9: DoorLock.MEDIUM,
	10: DoorLock.HARD,
	11: DoorLock.EXPERT,
	12: DoorLock.MASTER,
}
## A partir d'aquest nivell, l'habitació guarda coses de valor.
const VALUABLE_FROM := DoorLock.HARD


static func room_id(num: int) -> StringName:
	return StringName("motel_habitacio_%d" % num)


static func for_room(num: int) -> DoorLock:
	if num == 3:
		return DoorLock.key_only(room_id(3), KEY_ROOM_3, ROOM_3_REASON)
	return DoorLock.pickable(room_id(num), LEVELS[num],
		KEY_ROOM_6 if num == MotelLayout.BUILD_ROOM else &"")


## La mateixa porta, vista des del balcó o des del replà.
static func for_balcony() -> DoorLock:
	return DoorLock.pickable(BALCONY_ID, DoorLock.EASY)


## Forçar un pany ha de valer la pena: cap moble de l'habitació no és buit, i
## a les més difícils hi ha el botí de les caixes fortes.
static func stock_room(num: int, room_root: Node) -> void:
	if not LEVELS.has(num) or num == MotelLayout.BUILD_ROOM:
		return
	for node in room_root.find_children("*", "Node3D", true, false):
		var loot := node as LootContainer
		if loot == null:
			continue
		loot.empty_chance = 0.0
		if LEVELS[num] >= VALUABLE_FROM:
			loot.loot_table = LootPropCatalog.pool_for("safe")


## Partides desades abans que hi hagués panys: no es tanca el que el jugador ja
## tenia obert.
static func open_what_was_already_used() -> void:
	if bool(DialogueManager.get_flag("motel_resolt", false)):
		GameState.unlock_door(room_id(3))
	for piece in GameState.building.pieces(MotelBuildRoom.ZONE_ID):
		if not bool(piece.get("original", false)):
			GameState.unlock_door(room_id(MotelLayout.BUILD_ROOM))
			return
