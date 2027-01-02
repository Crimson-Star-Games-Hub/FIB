extends RefCounted
## Com lluita un `NPC` un cop té blanc: s'acosta, espera torn, rodeja, colpeja
## amb preavís, dispara des d'una bona distància i es cobreix per recarregar.
## Serveix igual per als hostils (`npc_hostility.gd`) i per als acompanyants.
##
## Els torns els reparteix `combat_director.gd`; el camí, `ChaseNavigation`.

const Director := preload("res://scripts/combat_director.gd")
const Barks := preload("res://scripts/combat_barks.gd")

# --- Cos a cos ----------------------------------------------------------------
## Distància a què esperen els qui no tenen torn, i marge abans de reaccionar.
const WAIT_RADIUS := 3.3
const WAIT_MARGIN := 0.9
const CIRCLE_SPEED := 1.35
## Angle (radians) que es deixen els uns als altres al voltant del blanc.
const SPACING := 0.95
## Atacs seguits abans de cedir el torn si n'hi ha d'altres esperant, i descans.
const TURN_ATTACKS := 2
const TURN_REST := 1.6
## Mentre arma el cop encara avança, però menys: recular a temps el fa fallar.
const LUNGE_FACTOR := 0.75
const LUNGE_STOP := 1.0
## Marge d'abast i d'angle quan el cop arriba.
const STRIKE_LEEWAY := 0.45
const STRIKE_DOT := 0.25
## No arrenca cap cop fins que no el té de cara.
const START_DOT := 0.7
## Un cop bloquejat el deixa descol·locat aquests segons de més.
const BLOCKED_PENALTY := 0.45

# --- A distància --------------------------------------------------------------
## Segons apuntant abans del primer tret.
const AIM_TIME := 0.45
## Variació de l'espera entre trets, perquè un grup no dispari alhora.
const COOLDOWN_JITTER := 0.14
## Més a prop d'això, recula sense deixar d'apuntar.
const KEEP_AWAY := 4.0
const BACK_SPEED := 2.0
const STRAFE_SPEED := 1.7
const PLANT_TIME := Vector2(1.1, 2.4)
const STRAFE_TIME := Vector2(0.6, 1.3)
## Trets abans de recarregar i segons que triga.
const MAGAZINE := {&"pistola_plom": 8, &"pistola_casolana": 6, &"escopeta_rovell": 4, &"arc_voltage": 6, &"mauser_m43": 5}
const RELOAD_TIME := {&"pistola_plom": 1.9, &"pistola_casolana": 2.3, &"escopeta_rovell": 2.6, &"arc_voltage": 2.0}
const DEFAULT_MAGAZINE := 6
const DEFAULT_RELOAD := 2.0

# --- Coberta ------------------------------------------------------------------
const COVER_DIRECTIONS := 12
const COVER_DISTANCES: Array[float] = [2.2, 4.2]
const COVER_HEIGHT := 0.9
const COVER_EYES := 1.6
const COVER_ARRIVE := 0.45

# --- Encaixar cops --------------------------------------------------------------
## Part de la vida que ha de treure un cop per tallar-li l'atac, i segons que
## passen abans que un altre cop ho pugui tornar a fer.
const STAGGER_SHARE := 0.12
## Vida per sota de la qual es queixa.
const HURT_SHARE := 0.4
const STAGGER_TIME := 0.45
const POISE_TIME := 2.2

var npc: NPC
var rounds := -1
var _target: Node3D = null
var _strike_left := -1.0
var _strike_target: Node3D = null
var _attacks := 0
var _rest := 0.0
var _side := 1.0
var _side_left := 0.0
var _aimed := 0.0
var _strafing := false
var _step_left := 0.0
var _reload_left := 0.0
var _cover: Variant = null
var _stagger := 0.0
var _poise := 0.0


func _init(owner_npc: NPC) -> void:
	npc = owner_npc
	_side = 1.0 if npc.get_instance_id() % 2 == 0 else -1.0


## Cert mentre arma un cop o l'acaba de clavar.
func is_striking() -> bool:
	return _strike_left >= 0.0


func is_reloading() -> bool:
	return _reload_left > 0.0


func target() -> Node3D:
	return _target


## Encara vol el torn contra `who`? Ho pregunta `CombatDirector`.
func _still_fights(who: Node3D) -> bool:
	return not npc._dead and _target == who \
		and (npc._hostile or npc.is_companion or npc._hostility.in_faction_combat())


## Deixa el combat: ni torn, ni cop a mitges, ni mirada fixa.
func disengage() -> void:
	if _target == null and not is_striking():
		return
	if _target != null:
		Director.release(Director.STRIKE, _target, npc)
		Director.release(Director.ENGAGED, _target, npc)
	_target = null
	_strike_left = -1.0
	_cover = null
	_reload_left = 0.0
	_aimed = 0.0
	if npc._animator != null:
		npc._animator.cancel_attack()
		npc._animator.look_at_point(null)
		npc._animator.aim_at_point(null)
		npc._animator.set_stance(&"")


## Un tic de combat contra `who`: decideix el moviment, l'atac i cap on mira.
func fight(who: Node3D, delta: float) -> void:
	if who != _target:
		disengage()
		_target = who
		Director.claim(Director.ENGAGED, who, npc, _still_fights, 99)
	_rest = maxf(0.0, _rest - delta)
	_poise = maxf(0.0, _poise - delta)
	_side_left -= delta
	_strike_tick(delta)
	if _target == null:
		return
	var to := who.global_position - npc.global_position
	var height := absf(to.y)
	to.y = 0.0
	var dist := to.length()
	var ahead := to / dist if dist > 0.001 else Vector3.FORWARD
	_watch(who)
	if _stagger > 0.0:
		_stagger -= delta
		_walk(-ahead, 0.7)
	elif is_striking():
		_walk(ahead, npc.chase_speed * LUNGE_FACTOR if dist > LUNGE_STOP else 0.0)
	elif _is_ranged():
		ahead = _shoot(who, ahead, dist, delta)
	else:
		ahead = _brawl(who, ahead, dist, height, delta)
	if dist > 0.05 and npc._nav.detour_timer <= 0.0 or is_striking():
		_turn_to(ahead, delta * (4.5 if is_striking() else 8.0))


func _is_ranged() -> bool:
	return npc._npc_combat != null and npc._npc_combat.is_ranged(npc.combat_weapon)


func _reach() -> float:
	if npc._npc_combat == null:
		return npc.attack_range
	return npc._npc_combat.attack_reach(npc.attack_range, npc.ranged_attack_range, npc.combat_weapon)


# --- Cos a cos ----------------------------------------------------------------

func _brawl(who: Node3D, ahead: Vector3, dist: float, height: float, delta: float) -> Vector3:
	var clear := npc._hostility.has_clear_shot_to(who)
	var level := height <= npc._hostility.MELEE_HEIGHT_TOLERANCE
	var reach := _reach()
	var turn := _rest <= 0.0 and Director.claim(Director.STRIKE, who, npc, _still_fights)
	if not turn and clear and level and dist < WAIT_RADIUS + WAIT_MARGIN:
		_circle(who, ahead, dist)
		return ahead
	if dist > reach or not level or (not clear and dist > 0.5):
		return _approach(who, ahead, delta)
	npc._nav.reset()
	_walk(ahead, 0.0)
	if npc._hostility.npc_attack_timer <= 0.0 and clear and level \
			and _facing(ahead) > START_DOT:
		npc._hostility.npc_attack_timer = npc.attack_cooldown
		npc._hostility.perform_combat_attack(who)
		_attacks += 1
		if _attacks >= TURN_ATTACKS and Director.others(who, npc).size() >= Director.MAX_STRIKERS:
			_attacks = 0
			_rest = TURN_REST + npc.attack_cooldown * 0.5
			Director.release(Director.STRIKE, who, npc)
	return ahead


## Rodeja el blanc a distància, sense amuntegar-se amb els altres.
func _circle(who: Node3D, ahead: Vector3, dist: float) -> void:
	npc._nav.reset()
	var side := Director.open_side(who, npc, SPACING)
	if side != 0.0:
		_side = side
	elif _side_left <= 0.0:
		_side_left = randf_range(2.0, 4.0)
		_side = -_side if randf() < 0.5 else _side
	# Girar al voltant del blanc en el sentit que fa créixer l'angle és anar
	# cap a la seva esquerra vista des d'aquí.
	var around := Vector3(-ahead.z, 0.0, ahead.x) * _side
	npc._hostility.sync_nav(who)
	if npc._nav.clearance(around) < 0.8:
		_side = -_side
		_side_left = 2.0
		around = Vector3.ZERO
	var closer := clampf(dist - WAIT_RADIUS, -1.0, 1.0)
	var move := around * CIRCLE_SPEED + ahead * closer * 1.9
	npc.velocity.x = move.x
	npc.velocity.z = move.z


# --- Cops ---------------------------------------------------------------------

## Comença un cop: el mal arribarà quan l'animació connecti.
func begin_strike(who: Node3D) -> void:
	_strike_target = who
	_strike_left = npc._animator.time_to_impact() if npc._animator != null else 0.0
	if _strike_left <= 0.0:
		_land_strike()


func _strike_tick(delta: float) -> void:
	if _strike_left < 0.0:
		return
	_strike_left -= delta
	if _strike_left <= 0.0:
		_land_strike()


func _land_strike() -> void:
	var who := _strike_target
	_strike_left = -1.0
	_strike_target = null
	if who == null or not is_instance_valid(who) or not _connects(who):
		return
	npc._hostility.deal_damage(who)
	var gs := npc._game_state()
	if who.is_in_group("player") and gs != null and bool(gs.get("blocking")):
		npc._hostility.npc_attack_timer += BLOCKED_PENALTY
		if npc._animator != null:
			npc._animator.play_hit(Attribute.VIOLENCIA, Vector3.BACK, 0.6)


func _connects(who: Node3D) -> bool:
	var to := who.global_position - npc.global_position
	if absf(to.y) > npc._hostility.MELEE_HEIGHT_TOLERANCE:
		return false
	to.y = 0.0
	if to.length() > _reach() + STRIKE_LEEWAY:
		return false
	return (to.length() < 0.6 or _facing(to.normalized()) > STRIKE_DOT) \
		and npc._hostility.has_clear_shot_to(who)


func _facing(dir: Vector3) -> float:
	return dir.dot(-npc.global_basis.z)


## Rep un cop: si és fort, li talla l'atac.
func on_hit(applied: float) -> void:
	if npc.health != null and npc.health.current_hp() < npc.max_hp * HURT_SHARE:
		Barks.say(npc, Barks.HURT)
	_aimed = minf(_aimed, AIM_TIME * 0.4)
	if _poise > 0.0 or applied < npc.max_hp * STAGGER_SHARE:
		return
	_poise = POISE_TIME
	_stagger = STAGGER_TIME
	_strike_left = -1.0
	_strike_target = null
	npc._hostility.npc_attack_timer = maxf(npc._hostility.npc_attack_timer, STAGGER_TIME + 0.2)
	if npc._animator != null:
		npc._animator.cancel_attack()


# --- Armes de foc -------------------------------------------------------------

func _shoot(who: Node3D, ahead: Vector3, dist: float, delta: float) -> Vector3:
	if rounds < 0:
		rounds = MAGAZINE.get(npc.combat_weapon, DEFAULT_MAGAZINE)
	if _reload_left > 0.0:
		return _reload(who, ahead, dist, delta)
	if rounds == 0:
		_begin_reload(who)
		return ahead
	var blocker := npc._hostility.shot_blocker(who)
	if dist > _reach() or (blocker != null and not blocker is NPC):
		_aimed = 0.0
		_set_aiming(dist < _reach() * 1.4)
		return _approach(who, ahead, delta)
	npc._nav.reset()
	_set_aiming(true)
	_aimed += delta
	_reposition(who, ahead, dist, blocker != null, delta)
	if _aimed >= AIM_TIME and npc._hostility.npc_attack_timer <= 0.0 and blocker == null:
		npc._hostility.npc_attack_timer = npc.attack_cooldown \
			* randf_range(1.0 - COOLDOWN_JITTER, 1.0 + COOLDOWN_JITTER)
		rounds -= 1
		npc._hostility.perform_combat_attack(who)
	return ahead


## Entre tret i tret canvia de lloc: recula si el tens a sobre i, si no, alterna
## estones plantat amb passes de costat. Amb un company al mig, en surt.
func _reposition(who: Node3D, ahead: Vector3, dist: float, blocked: bool, delta: float) -> void:
	npc._hostility.sync_nav(who)
	if dist < KEEP_AWAY and npc._nav.clearance(-ahead) > 1.2:
		_walk(-ahead, BACK_SPEED)
		return
	_step_left -= delta
	if _step_left <= 0.0:
		_strafing = not _strafing
		var span := STRAFE_TIME if _strafing else PLANT_TIME
		_step_left = randf_range(span.x, span.y)
		var side := Director.open_side(who, npc, SPACING)
		_side = side if side != 0.0 else (-1.0 if randf() < 0.5 else 1.0)
	if not _strafing and not blocked:
		_walk(ahead, 0.0)
		return
	var around := Vector3(-ahead.z, 0.0, ahead.x) * _side
	if npc._nav.clearance(around) < 0.9:
		_side = -_side
		_walk(ahead, 0.0)
		return
	_walk(around, STRAFE_SPEED)


func _begin_reload(who: Node3D) -> void:
	_reload_left = RELOAD_TIME.get(npc.combat_weapon, DEFAULT_RELOAD)
	_aimed = 0.0
	_cover = find_cover(who)
	_set_aiming(false)
	if npc._animator != null:
		npc._animator.play_reload(_reload_left)
	if npc._npc_combat != null:
		npc._npc_combat.play_reload(npc.combat_weapon)
	Barks.say(npc, Barks.RELOAD)


func _reload(who: Node3D, ahead: Vector3, dist: float, delta: float) -> Vector3:
	_reload_left -= delta
	if _reload_left <= 0.0:
		rounds = MAGAZINE.get(npc.combat_weapon, DEFAULT_MAGAZINE)
		_cover = null
		_crouch(false)
		return ahead
	if _cover is Vector3:
		var to: Vector3 = _cover - npc.global_position
		to.y = 0.0
		if to.length() <= COVER_ARRIVE:
			_walk(ahead, 0.0)
			_crouch(true)
			return ahead
		npc._hostility.sync_nav()
		npc._nav.target = null
		npc._nav.goal_distance = to.length()
		var dir := npc._nav.direction(to.normalized(), delta)
		_walk(dir, npc.chase_speed)
		return dir
	# Sense on amagar-se, recarrega reculant.
	npc._hostility.sync_nav(who)
	var back := dist < _reach() * 0.8 and npc._nav.clearance(-ahead) > 1.2
	_walk(-ahead, BACK_SPEED if back else 0.0)
	return ahead


## Lloc proper on una paret o un moble el tapa del blanc, o null.
func find_cover(who: Node3D) -> Variant:
	if not npc.is_inside_tree():
		return null
	var space := npc.get_world_3d().direct_space_state
	var eyes := who.global_position + Vector3.UP * COVER_EYES
	var skip: Array[RID] = [npc.get_rid()]
	if who is CollisionObject3D:
		skip.append((who as CollisionObject3D).get_rid())
	var up := Vector3.UP * COVER_HEIGHT
	for distance in COVER_DISTANCES:
		var best: Variant = null
		var best_away := 0.0
		for i in COVER_DIRECTIONS:
			var spot := npc.global_position \
				+ Vector3.BACK.rotated(Vector3.UP, TAU * i / COVER_DIRECTIONS) * distance
			var away := spot.distance_to(who.global_position)
			if away < KEEP_AWAY or away <= best_away:
				continue
			if _hits(space, npc.global_position + up, spot + up, skip) \
					or not _hits(space, eyes, spot + up, skip):
				continue
			best = spot
			best_away = away
		if best != null:
			return best
	return null


static func _hits(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3,
		skip: Array[RID]) -> bool:
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1, skip))
	return hit.get("collider") is StaticBody3D


# --- Cos ----------------------------------------------------------------------

func _approach(who: Node3D, ahead: Vector3, delta: float) -> Vector3:
	npc._hostility.sync_nav(who)
	var dir := npc._nav.direction(ahead, delta)
	_walk(dir, npc.chase_speed)
	# Mentre rodeja un obstacle mira cap on camina; en línia recta, el blanc.
	return dir if absf(ahead.angle_to(dir)) > deg_to_rad(45.0) else ahead


func _walk(dir: Vector3, speed: float) -> void:
	npc.velocity.x = dir.x * speed
	npc.velocity.z = dir.z * speed


func _turn_to(dir: Vector3, amount: float) -> void:
	npc.rotation.y = lerp_angle(npc.rotation.y, atan2(-dir.x, -dir.z), minf(1.0, amount))


func _set_aiming(on: bool) -> void:
	if npc._animator != null and npc._animator.is_aiming() != on:
		npc._animator.set_aiming(on)


func _crouch(on: bool) -> void:
	if npc._animator != null:
		npc._animator.set_stance(&"crouch" if on else &"")


func _watch(who: Node3D) -> void:
	if npc._animator == null:
		return
	var crouched := who.is_in_group("player") and npc._hostility.player_is_crouching()
	npc._animator.look_at_point(who.global_position + Vector3.UP * (1.0 if crouched else 1.55))
	npc._animator.aim_at_point(who.global_position + Vector3.UP * (0.8 if crouched else 1.25))
