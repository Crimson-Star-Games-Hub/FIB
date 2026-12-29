extends RefCounted
## Seient d'un `NPC`: arribar a un banc pel davant, asseure-s'hi encarat bé i
## aixecar-se sense travessar-lo. Només s'activa si la franja de rutina porta
## `"bench": true`; `position` i `yaw` són llavors els del banc.
##
## Assegut, l'NPC no passa per la física: seu dins la col·lisió del banc i
## `move_and_slide` l'expulsaria.

const CharacterAnimatorScript := preload("res://scripts/character_animator.gd")

## Distància entre el banc i el punt on l'NPC s'hi gira per seure.
const FRONT_DISTANCE := 0.95
## Distància lateral per vorejar el banc venint o marxant pel darrere.
const SIDE_DISTANCE := 1.7
## Distància per donar per assolit un punt del voltant del banc.
const WAYPOINT_REACH := 0.3
## Volum amb què es comprova si un costat del banc és lliure.
const PROBE_RADIUS := 0.4
const PROBE_HEIGHT := 0.8
const PROBE_LENGTH := 5.0
## Segons que triga a seure o a aixecar-se.
const GLIDE_TIME := 0.7
## Alçada del maluc assegut respecte de la base del banc: el llistó de RB_Bench
## és a 0,54 m i el cos hi reposa a sobre.
const HIP_HEIGHT := 0.63
## Si s'acaba el temps de camí, distància màxima a què encara s'hi asseu.
const LATE_REACH := 3.0

enum State { STANDING, SITTING_DOWN, SEATED, STANDING_UP }

var npc: NPC
## Cert si la franja actual de la rutina és un banc.
var wanted := false
var _state := State.STANDING
## Base del banc i posició de l'NPC quan hi seu.
var _floor := Vector3.ZERO
var _seat := Vector3.ZERO
var _yaw := 0.0
var _from := Vector3.ZERO
var _from_yaw := 0.0
var _t := 0.0
## Punts que falten per vorejar el banc abans d'anar al destí.
var _detour: Array[Vector3] = []


func _init(owner_npc: NPC) -> void:
	npc = owner_npc


func is_seated() -> bool:
	return _state == State.SEATED


## Cert mentre el banc controla la posició de l'NPC (seure, assegut, aixecar-se).
func is_in_control() -> bool:
	return _state != State.STANDING


## Direcció cap on mira un seient (el mateix conveni que els NPCs: -Z).
static func forward(yaw: float) -> Vector3:
	return Vector3(-sin(yaw), 0.0, -cos(yaw))


## Punts per anar de davant del banc fins a `other` sense travessar-lo, del més
## proper al seient al més llunyà. Amb `flip`, el voreja per l'altre costat.
static func points_around(seat: Vector3, yaw: float, other: Vector3,
		flip := false) -> Array[Vector3]:
	var ahead := forward(yaw)
	var right := Vector3(-ahead.z, 0.0, ahead.x)
	var points: Array[Vector3] = [seat + ahead * FRONT_DISTANCE]
	var to := other - seat
	if to.dot(ahead) < FRONT_DISTANCE * 0.5:
		var on_right := (to.dot(right) >= 0.0) != flip
		var side := right * (SIDE_DISTANCE if on_right else -SIDE_DISTANCE)
		points.append(points[0] + side)
		points.append(seat + side - ahead * FRONT_DISTANCE)
	return points


## L'escena comença en una franja de banc: l'NPC ja hi apareix assegut.
func start_seated(seat: Vector3, yaw: float) -> void:
	_set_seat(seat, yaw)
	_detour.clear()
	npc.global_position = _seat
	npc.rotation.y = _yaw
	_state = State.SEATED


## Prepara el camí fins al banc de la franja actual, entrant-hi pel davant.
func plan_arrival(seat: Vector3, yaw: float) -> void:
	_set_seat(seat, yaw)
	var points := _free_points_around(npc.global_position)
	points.reverse()
	_detour.append_array(points)


## Punt cap on ha de caminar ara mateix per arribar a `target`.
func next_point(target: Vector3) -> Vector3:
	while not _detour.is_empty():
		var to := _detour[0] - npc.global_position
		to.y = 0.0
		if to.length() > WAYPOINT_REACH:
			return _detour[0]
		_detour.pop_front()
	return target


func has_detour() -> bool:
	return not _detour.is_empty()


## Ha arribat davant del banc (o s'ha acabat el temps): s'hi asseu.
func arrive() -> void:
	_detour.clear()
	var to := _seat - npc.global_position
	to.y = 0.0
	if to.length() <= LATE_REACH:
		_begin(State.SITTING_DOWN)


## Avança el seient. Retorna cert mentre l'NPC no ha de caminar ni moure's.
func tick(delta: float) -> bool:
	if _state == State.STANDING:
		# Si una conversa o un ensurt l'ha fet aixecar, després hi torna.
		if _should_stay():
			npc._routine.start_return_to_post()
		return false
	npc.velocity = Vector3.ZERO
	npc._push_velocity = Vector3.ZERO
	if _state != State.STANDING_UP and not _should_stay():
		_begin(State.STANDING_UP)
	if _state == State.SEATED:
		return true
	_t += delta / GLIDE_TIME
	var k := smoothstep(0.0, 1.0, _t)
	if _state == State.SITTING_DOWN:
		npc.global_position = _from.lerp(_seat, k)
		npc.rotation.y = lerp_angle(_from_yaw, _yaw, k)
		if _t >= 1.0:
			_state = State.SEATED
		return true
	npc.global_position = _from.lerp(_front(), k)
	if _t < 1.0:
		return true
	_state = State.STANDING
	_plan_departure()
	return false


## Deixa el banc de cop (mort, desaparició o reubicació per un esdeveniment).
## Amb `step_out`, queda dret davant del banc i no a dins.
func release(step_out: bool) -> void:
	if step_out and is_in_control():
		npc.global_position = _front()
	_state = State.STANDING
	_detour.clear()


## Voreja el banc pel costat més curt o, si hi ha un obstacle, per l'altre.
func _free_points_around(other: Vector3) -> Array[Vector3]:
	var points := points_around(_floor, _yaw, other)
	if points.size() > 1 and _is_blocked(points[-1], other):
		var flipped := points_around(_floor, _yaw, other, true)
		if not _is_blocked(flipped[-1], other):
			return flipped
	return points


## Cert si hi ha un obstacle als últims metres entre `other` i `point`.
func _is_blocked(point: Vector3, other: Vector3) -> bool:
	if not npc.is_inside_tree():
		return false
	var body := SphereShape3D.new()
	body.radius = PROBE_RADIUS
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = body
	query.transform.origin = point + Vector3.UP * PROBE_HEIGHT
	var to := other - point
	to.y = 0.0
	query.motion = to.limit_length(PROBE_LENGTH)
	query.exclude = [npc.get_rid()]
	query.collision_mask = 1
	return npc.get_world_3d().direct_space_state.cast_motion(query)[0] < 1.0


func _front() -> Vector3:
	return _floor + forward(_yaw) * FRONT_DISTANCE


## Cada cos té el maluc a una alçada: es puja el just perquè reposi al llistó.
func _set_seat(seat: Vector3, yaw: float) -> void:
	_floor = seat
	_yaw = yaw
	_seat = seat
	var skeleton: Skeleton3D = npc._body.skeleton
	var hip := skeleton.find_bone("pelvis") if skeleton != null else -1
	if hip >= 0 and npc.is_inside_tree():
		var rest := skeleton.global_transform * skeleton.get_bone_global_rest(hip).origin
		var standing := (npc.global_transform.affine_inverse() * rest).y
		standing -= npc._animator.pose_vertical_offset() if npc._animator != null else 0.0
		_seat.y += maxf(0.0, HIP_HEIGHT - standing + CharacterAnimatorScript.SIT_MODEL_DROP)


func _begin(state: State) -> void:
	_state = state
	_t = 0.0
	_from = npc.global_position
	_from_yaw = npc.rotation.y


func _should_stay() -> bool:
	return wanted and not npc._returning_to_post and not npc._going_home \
		and not npc._hostile and not npc._fleeing and not npc.is_companion \
		and not npc._gather_active and not npc._chaos_active \
		and not npc.is_talking()


## Si marxa cap a casa o a un altre lloc que queda al darrere, voreja el banc.
func _plan_departure() -> void:
	_detour.clear()
	var target: Variant = null
	if npc._going_home:
		target = npc.home_position
	elif npc._returning_to_post:
		target = npc.day_position
	if target is Vector3:
		var points := _free_points_around(target)
		_detour.append_array(points.slice(1))
