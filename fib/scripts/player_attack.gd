class_name PlayerAttack
extends RefCounted
## Resolució d'un atac del jugador (cop o tret): a qui toca, quant mal fa i què
## es veu i se sent en encertar.

## Capa 1 (món i NPCs neutrals) i capa 2 (enemics): atacar un NPC pacífic també
## li fa mal, i ell s'hi torna.
const HIT_MASK := 1 | 2

var _player: CharacterBody3D
var _camera: Camera3D


func _init(player: CharacterBody3D, camera: Camera3D) -> void:
	_player = player
	_camera = camera


## Resol l'atac amb `weapon` (null = punys). Retorna cert si ha tocat algú.
func perform(weapon: ItemDef) -> bool:
	var from := _camera.global_position
	var dir := -_camera.global_transform.basis.z
	var query := PhysicsRayQueryParameters3D.create(
		from, from + dir * Combat.attack_range(weapon), HIT_MASK, _excluded())
	var hit := _player.get_world_3d().direct_space_state.intersect_ray(query)
	# Només fa mal el primer cos que implementa `take_damage` (enemics, gossos
	# mutants o NPCs); parets, portes i mobles aturen el raig sense rebre'n.
	var target = hit.get("collider")
	if target == null or not target.has_method("take_damage"):
		return false
	_damage(target, weapon, hit["position"])
	return true


## Els acompanyants no reben foc amic ni tapen el raig del jugador.
func _excluded() -> Array[RID]:
	var exclude: Array[RID] = [_player.get_rid()]
	for node in _player.get_tree().get_nodes_in_group("companions"):
		if node is CollisionObject3D:
			exclude.append((node as CollisionObject3D).get_rid())
	return exclude


func _damage(target: Object, weapon: ItemDef, where: Vector3) -> void:
	var dtype := Combat.damage_type(weapon)
	var critical := Combat.is_critical(weapon, randf())
	var sneak := is_sneak_attack(_player, target)
	var power := Combat.attack_power(
		weapon, GameState.stats, GameState.attack_talent_multiplier(dtype), critical)
	if sneak:
		power *= Combat.sneak_multiplier(weapon, GameState.stats)
	var applied: float = target.take_damage(dtype, power)
	GameState.combat_hit.emit(target, applied, critical, sneak)
	if applied <= 0.0:
		return
	_player.add_trauma(0.12 if Combat.is_melee(weapon) else 0.06)
	var material: StringName = &"metal" if target is Enemy and not target is MutantDog else &"flesh"
	var audio := _player.get_node_or_null("/root/AudioDirector")
	if audio != null:
		audio.call("play_impact", material, where)


## Cert si `attacker` va ajupit i la víctima no se l'espera.
static func is_sneak_attack(attacker: Node, target: Object) -> bool:
	return attacker != null and attacker.has_method("is_crouching") \
		and bool(attacker.call("is_crouching")) \
		and target.has_method("is_unaware") and bool(target.call("is_unaware"))
