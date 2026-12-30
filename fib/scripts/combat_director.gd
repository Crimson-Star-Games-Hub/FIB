extends RefCounted
## Reparteix els torns d'un combat entre tots els qui van pel mateix blanc, de
## manera que un grup sembli un grup i no una pila: uns quants ataquen i la
## resta el rodeja i espera. El fan servir els NPCs (`npc_tactics.gd`) i els
## gossos (`dog_pack.gd`).
##
## Cada torn porta un `Callable` que diu si qui el té encara el vol: qui mor,
## es rendeix o canvia de blanc el perd sense haver-lo de tornar.

## Torn per colpejar de prop i llista de tots els qui hi són.
const STRIKE := &"cop"
const ENGAGED := &"combat"
## Quants poden colpejar alhora el mateix blanc.
const MAX_STRIKERS := 2
## Qui és aquests metres més a prop pren el torn a qui el té i no arriba.
const STEAL_MARGIN := 2.5

static var _turns: Dictionary = {}


## Demana un torn (o el conserva). Cert si el té.
static func claim(kind: StringName, target: Node3D, actor: Node3D, still: Callable,
		limit: int = MAX_STRIKERS) -> bool:
	var turns := _active(kind, target)
	var id := actor.get_instance_id()
	if turns.has(id):
		return true
	if turns.size() >= limit and not _steal(turns, target, actor):
		return false
	turns[id] = still
	return true


static func holds(kind: StringName, target: Node3D, actor: Node3D) -> bool:
	return target != null and _active(kind, target).has(actor.get_instance_id())


static func release(kind: StringName, target: Node3D, actor: Node3D) -> void:
	if target != null and is_instance_valid(target):
		_active(kind, target).erase(actor.get_instance_id())


## Els altres que lluiten contra `target`.
static func others(target: Node3D, actor: Node3D) -> Array[Node3D]:
	var out: Array[Node3D] = []
	for id: int in _active(ENGAGED, target):
		var node := instance_from_id(id) as Node3D
		if node != actor:
			out.append(node)
	return out


static func reset() -> void:
	_turns.clear()


## Cap a quin costat del blanc s'ha de moure `actor` (+1 o -1) per allunyar-se
## del company que té més a prop al voltant seu, o 0 si hi ha lloc.
static func open_side(target: Node3D, actor: Node3D, spacing: float) -> float:
	var mine := actor.global_position - target.global_position
	var angle := atan2(mine.x, mine.z)
	var closest := spacing
	var side := 0.0
	for other in others(target, actor):
		var away := other.global_position - target.global_position
		var gap := wrapf(angle - atan2(away.x, away.z), -PI, PI)
		if absf(gap) < closest:
			closest = absf(gap)
			side = 1.0 if gap > 0.0 or (gap == 0.0
				and actor.get_instance_id() > other.get_instance_id()) else -1.0
	return side


static func _active(kind: StringName, target: Node3D) -> Dictionary:
	var key := "%s:%d" % [kind, target.get_instance_id()]
	if not _turns.has(key):
		if _turns.size() > 64:
			_forget_empty()
		_turns[key] = {}
	var turns: Dictionary = _turns[key]
	for id: int in turns.keys():
		var still: Callable = turns[id]
		if not is_instance_id_valid(id) or not still.is_valid() or not still.call(target):
			turns.erase(id)
	return turns


static func _steal(turns: Dictionary, target: Node3D, actor: Node3D) -> bool:
	var mine := actor.global_position.distance_to(target.global_position)
	for id: int in turns:
		var holder := instance_from_id(id) as Node3D
		if holder.global_position.distance_to(target.global_position) > mine + STEAL_MARGIN:
			turns.erase(id)
			return true
	return false


## Els blancs que ja no existeixen no han d'ocupar lloc per sempre.
static func _forget_empty() -> void:
	for key: String in _turns.keys():
		if (_turns[key] as Dictionary).is_empty() \
				or not is_instance_id_valid(int(key.get_slice(":", 1))):
			_turns.erase(key)
