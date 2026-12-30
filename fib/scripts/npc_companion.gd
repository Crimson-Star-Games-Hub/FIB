extends RefCounted
## `NPC` que acompanya el jugador: el segueix, l'atrapa si queda lluny i lluita
## contra els hostils.

## Distància a què l'acompanyant deixa de seguir el jugador.
const COMPANION_FOLLOW_STOP := 2.4
## Distància a què es deixa de caminar i es fa un catch-up al costat del jugador.
const COMPANION_CATCHUP_DISTANCE := 13.0
## Distància màxima perquè un acompanyant triï un hostil com a blanc.
const COMPANION_ENGAGE_RANGE := 38.0

var npc: NPC
## Estat intern del seguiment d'acompanyant.
var _companion_follow_speed := 5.0
var _companion_catchup_timer := 0.0
var _companion_nav_target: Node3D = null


func _init(owner_npc: NPC) -> void:
	npc = owner_npc


## Converteix l'NPC en acompanyant del jugador. Conserva el seu model, roba,
## armes i animacions; deixa de patrullar, de dormir i de mostrar prompt, i
## passa a seguir el jugador i a atacar els NPCs hostils.
func make_companion(team: StringName = &"player", essential: bool = false) -> void:
	if npc._dead or npc.is_companion:
		return
	npc._routine.wake_for_event()
	npc.is_companion = true
	npc.combat_team = team
	npc.essential_companion = essential
	npc._hostile = false
	npc._hostile_by_faction = false
	npc._fleeing = false
	npc._flee_hidden = false
	npc._sleeping = false
	npc._going_home = false
	npc._returning_to_post = false
	npc._interaction.convo_hold = false
	npc._interaction.convo_walk_target = null
	npc._gather_active = false
	npc._chaos_active = false
	npc.sleeps_at_night = false
	npc.faction_guard = false
	npc.patrol_route = []
	npc.velocity = Vector3.ZERO
	npc._nav.reset()
	npc._hostility.patrol_route_saved = []
	if npc._prompt != null:
		npc._prompt.visible = false
	npc.add_to_group("companions")
	npc._hostility.sync_combat_equipment()


## Deixa de ser acompanyant (per exemple en acabar l'assalt, per poder parlar
## amb Javier). Atura el combat, guarda l'arma i torna a mostrar el prompt.
func end_companion() -> void:
	if not npc.is_companion:
		return
	npc.is_companion = false
	npc.essential_companion = false
	npc.remove_from_group("companions")
	# Un acompanyant no pot quedar-se amb un estat de fugida o pànic heretat del
	# combat: en deixar de ser-ho ha de poder parlar amb el jugador a l'instant.
	npc._fleeing = false
	npc._flee_hidden = false
	npc._fear.flee_run_t = 0.0
	npc._fear.flee_hide_t = 0.0
	npc._fear.flee_calm_t = 0.0
	npc._hostility.combat_target = null
	npc.velocity = Vector3.ZERO
	_companion_nav_target = null
	npc._nav.reset()
	if npc._animator != null:
		npc._animator.set_aiming(false)
		npc._animator.set_talking(false)
		npc._animator.set_combat_ready(false)
	if npc._npc_combat != null:
		npc._npc_combat.equip(npc.combat_weapon, false)
	if npc._prompt != null:
		npc._prompt.visible = npc._player_nearby and npc.has_interaction() and not npc._dead


func companion_tick(delta: float) -> void:
	if npc._dead:
		return
	if npc._modal_open():
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		return
	npc._hostility.npc_attack_timer = maxf(0.0, npc._hostility.npc_attack_timer - delta)
	_companion_catchup_timer = maxf(0.0, _companion_catchup_timer - delta)
	var target := _nearest_hostile_npc()
	if target != null:
		_companion_combat_tick(target, delta)
		return
	_companion_follow_tick(delta)


func _nearest_hostile_npc() -> NPC:
	if not npc.is_inside_tree():
		return null
	var best: NPC = null
	var best_dist := COMPANION_ENGAGE_RANGE
	for node in npc.get_tree().get_nodes_in_group("npcs"):
		var other := node as NPC
		if other == null or other == npc or other.is_dead() or other.is_companion:
			continue
		if other.is_away() or not other.is_hostile():
			continue
		if absf(other.global_position.y - npc.global_position.y) > NPC.COMPANION_CATCHUP_HEIGHT:
			continue
		var d := npc.global_position.distance_to(other.global_position)
		if d < best_dist and npc._hostility.has_clear_shot_to(other):
			best_dist = d
			best = other
	return best


func _companion_combat_tick(target: NPC, delta: float) -> void:
	var to: Vector3 = target.global_position - npc.global_position
	to.y = 0.0
	var dist := to.length()
	var desired: Vector3 = to / dist if dist > 0.001 else Vector3.FORWARD
	var ranged: bool = npc._npc_combat != null and npc._npc_combat.is_ranged(npc.combat_weapon)
	var reach := npc.attack_range
	if npc._npc_combat != null:
		reach = npc._npc_combat.attack_reach(npc.attack_range, npc.ranged_attack_range, npc.combat_weapon)
	var clear_shot := npc._hostility.has_clear_shot_to(target)
	var should_move := dist > reach
	if not clear_shot and dist > 0.5:
		should_move = true
	if should_move:
		npc._hostility.sync_nav(target)
		var move_dir := npc._nav.direction(desired, delta)
		npc.velocity.x = move_dir.x * npc.chase_speed
		npc.velocity.z = move_dir.z * npc.chase_speed
		if absf(desired.angle_to(move_dir)) > deg_to_rad(45.0):
			desired = move_dir
	else:
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		npc._nav.reset()
		if npc._hostility.npc_attack_timer <= 0.0 and clear_shot:
			npc._hostility.npc_attack_timer = npc.attack_cooldown
			npc._hostility.perform_combat_attack(target)
	if dist > 0.05:
		npc.rotation.y = lerp_angle(npc.rotation.y, atan2(-desired.x, -desired.z), minf(1.0, delta * 8.0))


func _companion_follow_tick(delta: float) -> void:
	var player := npc._player_node()
	if player == null:
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		return
	var to: Vector3 = player.global_position - npc.global_position
	var flat := Vector3(to.x, 0.0, to.z)
	var dist := flat.length()
	var height_diff := absf(player.global_position.y - npc.global_position.y)
	if height_diff > NPC.COMPANION_CATCHUP_HEIGHT or dist > COMPANION_CATCHUP_DISTANCE:
		if _companion_catchup_timer <= 0.0:
			_companion_catch_up(player)
			_companion_catchup_timer = 0.8
		return
	if dist <= COMPANION_FOLLOW_STOP:
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		npc._nav.reset()
		return
	var desired: Vector3 = flat / dist
	npc._hostility.sync_nav(player)
	var move_dir := npc._nav.direction(desired, delta)
	npc.velocity.x = move_dir.x * _companion_follow_speed
	npc.velocity.z = move_dir.z * _companion_follow_speed
	if absf(desired.angle_to(move_dir)) > deg_to_rad(45.0):
		desired = move_dir
	if dist > 0.05:
		npc.rotation.y = lerp_angle(npc.rotation.y, atan2(-desired.x, -desired.z), minf(1.0, delta * 8.0))


## Col·loca l'acompanyant en un punt lliure al costat del jugador quan s'ha
## quedat enrere o ha canviat de planta (les escales no tenen navmesh).
func _companion_catch_up(player: Node3D) -> void:
	var basis := player.global_transform.basis
	var candidates: Array[Vector3] = [
		player.global_position + basis.z * 1.25 + basis.x * 0.75,
		player.global_position + basis.z * 1.25 - basis.x * 0.75,
		player.global_position + basis.z * 1.8,
		player.global_position,
	]
	var chosen: Vector3 = candidates[0]
	for raw in candidates:
		var p: Vector3 = raw as Vector3
		if _companion_point_is_free(p, player):
			chosen = p
			break
	npc.global_position = chosen
	npc.velocity = Vector3.ZERO
	npc._nav.reset()


func _companion_point_is_free(point: Vector3, player: Node3D) -> bool:
	if not npc.is_inside_tree():
		return true
	var space := npc.get_world_3d().direct_space_state
	if space == null:
		return true
	var shape := SphereShape3D.new()
	shape.radius = 0.32
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis(), point + Vector3(0.0, 0.6, 0.0))
	query.collision_mask = 1
	var exclude: Array[RID] = [npc.get_rid()]
	if player is CollisionObject3D:
		exclude.append((player as CollisionObject3D).get_rid())
	query.exclude = exclude
	return space.intersect_shape(query, 1).is_empty()
