class_name ArenaTrial
extends Node3D
## La prova de l'arena de la Monumental: una campana a la porta i un ós a dins.
## L'ós no hi és fins que es toca la campana (`arena_oberta`) i sap d'entrada
## que hi ha algú. Quan mor, `arena_guanyada`. Si se'n fuig, l'ós es queda:
## tornar-hi és continuar on s'havia deixat.

const OPEN_FLAG := "arena_oberta"
const WON_FLAG := "arena_guanyada"
const BEAR_ID := &"arena_os"
const BEAR_POS := Vector3(8.0, 0.2, -25.0)
const BELL_POS := Vector3(3.4, 0.0, -7.0)
## Cada quant se li recorda on és el jugador mentre és dins del ruedo.
const CALL_EVERY := 4.0
const ARENA_CENTRE := Vector3(0.0, 0.0, -24.0)
const ARENA_RADIUS := 17.0

var bear: MutantBear
var _call := 0.0


func _ready() -> void:
	ReservaAssets.spawn(self, "RV_AlarmBell", BELL_POS, 0.0)
	DialoguePoint.place(self, BELL_POS, "[E] Mirar la campana", &"arena_campana", {}, Vector3(0.0, 1.3, 0.0))
	DialogueManager.flag_changed.connect(_on_flag_changed)
	_release()


func _on_flag_changed(flag: String, _value: Variant) -> void:
	if flag == OPEN_FLAG:
		_release.call_deferred()


func _release() -> void:
	if bear != null or not bool(DialogueManager.get_flag(OPEN_FLAG, false)):
		return
	bear = MutantBear.spawn(self, BEAR_POS, PI * 0.5, BEAR_ID)
	if bear.spawn_as_corpse:
		# L'ós ja era mort en obrir l'escena (p. ex. perquè la mort no va
		# arribar a marcar la prova): la victòria hi és, que consti.
		_on_bear_died(bear)
		return
	bear.died.connect(_on_bear_died)
	AudioDirector.play_impact(&"metal", BELL_POS)
	SoundCues.notify(self, "La campana obre l'arena", BELL_POS)


func _physics_process(delta: float) -> void:
	if bear == null or not is_instance_valid(bear) or bear.is_dead():
		return
	_call -= delta
	if _call > 0.0:
		return
	_call = CALL_EVERY
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player != null and not bear.is_in_combat() \
			and player.global_position.distance_to(ARENA_CENTRE) < ARENA_RADIUS:
		bear.hear_noise(player.global_position)


## `Enemy.died` no porta arguments: el de `bear` és opcional perquè el
## senyal el pugui cridar sense cap (i que ningú no depengui que el cridin a mà).
func _on_bear_died(_bear: Node = null) -> void:
	DialogueManager.set_flag(WON_FLAG, true)
