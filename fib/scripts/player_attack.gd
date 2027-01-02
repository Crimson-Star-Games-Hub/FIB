class_name PlayerAttack
extends RefCounted
## Resolució d'un atac del jugador (cop o tret): a qui toca, quant mal fa i què
## es veu i se sent en encertar.

## Capa 1 (món i NPCs neutrals) i capa 2 (enemics): atacar un NPC pacífic també
## li fa mal, i ell s'hi torna.
const HIT_MASK := 1 | 2
## Retrocés: fracció que torna sola al lloc, rapidesa i límit de la vista amunt.
const RECOIL_RETURN := 0.6
const RECOIL_RECOVERY := 7.0
const RECOIL_MIN_SPEED := 0.03
const MAX_PITCH := 1.4
## Alçada del cos on apunta l'assistència.
const AIM_HEIGHT := 0.9

var _player: CharacterBody3D
var _camera: Camera3D
## Retrocés pendent de tornar (radians).
var _recoil := 0.0
## On ha tocat el món l'últim atac.
var _last_strike := Vector3.ZERO


func _init(player: CharacterBody3D, camera: Camera3D) -> void:
	_player = player
	_camera = camera
	_prepare_effects.call_deferred()


## Els efectes es carreguen en entrar a l'escena i no amb el primer tret.
func _prepare_effects() -> void:
	if is_instance_valid(_player) and _player.is_inside_tree() and is_instance_valid(_camera):
		var fx := ImpactEffects.of(_player)
		if fx.is_inside_tree():
			fx.warm_up(_camera)


## Resol l'atac amb `weapon` (null = punys). `power_mult` és el del cop
## fort. Retorna cert si ha tocat algú.
func perform(weapon: ItemDef, power_mult: float = 1.0) -> bool:
	var space := _player.get_world_3d().direct_space_state
	var from := _camera.global_position
	var exclude := _excluded()
	var count := ShotModel.pellets(weapon)
	var spread := _spread(weapon)
	var fx := ImpactEffects.of(_player)
	var basis := _aim_basis(weapon, space, exclude)
	if fx != null and ShotModel.smoke(weapon) > 0.0 and _player.get("_viewmodel") != null:
		fx.muzzle(_player._viewmodel.muzzle_point(), -_camera.global_basis.z, ShotModel.smoke(weapon))
	# Els perdigons que toquen el mateix cos se sumen en un sol cop: un sol
	# número al HUD, un sol crític i una sola resistència.
	var shares := {}
	var places := {}
	var struck: StringName = &""
	for i in range(count):
		var dir := ShotModel.deviate(basis, spread, randf(), randf())
		var query := PhysicsRayQueryParameters3D.create(
			from, from + dir * Combat.attack_range(weapon), HIT_MASK, exclude)
		var hit := space.intersect_ray(query)
		# Només fa mal el primer cos que implementa `take_damage` (enemics,
		# gossos mutants o NPCs); parets, portes i mobles aturen el raig.
		var target = hit.get("collider")
		if target == null or not target.has_method("take_damage"):
			if target != null and fx != null:
				struck = fx.strike(hit, dir, not Combat.is_melee(weapon))
				_last_strike = hit["position"]
			continue
		var share := ShotModel.falloff(weapon, from.distance_to(hit["position"])) / float(count)
		shares[target] = float(shares.get(target, 0.0)) + share
		places[target] = hit["position"]
	for target in shares:
		_damage(target, weapon, places[target], shares[target] * power_mult)
	if shares.is_empty() and not struck.is_empty():
		AudioDirector.play_impact(ImpactSurface.sound(struck), _last_strike)
	_kick(ShotModel.recoil(weapon))
	return not shares.is_empty()


## Cap a on surt el tret. Amb l'assistència d'apuntat, cap a l'enemic visible més
## centrat dins del con; mai cap a un NPC que no t'ha fet res.
func _aim_basis(weapon: ItemDef, space: PhysicsDirectSpaceState3D, exclude: Array[RID]) -> Basis:
	var view := _camera.global_transform
	if not GameSettings.access[&"aim_assist"] or Combat.is_melee(weapon):
		return view.basis
	var best := INF
	var goal := Vector3.ZERO
	for node in _player.get_tree().get_nodes_in_group("enemies") + _player.get_tree().get_nodes_in_group("npcs"):
		var body := node as CollisionObject3D
		if body == null or (body is NPC and not (body as NPC).is_hostile()):
			continue
		var where := body.global_position + Vector3.UP * AIM_HEIGHT
		var angle := (-view.basis.z).angle_to(where - view.origin)
		if angle >= best or not Accessibility.in_aim_cone(view, where) \
				or view.origin.distance_to(where) > Combat.attack_range(weapon):
			continue
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(
			view.origin, where, HIT_MASK, exclude))
		if hit.get("collider") == body:
			best = angle
			goal = where
	return view.basis if best == INF else Basis.looking_at(goal - view.origin)


## Torna a poc a poc la vista on era després del retrocés.
func update(delta: float) -> void:
	if _recoil <= 0.0:
		return
	var back := minf(_recoil, maxf(_recoil * RECOIL_RECOVERY, RECOIL_MIN_SPEED) * delta)
	_recoil -= back
	_player.head.rotation.x -= back


func reset() -> void:
	_recoil = 0.0


func _kick(angle: float) -> void:
	var head: Node3D = _player.head
	var before := head.rotation.x
	head.rotation.x = minf(before + angle, MAX_PITCH)
	_recoil += (head.rotation.x - before) * RECOIL_RETURN


func _spread(weapon: ItemDef) -> float:
	var flat := Vector2(_player.velocity.x, _player.velocity.z).length()
	var angle := ShotModel.spread(weapon, flat, _player.is_aiming(), _player.is_crouching())
	if Combat.damage_type(weapon) == Attribute.PLOM and GameState.has_talent(Talent.POLS_FERM):
		angle *= Talent.SPREAD_MULT
	return angle


## Els acompanyants i els antics acompanyants dins del període d'immunitat no
## reben foc amic ni tapen el raig del jugador.
func _excluded() -> Array[RID]:
	var exclude: Array[RID] = [_player.get_rid()]
	var tree := _player.get_tree()
	for node in tree.get_nodes_in_group("companions"):
		if node is CollisionObject3D:
			exclude.append((node as CollisionObject3D).get_rid())
	for node in tree.get_nodes_in_group("former_companions"):
		if node is CollisionObject3D and node is NPC and (node as NPC).is_immune_to_player():
			exclude.append((node as CollisionObject3D).get_rid())
	return exclude


func _damage(target: Object, weapon: ItemDef, where: Vector3, share: float) -> void:
	var dtype := Combat.damage_type(weapon)
	var critical := Combat.is_critical(weapon, randf())
	var sneak := is_sneak_attack(_player, target)
	var power := Combat.attack_power(
		weapon, GameState.stats, GameState.attack_talent_multiplier(dtype), critical) * share
	if sneak:
		power *= Combat.sneak_multiplier(weapon, GameState.stats)
	power *= talent_power(dtype, sneak, _player.global_position.distance_to(where)) \
		* GameSettings.damage_mult("dealt")
	var applied: float = target.take_damage(dtype, power)
	GameState.combat_hit.emit(target, applied, critical, sneak)
	GameState.digestion.interrupt()
	if applied <= 0.0:
		return
	var machine := target is Enemy and not target is MutantDog
	var fx := ImpactEffects.of(_player)
	if fx != null:
		fx.wound(where, _camera.global_position.direction_to(where), machine,
			ImpactEffects.MELEE_STRENGTH if Combat.is_melee(weapon) else 1.0)
	_player.add_trauma(0.12 if Combat.is_melee(weapon) else 0.06)
	var material: StringName = &"metal" if machine else &"flesh"
	var audio := _player.get_node_or_null("/root/AudioDirector")
	if audio != null:
		audio.call("play_impact", material, where)


## Mal extra dels talents que depenen de com és l'atac i no només de l'arma.
static func talent_power(dtype: StringName, sneak: bool, distance: float) -> float:
	var power := 1.0
	if sneak and GameState.has_talent(Talent.COP_A_L_OMBRA):
		power *= Talent.SNEAK_MULT
	if dtype == Attribute.ROVELL and distance <= Talent.POINT_BLANK_RANGE \
			and GameState.has_talent(Talent.A_CREMAROBA):
		power *= Talent.POINT_BLANK_MULT
	return power


## Cert si `attacker` va ajupit i la víctima no se l'espera.
static func is_sneak_attack(attacker: Node, target: Object) -> bool:
	return attacker != null and attacker.has_method("is_crouching") \
		and bool(attacker.call("is_crouching")) \
		and target.has_method("is_unaware") and bool(target.call("is_unaware"))
