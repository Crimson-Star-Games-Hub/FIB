class_name DoorLock
extends SkillLock
## Pany d'una porta. S'obre amb la seva clau, si en té, o forçant-lo amb
## ganzúes i prou Mecànica (`LockPickScreen`). Un cop obert, ho queda per sempre
## (`GameState.unlocked_doors`), i dues portes amb el mateix `id` són el mateix
## pany (per exemple, les dues bandes d'una porta entre escenes).
##
## La majoria no tenen clau. Només en porten les portes que una missió obliga a
## travessar: ningú no s'hi pot quedar encallat per falta d'habilitat.

const PICK_ITEM := &"ganzua"
const DOOR_SKILLS: Array[StringName] = [Attribute.MECANICA]

## Nivells de Mecànica. Un personatge nou pot arribar a 10; una partida
## completa, a poc més de 50.
const EASY := 5
const MEDIUM := 10
const HARD := 15
const EXPERT := 20
const MASTER := 25

var id: StringName = &""
## Objecte que l'obre (buit = no en té cap).
var key_item: StringName = &""
## Per què no es pot forçar (buit = es pot).
var no_pick_reason := ""


## Pany que es força. `key` és opcional.
static func pickable(lock_id: StringName, level: int, key: StringName = &"") -> DoorLock:
	var lock := DoorLock.new(DOOR_SKILLS, level)
	lock.id = lock_id
	lock.key_item = key
	return lock


## Pany que només s'obre amb la clau. `reason` diu al jugador per què.
static func key_only(lock_id: StringName, key: StringName, reason: String) -> DoorLock:
	var lock := DoorLock.new(DOOR_SKILLS, 0)
	lock.id = lock_id
	lock.key_item = key
	lock.no_pick_reason = reason
	return lock


func is_closed() -> bool:
	return not GameState.is_door_unlocked(id)


func unlock() -> void:
	GameState.unlock_door(id)


func has_key() -> bool:
	return key_item != &"" and GameState.has_item(key_item)


func can_open() -> bool:
	return no_pick_reason.is_empty() and super.can_open()


## Etiqueta que acompanya el text de la porta mentre és tancada.
func status() -> String:
	if has_key():
		return "OBRIR AMB LA CLAU"
	if not no_pick_reason.is_empty():
		return "TANCAT: cal la clau"
	return "%s: %s" % ["FORÇAR" if can_open() else "TANCAT", requirement()]


## Per què no s'hi pot fer res ara mateix (buit = es pot forçar).
func obstacle() -> String:
	if not no_pick_reason.is_empty():
		return no_pick_reason
	if not can_open():
		return "Tancat amb clau. Per forçar-lo cal %s." % requirement()
	if not GameState.has_item(PICK_ITEM):
		return "Tancat amb clau. Sabries forçar-lo, però et cal una ganzúa."
	return ""
