extends RefCounted
## Com lluita un `MutantBear`. Tot el que fa s'anuncia:
##   - **Rugit**: quan et troba s'alça dret i rugeix. És el temps que tens per triar.
##   - **Càrrega**: de lluny es llança en línia recta i gairebé no pot girar. Si no et toca, passa de llarg i
##     li costa refer-se: és quan s'hi pot tornar.
##   - **Urpada**: de prop es tira enrere i alça la pota abans de colpejar.

enum State { CHASE, ROAR, CHARGE, SWIPE, SPENT }

const ROAR_TIME := 2.5
const SWIPE_TIME := 0.50
const SWIPE_STEP := 2.2
const SWIPE_LEEWAY := 0.5
const SWIPE_DOT := 0.30
const SWIPE_TURN := 2.6
## Descans entre urpades.
const SWIPE_REST := 1.15
const CHARGE_FROM := 6.0
const CHARGE_TO := 20.0
const CHARGE_SPEED := 9.6
const CHARGE_MAX_TIME := 2.6
## Metres que segueix de llarg quan ja no et té al davant.
const OVERSHOOT := 3.0
const CHARGE_TURN := 0.55
const CHARGE_HIT := 2.0
const CHARGE_DAMAGE := 1.4
const CHARGE_COOLDOWN := 5.0
## Refer-se d'una càrrega que no ha tocat ningú.
const SPENT_TIME := 1.7
const TURN := 5.0

var bear: Enemy
var state := State.CHASE
var _time := 0.0
var _roared := false
var _charge_wait := 0.0
var _way := Vector3.FORWARD
var _past := 0.0


func _init(owner_bear: Enemy) -> void:
	bear = owner_bear


## Et perd: la pròxima vegada que et trobi tornarà a rugir.
func leave() -> void:
	state = State.CHASE
	_roared = false


## Un tic de combat. Cert si ja s'ha mogut; fals si toca perseguir de dret, que ho fa `Enemy`.
func tick(delta: float, ahead: Vector3, dist: float, level: bool) -> bool:
	_charge_wait = maxf(0.0, _charge_wait - delta)
	_time -= delta
	match state:
		State.ROAR:
			bear.slide(ahead, 0.0, delta)
			bear.turn_towards(ahead, TURN * delta)
		State.SWIPE:
			bear.slide(ahead, SWIPE_STEP if dist > bear.attack_range * 0.7 else 0.0, delta)
			bear.turn_towards(ahead, SWIPE_TURN * delta)
			if _time <= 0.0:
				_land_swipe(ahead, dist, level)
			return true
		State.CHARGE:
			_charge(delta, ahead, dist, level)
			return true
		State.SPENT:
			bear.slide(ahead, 0.0, delta)
		State.CHASE:
			return _choose(ahead, dist, level)
	if _time <= 0.0:
		state = State.CHASE
	return true


func _choose(ahead: Vector3, dist: float, level: bool) -> bool:
	if not _roared:
		_roared = true
		_enter(State.ROAR, ROAR_TIME)
		bear.call("show_roar")
		return true
	if level and _charge_wait <= 0.0 and dist > CHARGE_FROM and dist < CHARGE_TO \
			and bear.faces(ahead, dist, 0.85) and bear.has_line_of_sight_to_player() and _clear_way(ahead, dist):
		_way = ahead
		_past = 0.0
		_enter(State.CHARGE, CHARGE_MAX_TIME)
		bear.call("show_charge")
		return true
	return false


func _charge(delta: float, ahead: Vector3, dist: float, level: bool) -> void:
	if ahead.dot(_way) > 0.2:
		_way = _way.slerp(ahead, minf(1.0, CHARGE_TURN * delta)).normalized()
	else:
		_past += CHARGE_SPEED * delta
	var before := bear.global_position
	bear.slide(_way, CHARGE_SPEED, delta)
	bear.turn_towards(_way, 12.0 * delta)
	var hit := level and dist <= CHARGE_HIT and ahead.dot(_way) > 0.2
	if hit:
		bear.call("land_charge", CHARGE_DAMAGE)
	# Un mur o un cotxe també l'atura.
	var stuck := before.distance_to(bear.global_position) < CHARGE_SPEED * delta * 0.25
	if hit or stuck or _past > OVERSHOOT or _time <= 0.0:
		_charge_wait = CHARGE_COOLDOWN
		_enter(State.SPENT, SPENT_TIME * (0.45 if hit else 1.0))


func begin_swipe() -> void:
	_enter(State.SWIPE, SWIPE_TIME)


func _land_swipe(ahead: Vector3, dist: float, level: bool) -> void:
	_enter(State.SPENT, SWIPE_REST * 0.5)
	if level and dist <= bear.attack_range + SWIPE_LEEWAY and bear.faces(ahead, dist, SWIPE_DOT) \
			and bear.has_line_of_sight_to_player():
		bear.connect_attack()


## Res sòlid entremig a l'alçada del pit: no carrega contra un camió.
func _clear_way(ahead: Vector3, dist: float) -> bool:
	var side := Vector3(-ahead.z, 0.0, ahead.x) * 0.55
	for offset: Vector3 in [side, -side]:
		var from := bear.global_position + Vector3.UP * 0.6 + offset
		var query := PhysicsRayQueryParameters3D.create(from, from + ahead * maxf(dist - 0.6, 0.1), 1, [bear.get_rid()])
		var hit := bear.get_world_3d().direct_space_state.intersect_ray(query)
		if not hit.is_empty() and not (hit["collider"] as Node).is_in_group("player"):
			return false
	return true


func _enter(next: State, seconds: float) -> void:
	state = next
	_time = seconds
