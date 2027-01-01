class_name RanchCow
extends CharacterBody3D
## **Vaca** de la casa ranchera de Paco: animal d'ambient que pasta, camina i
## es mira el ramat dins del clos de la casa ranchera.
##
## No és cap enemic ni dona botí: només es mou dins del rectangle del clos
## (`pen_center` + `pen_half`), amb l'animació adequada (`Walk`, `Idle` o
## `Graze`) del model `RanchCowModel` (GLB de Blender rigat amb 22 ossos).
## Els valors de comportament són constants a dalt del fitxer.

enum State { IDLE, WALK, GRAZE, DEAD }

const GRAVITY := 20.0
const WALK_SPEED := 0.75
const TURN_SPEED := 3.2
const ARRIVE_DISTANCE := 0.35
const PEN_MARGIN := 1.25
const WALK_MIN_TIME := 2.2
const WALK_MAX_TIME := 5.5
const IDLE_MIN_TIME := 2.5
const IDLE_MAX_TIME := 5.5
const GRAZE_MIN_TIME := 4.5
const GRAZE_MAX_TIME := 8.5
const RNG_SEED := 20261220

## Rectangle del clos on pot caminar (coordenades de món, X/Z).
var pen_center := Vector3.ZERO
var pen_half := Vector2(4.5, 6.0)

var _model: RanchCowModel
var _rng := RandomNumberGenerator.new()
var _state: State = State.IDLE
var _state_time := 0.0
var _state_duration := 3.0
var _target := Vector3.ZERO
var _walk_timeout := 0.0


func _ready() -> void:
	_rng.seed = RNG_SEED
	add_to_group("livestock")
	motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	collision_layer = 1
	collision_mask = 1
	floor_snap_length = 0.3
	_build_collision()
	_model = RanchCowModel.new()
	_model.name = "Model"
	add_child(_model)
	_enter_state(State.IDLE, 2.5)


func _build_collision() -> void:
	# Càpsula vertical ajustada al cos de la vaca (1,4 m d'alt, 0,6 m de radi).
	var shape := CollisionShape3D.new()
	shape.name = "ColisioVaca"
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.52
	capsule.height = 1.45
	shape.shape = capsule
	shape.position = Vector3(0.0, 0.72, 0.0)
	add_child(shape)


func cow_model() -> RanchCowModel:
	return _model


func state() -> State:
	return _state


func state_name() -> String:
	match _state:
		State.WALK:
			return "walk"
		State.GRAZE:
			return "graze"
		State.DEAD:
			return "dead"
		_:
			return "idle"


## Atura la vaca i reprodueix l'animació de caiguda mortal (`Death`). La pose
## final es queda fixa a terra; la vaca deixa de caminar i de pasturar.
func die() -> void:
	if _state == State.DEAD:
		return
	_stop_walking()
	_state = State.DEAD
	_state_time = 0.0
	_state_duration = 0.0
	if _model != null:
		_model.play_death()


func is_dead() -> bool:
	return _state == State.DEAD


func is_inside_pen(pos: Vector3) -> bool:
	return absf(pos.x - pen_center.x) <= pen_half.x \
		and absf(pos.z - pen_center.z) <= pen_half.y


func _physics_process(delta: float) -> void:
	if _model == null:
		return
	_apply_gravity(delta)
	if _state == State.DEAD:
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return
	_state_time += delta
	match _state:
		State.WALK:
			_tick_walk(delta)
		State.IDLE, State.GRAZE:
			velocity.x = 0.0
			velocity.z = 0.0
			_keep_inside_pen()
			if _state_time >= _state_duration:
				_choose_next_state()
	move_and_slide()


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0


func _tick_walk(delta: float) -> void:
	_walk_timeout += delta
	var to := _target - global_position
	to.y = 0.0
	var dist := to.length()
	if dist <= ARRIVE_DISTANCE or _walk_timeout >= _state_duration:
		_stop_walking()
		_enter_state(State.IDLE, _rng.randf_range(IDLE_MIN_TIME, IDLE_MAX_TIME))
		return
	var dir := to / dist
	var yaw_target := atan2(-dir.x, -dir.z)
	rotation.y = lerp_angle(rotation.y, yaw_target, clampf(TURN_SPEED * delta, 0.0, 1.0))
	velocity.x = dir.x * WALK_SPEED
	velocity.z = dir.z * WALK_SPEED
	_model.play_walk(WALK_SPEED)


func _stop_walking() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


func _keep_inside_pen() -> void:
	var min_x := pen_center.x - pen_half.x
	var max_x := pen_center.x + pen_half.x
	var min_z := pen_center.z - pen_half.y
	var max_z := pen_center.z + pen_half.y
	var p := global_position
	if p.x < min_x or p.x > max_x or p.z < min_z or p.z > max_z:
		p.x = clampf(p.x, min_x, max_x)
		p.z = clampf(p.z, min_z, max_z)
		global_position = p


func _choose_next_state() -> void:
	var roll := _rng.randf()
	if roll < 0.42 and _pick_walk_target():
		_enter_state(State.WALK, _rng.randf_range(WALK_MIN_TIME, WALK_MAX_TIME))
	elif roll < 0.72:
		_enter_state(State.GRAZE, _rng.randf_range(GRAZE_MIN_TIME, GRAZE_MAX_TIME))
	else:
		_enter_state(State.IDLE, _rng.randf_range(IDLE_MIN_TIME, IDLE_MAX_TIME))


func _pick_walk_target() -> bool:
	for _i in range(6):
		var tx := _rng.randf_range(pen_center.x - pen_half.x + PEN_MARGIN,
			pen_center.x + pen_half.x - PEN_MARGIN)
		var tz := _rng.randf_range(pen_center.z - pen_half.y + PEN_MARGIN,
			pen_center.z + pen_half.y - PEN_MARGIN)
		var candidate := Vector3(tx, global_position.y, tz)
		if candidate.distance_to(global_position) >= 1.0:
			_target = candidate
			return true
	return false


func _enter_state(new_state: State, duration: float) -> void:
	_state = new_state
	_state_time = 0.0
	_state_duration = maxf(duration, 0.5)
	if _state == State.WALK:
		_walk_timeout = 0.0
		if _model != null:
			_model.play_walk(WALK_SPEED)
	elif _state == State.GRAZE:
		if _model != null:
			_model.play_graze()
	else:
		if _model != null:
			_model.play_idle()
