extends RefCounted
## Reaccions d'un `NPC` a un perill: fugir i amagar-se, aixecar les mans si
## l'encanonen, córrer sense rumb durant el brot o concentrar-se al voltant d'un
## cos.

const Barks := preload("res://scripts/combat_barks.gd")

## Velocitat mínima i màxima de la cursa de fuga. Cada NPC en tria una perquè
## la multitud no corri exactament igual.
const FLEE_SPEED_MIN := 4.2
const FLEE_SPEED_MAX := 5.6
## Distància a què el fugitiu ja es considera prou lluny del perill.
const FLEE_SAFE_DISTANCE := 13.0
## Temps màxim corrent abans d'amagar-se igualment, per si no troba mai un
## racó fora de la vista del jugador (sales tancades, passadissos llargs...).
const FLEE_RUN_TIMEOUT := 15.0
## Temps màxim amagat abans de reprendre la rutina encara que el jugador
## continuï a prop.
const FLEE_HIDE_MAX_TIME := 35.0
## Distància a partir de la qual el fugitiu deixa de sentir-se amenaçat i pot
## sortir de l'amagatall.
const FLEE_CALM_DISTANCE := 18.0
## Estona que cal mantenir-se allunyat abans de calmar-se (segons).
const FLEE_CALM_GRACE := 2.5
## Ensurt abans d'arrencar a córrer: cada un reacciona al seu temps.
const STARTLE_TIME := Vector2(0.12, 0.45)

## Encanonar algú pacífic: distància màxima, precisió de la mira (cosinus),
## segons apuntant abans que reaccioni i segons que tarda a abaixar les mans.
const GUNPOINT_RANGE := 7.0
const GUNPOINT_DOT := 0.988
const GUNPOINT_DELAY := 0.35
const GUNPOINT_RELAX := 1.6

var npc: NPC
var _gather_target := Vector3.ZERO
var _gather_route: Array = []
var _gather_i := 0
var _gather_speed := 4.5
var _gather_stop := 1.8
# Punt propi (fora de la fila) i punt a mirar un cop arribat.
var _gather_slot: Variant = null
var _gather_face := Vector3.ZERO
var _chaos_center := Vector3.ZERO
var _chaos_radius := 4.0
var _chaos_speed := 5.0
var _chaos_route: Array = []
var _chaos_route_i := 0
var _chaos_leg_t := 0.0
var _chaos_goal := Vector3.ZERO
var _chaos_goal_t := 0.0
var _chaos_wait := 0.0
var _chaos_wobble := 0.0
var _chaos_bounds := Rect2()
var _flee_threat := Vector3.ZERO
var _flee_speed := 4.8
var flee_run_t := 0.0
var flee_hide_t := 0.0
var flee_calm_t := 0.0
var _flee_wobble := 0.0
var _startle_t := 0.0
## Cert mentre té les mans enlaire.
var held_up := false
var _gunpoint_t := 0.0
var _relax_t := 0.0


func _init(owner_npc: NPC) -> void:
	npc = owner_npc


## Fa que l'NPC vagi cap a un punt (el cos d'un altre NPC) seguint una ruta de
## punts intermedis i s'hi quedi a prop mirant-lo. S'usa quan el Convidat
## Nerviós mor i la resta de convidats de la planta baixa s'hi acosten.
##
## `slot` permet donar a cada NPC el seu propi racó al voltant del cos (en lloc
## de fer-los convergir tots al mateix punt) i `face` és el punt que mirarà un
## cop aturat (per defecte, el mateix objectiu).
func gather_at(target: Vector3, route: Array = [], speed: float = 4.5, stop_distance: float = 1.8, slot: Variant = null, face: Variant = null) -> void:
	# Un esdeveniment pot arrencar l'NPC del llit si ja era a casa.
	npc._routine.wake_for_event()
	# La concentració pel brot té prioritat sobre qualsevol conversa ambiental.
	npc._interaction.convo_hold = false
	npc._interaction.convo_walk_target = null
	npc._interaction.convo_arrived = false
	npc._chaos_active = false
	npc._gather_active = true
	_gather_target = target
	_gather_slot = slot if slot is Vector3 else null
	_gather_face = face if face is Vector3 else target
	_gather_route = route.duplicate()
	_gather_i = 0
	_gather_speed = speed
	_gather_stop = stop_distance
	npc._wait_t = 0.0
	if npc._prompt != null:
		npc._prompt.visible = false


func gather_tick(delta: float) -> void:
	# Amb un diàleg obert s'aturen, però no pas quan el jugador només passa a prop.
	if npc._modal_open():
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		return

	var goal := _gather_target
	var stop := _gather_stop
	if _gather_i < _gather_route.size():
		var p = _gather_route[_gather_i]
		if p is Vector3:
			goal = p
		stop = 0.8
	elif _gather_slot is Vector3:
		goal = _gather_slot

	var to: Vector3 = goal - npc.global_position
	to.y = 0.0
	var dist: float = to.length()
	if dist <= stop:
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		if _gather_i < _gather_route.size():
			_gather_i += 1
		else:
			npc._face_target(_gather_face, delta)
		return

	var dir: Vector3 = to / dist
	npc.velocity.x = dir.x * _gather_speed
	npc.velocity.z = dir.z * _gather_speed
	var target_yaw := atan2(-dir.x, -dir.z)
	npc.rotation.y = lerp_angle(npc.rotation.y, target_yaw, minf(1.0, delta * 8.0))


## Corre sense rumb per una zona al voltant de `center` (el brot del virus).
##
## Primer segueix `route` (per sortir de la sala on és) i, un cop a la zona,
## tria punts aleatoris dins d'un radi: arrenca, gira, s'atura, mira el cos i
## torna a arrencar. `bounds` (Rect2 en XZ) retalla la zona per no ficar-se a
## les parets.
func panic_wander(center: Vector3, radius: float, speed: float, route: Array = [], bounds: Rect2 = Rect2()) -> void:
	if npc._dead:
		return
	npc._routine.wake_for_event()
	npc._interaction.convo_hold = false
	npc._interaction.convo_walk_target = null
	npc._interaction.convo_arrived = false
	npc._gather_active = false
	npc._chaos_active = true
	_chaos_center = center
	_chaos_radius = maxf(1.2, radius)
	_chaos_speed = maxf(1.0, speed)
	_chaos_route = route.duplicate()
	_chaos_route_i = 0
	_chaos_leg_t = 0.0
	_chaos_wait = randf_range(0.0, 0.35)
	_chaos_goal = npc.global_position
	_chaos_goal_t = 0.0
	_chaos_wobble = randf() * TAU
	_chaos_bounds = bounds
	npc._wait_t = 0.0
	if npc._prompt != null:
		npc._prompt.visible = false


func chaos_tick(delta: float) -> void:
	# Amb un diàleg obert s'aturen, però no pas quan el jugador només passa.
	if npc._modal_open():
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		return

	# Primer, arribar a la zona del brot seguint la ruta coneguda.
	if _chaos_route_i < _chaos_route.size():
		var p = _chaos_route[_chaos_route_i]
		_chaos_leg_t += delta
		if p is Vector3:
			var arrived := npc._step_towards(p, _chaos_speed, 0.9, delta)
			if arrived or _chaos_leg_t >= 9.0:
				_chaos_route_i += 1
				_chaos_leg_t = 0.0
			return
		_chaos_route_i += 1
		_chaos_leg_t = 0.0

	# Aturades curtes entre arrencades, mirant el cos o girant-se de cop.
	if _chaos_wait > 0.0:
		_chaos_wait -= delta
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		if randf() < 0.35:
			npc._face_target(_chaos_center, delta)
		return

	_chaos_goal_t -= delta
	var to: Vector3 = _chaos_goal - npc.global_position
	to.y = 0.0
	if to.length() < 0.7 or _chaos_goal_t <= 0.0:
		_pick_chaos_goal()
		return

	# Marxa erràtica: la direcció ondula lateralment mentre corre.
	var wobble := sin(Time.get_ticks_msec() / 1000.0 * 5.5 + _chaos_wobble) * 0.38
	var dir: Vector3 = to.normalized()
	var side := Vector3(-dir.z, 0.0, dir.x) * wobble
	npc.velocity.x = (dir.x + side.x) * _chaos_speed
	npc.velocity.z = (dir.z + side.z) * _chaos_speed
	npc._face_towards(_chaos_goal, delta, 9.0)


## Tria el següent punt de fuga: un lloc aleatori de la zona, sense cap ordre.
func _pick_chaos_goal() -> void:
	var ang := randf() * TAU
	var rad := _chaos_radius * randf_range(0.35, 1.0)
	_chaos_goal = _chaos_center + Vector3(cos(ang) * rad, 0.0, sin(ang) * rad)
	if _chaos_bounds.size.x > 0.0 and _chaos_bounds.size.y > 0.0:
		_chaos_goal.x = clampf(_chaos_goal.x, _chaos_bounds.position.x, _chaos_bounds.end.x)
		_chaos_goal.z = clampf(_chaos_goal.z, _chaos_bounds.position.y, _chaos_bounds.end.y)
	_chaos_goal_t = randf_range(1.4, 3.6)
	_chaos_wait = randf_range(0.05, 0.6)


## Comença a fugir del perill. L'usa `NpcPanic` quan el jugador ataca algú a
## prop. Els guàrdies i els NPC ja hostils no fugen: fan front. Si hi ha un
## esdeveniment scriptat en marxa (brot del virus), tampoc no l'interromp.
func flee_from_threat(threat_position: Vector3) -> void:
	if npc._dead or npc._hostile or npc.faction_guard or npc.panic_immune or npc._away:
		return
	# Els acompanyants del jugador no fugen d'ell: estan lluitant al seu costat.
	if npc.is_companion:
		return
	if npc._chaos_active or npc._gather_active:
		return
	# No fem sortir de casa un NPC que ja dorm: seria aparèixer de cop.
	if npc._sleeping or npc._going_home:
		return
	npc._routine.wake_for_event()
	npc._interaction.convo_hold = false
	npc._interaction.convo_walk_target = null
	npc._interaction.convo_arrived = false
	npc._fleeing = true
	npc._flee_hidden = false
	_flee_threat = threat_position
	_flee_speed = randf_range(FLEE_SPEED_MIN, FLEE_SPEED_MAX)
	flee_run_t = 0.0
	flee_hide_t = 0.0
	flee_calm_t = 0.0
	held_up = false
	_set_stance(&"")
	_startle_t = randf_range(STARTLE_TIME.x, STARTLE_TIME.y)
	if npc._animator != null:
		npc._animator.play_gesture(&"startle", _startle_t + 0.35)
	_flee_wobble = randf() * TAU
	npc._wait_t = 0.0
	npc.velocity.x = 0.0
	npc.velocity.z = 0.0
	npc._nav.reset()
	if npc._prompt != null:
		npc._prompt.visible = false
	if npc._name_label != null:
		npc._name_label.visible = false


## Deixa la por de cop per plantar cara: es redreça i abaixa les mans, sense
## tornar a la rutina. Qui es torna hostil amagat o encanonat ha de passar per aquí.
func drop_fear() -> void:
	npc._fleeing = false
	npc._flee_hidden = false
	held_up = false
	_gunpoint_t = 0.0
	_relax_t = 0.0
	_startle_t = 0.0
	flee_run_t = 0.0
	flee_hide_t = 0.0
	flee_calm_t = 0.0
	_set_stance(&"")
	if npc._animator != null:
		npc._animator.cancel_gesture()


## Deixa de fugir i torna a la rutina normal (patrulla, conversa...).
func calm_from_fear() -> void:
	if not npc._fleeing:
		return
	npc._fleeing = false
	npc._flee_hidden = false
	_set_stance(&"")
	flee_run_t = 0.0
	flee_hide_t = 0.0
	flee_calm_t = 0.0
	npc._nav.reset()
	npc.velocity.x = 0.0
	npc.velocity.z = 0.0
	npc._patrol_i = 0
	npc._wait_t = 0.0
	npc._routine.resume()
	if npc._prompt != null:
		npc._prompt.visible = (npc._player_nearby and not npc._away and not npc._going_home
			and npc.has_interaction()
			and not npc.is_talking()
			and not npc._gather_active
			and not npc._chaos_active)


## Corre allunyant-se del perill fins a perdre'l de vista o ser prou lluny. Un
## cop amagat, s'hi queda quiet mirant cap al perill fins que el jugador marxa
## o passa el temps màxim d'amagatall.
func flee_tick(delta: float) -> void:
	if npc._modal_open():
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		return
	var player := npc._player_node()
	if player != null:
		_flee_threat = player.global_position
	var to_threat: Vector3 = npc.global_position - _flee_threat
	to_threat.y = 0.0
	var dist := to_threat.length()
	if npc._flee_hidden:
		_flee_hidden_tick(delta, dist, player)
		return
	flee_run_t += delta
	if _startle_t > 0.0:
		_startle_t -= delta
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		npc._face_towards(_flee_threat, delta, 6.0)
		return
	# Si ja no et veu (paret, moble, cantonada) o és prou lluny, es para i
	# s'amaga. El temps límit evita que corri per sempre en un passadís.
	if dist >= FLEE_SAFE_DISTANCE or not npc.has_line_of_sight_to_player() \
			or flee_run_t >= FLEE_RUN_TIMEOUT:
		_begin_hiding()
		return
	var away: Vector3 = to_threat / dist if dist > 0.001 else Vector3.BACK
	# Balanceig lateral lleuger: la fuga ha de semblar desesperada, no un sprint
	# perfecte. `ChaseNavigation` s'encarrega d'esquivar parets i mobles.
	var wobble := sin(Time.get_ticks_msec() / 1000.0 * 5.0 + _flee_wobble) * 0.18
	away = away.rotated(Vector3.UP, wobble)
	npc._hostility.sync_nav()
	var move_dir := npc._nav.direction(away, delta)
	npc.velocity.x = move_dir.x * _flee_speed
	npc.velocity.z = move_dir.z * _flee_speed
	npc._face_towards(npc.global_position + move_dir, delta, 10.0)


func _begin_hiding() -> void:
	npc._flee_hidden = true
	_set_stance(&"cower")
	flee_hide_t = FLEE_HIDE_MAX_TIME
	flee_calm_t = 0.0
	npc.velocity.x = 0.0
	npc.velocity.z = 0.0
	npc._nav.reset()


func _flee_hidden_tick(delta: float, dist: float, player: Node3D) -> void:
	flee_hide_t -= delta
	npc.velocity.x = 0.0
	npc.velocity.z = 0.0
	# Espiant el perill des del racó, sense moure's.
	npc._face_towards(_flee_threat, delta, 2.0)
	var far := player == null or dist >= FLEE_CALM_DISTANCE
	if far:
		flee_calm_t += delta
	else:
		flee_calm_t = 0.0
	if flee_hide_t <= 0.0 or flee_calm_t >= FLEE_CALM_GRACE:
		calm_from_fear()


## Lloc que mira qui s'aplega al voltant d'un cos.
func gather_focus() -> Vector3:
	return _gather_face


# --- Mans enlaire --------------------------------------------------------------

## Si el jugador l'encanona de prop, s'atura amb les mans enlaire. Cert mentre
## dura. Els guàrdies i els hostils no s'espanten d'una arma.
func held_up_tick(delta: float) -> bool:
	if _is_at_gunpoint():
		_gunpoint_t += delta
		_relax_t = GUNPOINT_RELAX
	else:
		_gunpoint_t = 0.0
		_relax_t -= delta
	if not held_up:
		if _gunpoint_t < GUNPOINT_DELAY:
			return false
		held_up = true
		_set_stance(&"hands_up")
		Barks.say(npc, Barks.GUNPOINT)
	if _relax_t <= 0.0:
		_lower_hands()
		return false
	npc.velocity.x = 0.0
	npc.velocity.z = 0.0
	var player := npc._player_node()
	if player != null:
		npc._face_towards(player.global_position, delta, 5.0)
	return true


func _lower_hands() -> void:
	if held_up:
		held_up = false
		_set_stance(&"")


func _is_at_gunpoint() -> bool:
	if npc.faction_guard or npc.panic_immune or npc._gather_active or npc._chaos_active \
			or npc._sleeping or npc._going_home or npc._modal_open():
		return false
	var player := npc._player_node()
	if player == null or not player.has_method("is_aiming") or not player.call("is_aiming"):
		return false
	var chest := npc.global_position + Vector3.UP * 1.2
	if player.global_position.distance_to(npc.global_position) > GUNPOINT_RANGE:
		return false
	var camera := npc.get_viewport().get_camera_3d()
	if camera == null:
		return false
	var to := (chest - camera.global_position).normalized()
	return to.dot(-camera.global_basis.z) > GUNPOINT_DOT and npc.has_line_of_sight_to_player()


func _set_stance(stance: StringName) -> void:
	if npc._animator != null:
		npc._animator.set_stance(stance)
