class_name WarEmplacement
extends Node3D
## Lloc fix des d'on algú fa servir una arma que no es mou: la metralladora del pont (`WarMachineGun`) o el
## franctirador d'una torre (`WarSniper`). El tirador és un `NPC` de debò (`NPC.station`): si mor, l'arma
## calla fins que algú altre la torna a servir, i el mateix lloc serveix per a tots dos bàndols.

signal silenced

const EYE := Vector3(0.0, 1.45, 0.0)
const CHEST := Vector3(0.0, 1.1, 0.0)
## Trams de traça que es miren abans de donar un tret per perdut entre companys.
const PASS_THROUGH := 4
## Part del mal que rep el tirador de qui no és el jugador: l'escut i la torre el tapen, i treure'l és feina teva.
const CROWD_DAMAGE := 0.3

## El mateix, quan només el jugador el pot treure (`stubborn`).
const STUBBORN_DAMAGE := 0.04

## Cert: els companys del jugador no el poden fer fora sols, ni de cara ni per l'esquena.
var stubborn := false
## Franja de Z (de, a) on tira; zero, a tot arreu. Qui no hi entra és a terra seva i no el toca ningú.
var field := Vector2.ZERO
## Hi ha algú a l'arma, però encara no té ordre de tirar.
var cease := false
var gunner: NPC
## El jugador mateix serveix l'arma (`WarMachineGun.player_mount`): no hi ha `gunner`, i els rivals són els hostils.
var player_manned := false
var target: Node3D
var _solids: Array[RID] = []


func is_manned() -> bool:
	return player_manned or (is_instance_valid(gunner) and not gunner.is_dead() and gunner.station.is_valid())


func crowd_damage() -> float:
	return STUBBORN_DAMAGE if stubborn else CROWD_DAMAGE


func man(npc: NPC) -> void:
	gunner = npc
	npc.station = _serve
	npc.global_position = seat()
	if not npc.died.is_connected(_on_gunner_died):
		npc.died.connect(_on_gunner_died)


## Deixa l'arma: a partir d'ara lluita com tothom.
func leave() -> void:
	if is_instance_valid(gunner):
		gunner.station = Callable()
	_rest()


func seat() -> Vector3:
	return global_position


## Un tic del tirador. Cada arma hi posa el seu ritme.
func _serve(_delta: float) -> void:
	pass


func _rest() -> void:
	target = null


func _on_gunner_died(npc: Node) -> void:
	if npc == gunner and gunner.station.is_valid():
		gunner.station = Callable()
		_rest()
		silenced.emit()


## El tirador no es mou del seu lloc, encara que l'empenyin.
func _stay(yaw: float) -> void:
	gunner.velocity = Vector3.ZERO
	gunner.global_position = seat()
	gunner.global_rotation.y = yaw


## Qui pot ser un blanc ara mateix.
func _rivals() -> Array[Node3D]:
	var out: Array[Node3D] = []
	if cease:
		return out
	for who in _enemies():
		if field == Vector2.ZERO or (who.global_position.z > field.x and who.global_position.z < field.y):
			out.append(who)
	return out


func _enemies() -> Array[Node3D]:
	var out: Array[Node3D] = []
	if player_manned:
		for npc: NPC in get_tree().get_nodes_in_group("npcs"):
			if npc.is_hostile() and not npc.is_dead() and not npc.is_companion:
				out.append(npc)
		return out
	if gunner.is_companion:
		for npc: NPC in get_tree().get_nodes_in_group("npcs"):
			if npc.is_hostile() and not npc.is_dead() and not npc.is_companion:
				out.append(npc)
		return out
	var player := gunner._player_node()
	if player != null and not GameState.health.is_dead() and not gunner._hostility._player_is_invisible():
		out.append(player)
	for npc: NPC in get_tree().get_nodes_in_group("companions"):
		if not npc.is_dead():
			out.append(npc)
	return out


func _is_rival(body: Node) -> bool:
	var npc := body as NPC
	if player_manned:
		return npc != null and not npc.is_dead() and npc.is_hostile() and not npc.is_companion
	if npc == null:
		return body.is_in_group("player") and not gunner.is_companion
	return not npc.is_dead() and npc.is_companion != gunner.is_companion and (npc.is_companion or npc.is_hostile())


## On va a parar un tret: travessa els seus, s'atura a la primera paret o al primer rival.
func _trace(from: Vector3, to: Vector3) -> Dictionary:
	var skip := _solids.duplicate()
	if is_instance_valid(gunner):
		skip.append(gunner.get_rid())
	if player_manned:
		var player := get_tree().get_first_node_in_group("player") as CollisionObject3D
		if player != null:
			skip.append(player.get_rid())
	var hit := {}
	for i in PASS_THROUGH:
		var query := PhysicsRayQueryParameters3D.create(from, to, 1, skip)
		hit = get_world_3d().direct_space_state.intersect_ray(query)
		if hit.is_empty() or not hit["collider"] is CharacterBody3D or _is_rival(hit["collider"]):
			return hit
		skip.append(hit["rid"])
	return hit


func _sees(who: Node3D, from: Vector3) -> bool:
	var tall := CHEST
	if who.is_in_group("player") and who.has_method("is_crouching") and who.call("is_crouching"):
		tall = CHEST * 0.65
	var hit := _trace(from, who.global_position + tall)
	return hit.is_empty() or hit["collider"] == who


func _hurt(who: Node, amount: float) -> void:
	if who.is_in_group("player"):
		GameState.take_damage(Attribute.PLOM, amount, global_position)
	elif who is NPC:
		var source: StringName = &"player" if player_manned else (gunner.combat_team if is_instance_valid(gunner) and gunner.combat_team != &"" else &"enemy")
		(who as NPC).take_damage_from(Attribute.PLOM, amount, source)


## Traça, fogonada i marca del tret; fa mal si toca algú. Cert si l'ha tocat.
func _fire(from: Vector3, direction: Vector3, reach: float, damage: float, power: float) -> bool:
	var hit := _trace(from, from + direction * reach)
	var end: Vector3 = hit.get("position", from + direction * reach)
	NpcCombat.tracer(get_parent(), from, end)
	if not player_manned and is_instance_valid(gunner):
		gunner._npc_combat._spawn_muzzle_flash(from)
	var fx := ImpactEffects.of(self)
	if fx != null:
		fx.muzzle(from, direction, power)
	if hit.is_empty():
		return false
	if not hit["collider"] is CharacterBody3D:
		if fx != null:
			fx.strike(hit, direction)
		return false
	if not _is_rival(hit["collider"]):
		return false
	if fx != null and not (hit["collider"] as Node).is_in_group("player"):
		fx.wound(end, direction)
	_hurt(hit["collider"], damage)
	return true
