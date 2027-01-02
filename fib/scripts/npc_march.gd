extends RefCounted
## Ordres de marxa d'un `NPC` que combat en grup (`NPC.march()`): avança per un
## camí fins al lloc que ha de prendre o guardar, lluita amb qui troba i, si li
## disparen de lluny, hi reacciona. Serveix igual per als hostils i per als
## acompanyants; com es lluita ho continua decidint `npc_tactics.gd`.
##
## El camí només va endavant: un punt que ja s'ha passat no es torna a trepitjar.

## Es dona un punt per fet a aquesta distància; l'últim, més de prop.
const PASS_DISTANCE := 2.2
const ARRIVE := 0.8
## Una colla que camina no es posa en fila índia: cadascú va una mica de costat.
const SIDE_STEP := 1.1
## Segons que dura la reacció a un tret, i fins on carrega contra qui l'ha fet.
const ALARM_TIME := 7.0
const CHARGE_RANGE := 34.0
## Sota el foc, qui no pot respondre avança corrent.
const SPRINT := 1.3
## Qui ataca no es queda a tirar de punta a punta: amb una arma llarga s'acosta fins aquí.
const PRESS := 16.0
## De lluny i sense arma que hi arribi, qui guarda un lloc es posa a cobert.
const COVER_REFRESH := 1.5

var npc: NPC
var route: Array[Vector3] = []
## Distància a què deixa de marxar per lluitar.
var engage := 15.0
## Fins on s'allunya del final del camí per perseguir algú (0: tant com calgui).
var leash := 0.0
var speed := 3.6
## Z a partir de la qual no persegueix ningú, tret del jugador. Una ordre nova no l'esborra.
var fence := INF
## Es replega: no lluita amb ningú fins que arriba al final del camí.
var withdrawing := false
var _next := 0
## S'ha allunyat massa del lloc que guarda i hi torna.
var _back := false
var _alarm := 0.0
var _cover: Variant = null
var _cover_left := 0.0


func _init(owner_npc: NPC) -> void:
	npc = owner_npc


func order(points: Array, p_engage := 15.0, p_leash := 0.0) -> void:
	route.assign(points)
	engage = p_engage
	leash = p_leash
	_next = 0
	_cover = null
	_back = false
	withdrawing = false


func cancel() -> void:
	route = []
	_alarm = 0.0


## On va ara mateix.
func next_point() -> Vector3:
	return route[mini(_next, route.size() - 1)]


func is_active() -> bool:
	return not route.is_empty()


func has_arrived() -> bool:
	return is_active() and _next >= route.size()


func goal() -> Vector3:
	return route[-1]


## Li acaben de tocar: durant uns segons va per qui ho ha fet.
func alarm(by_player: bool) -> void:
	if not is_active():
		return
	_alarm = ALARM_TIME
	if by_player and npc._hostile:
		npc._hostility.focus(npc._player_node(), ALARM_TIME * 0.5)


func is_alarmed() -> bool:
	return _alarm > 0.0


## Un tic. Cert si s'ha encarregat del moviment; fals si toca lluitar contra `target`.
func tick(delta: float, target: Node3D) -> bool:
	if not is_active():
		return false
	_alarm = maxf(0.0, _alarm - delta)
	_skip_passed()
	if has_arrived():
		withdrawing = false
	if target != null and not withdrawing and not _must_return() and not _is_fenced(target) and _should_fight(target):
		_cover = null
		return false
	npc._tactics.disengage()
	# Qui s'ha allunyat massa torna encara que li tirin: si no, de refugi en refugi se n'aniria cada cop més lluny.
	if _alarm > 0.0 and target != null and has_arrived() and not _back:
		return _keep_down(target, delta)
	if has_arrived():
		_hold(target, delta)
		return true
	var pace := speed * (SPRINT if _alarm > 0.0 else 1.0)
	var last := _next == route.size() - 1
	if _go(route[_next] if last else _beside(route[_next]), ARRIVE if last else PASS_DISTANCE, pace, delta):
		_next += 1
	return true


## Qui guarda un lloc es mou mentre lluita, però si se n'allunya massa hi torna abans de continuar.
func _must_return() -> bool:
	if leash <= 0.0 or not has_arrived():
		return false
	var away := npc.global_position.distance_to(goal())
	_back = away > leash * (0.5 if _back else 1.0)
	return _back


func _is_fenced(target: Node3D) -> bool:
	return not target.is_in_group("player") and maxf(target.global_position.z, npc.global_position.z) > fence


func _should_fight(target: Node3D) -> bool:
	var gap := npc.global_position.distance_to(target.global_position)
	var shoots: bool = npc._npc_combat != null and npc._npc_combat.is_ranged(npc.combat_weapon) \
		and gap <= npc.ranged_attack_range and npc._hostility.has_clear_shot_to(target)
	if leash > 0.0 and has_arrived():
		# Qui guarda un lloc dispara tan lluny com pot, però no el deixa.
		return shoots or (gap <= engage and target.global_position.distance_to(goal()) <= leash)
	return (shoots and gap <= PRESS) or gap <= (CHARGE_RANGE if _alarm > 0.0 else engage)


## Salta els punts del camí que ja han quedat enrere.
func _skip_passed() -> void:
	while _next < route.size() - 1:
		var leg := route[_next + 1] - route[_next]
		leg.y = 0.0
		var done := npc.global_position - route[_next]
		done.y = 0.0
		if leg.length_squared() > 0.01 and done.dot(leg.normalized()) <= 0.0:
			return
		_next += 1


func _beside(point: Vector3) -> Vector3:
	var way := point - npc.global_position
	way.y = 0.0
	if way.length() < PASS_DISTANCE * 1.5:
		return point
	var share := float(npc.get_instance_id() % 7) / 3.0 - 1.0
	return point + way.normalized().cross(Vector3.UP) * (SIDE_STEP * share)


func _hold(target: Node3D, delta: float) -> void:
	if not _go(goal(), ARRIVE, speed, delta):
		return
	if target != null:
		npc._face_towards(target.global_position, delta, 5.0)


## Al seu lloc i sota foc d'algú que no pot tocar: ajupit darrere del que trobi.
func _keep_down(target: Node3D, delta: float) -> bool:
	_cover_left -= delta
	if _cover_left <= 0.0:
		_cover_left = COVER_REFRESH
		_cover = npc._tactics.find_cover(target)
	var safe: bool = _cover == null or _go(_cover, 0.5, npc.chase_speed, delta)
	if safe:
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		npc._face_towards(target.global_position, delta, 6.0)
	if npc._animator != null:
		npc._animator.set_stance(&"crouch" if safe and _alarm > 0.5 else &"")
	return true


## Camina cap a un punt esquivant obstacles. Cert si ja hi és.
func _go(point: Vector3, stop: float, pace: float, delta: float) -> bool:
	var to := point - npc.global_position
	to.y = 0.0
	if to.length() <= stop:
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		npc._nav.reset()
		return true
	npc._hostility.sync_nav()
	npc._nav.target = null
	npc._nav.goal_distance = to.length()
	var dir := npc._nav.direction(to.normalized(), delta)
	npc.velocity.x = dir.x * pace
	npc.velocity.z = dir.z * pace
	npc._face_towards(npc.global_position + dir, delta, 8.0)
	return false
