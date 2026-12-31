class_name MutantDogModel
extends Node3D
## Model animat del gos mutant del clavegueram i del búnquer.
##
## Envolta el GLB `assets/models/creatures/dog_mutant.glb` (malla i esquelet
## quadrúpede de 38 ossos amb textures PBR incrustades). L'actor `MutantDog`
## (que hereta `Enemy`) conserva la lògica de persecució, combat, salut, botí i
## persistència; aquest node només tria i encadena les animacions:
##   - `Idle` (bucle): respiració, balanceig, cua i orelles.
##   - `Walk` / `Run` (bucles): trot quadrúpede; `Run` accelera segons la velocitat.
##   - `Attack` (one-shot): ajupida, salt cap endavant i mossegada.
##   - `Hit` (one-shot): sotragada lateral i reculada en rebre mal.
##   - `Death` (one-shot): caiguda de costat; el darrer fotograma queda fix
##     per al cadàver persistent.

const MODEL_PATH := "res://assets/models/creatures/dog_mutant.glb"
## El GLB fa ~1,0 m de llarg i ~0,61 m d'alçada; s'escala a un gos gran de
## ~1,55 m de llarg i ~0,94 m d'alçada per encaixar amb la col·lisió de `MutantDog`.
const MODEL_SCALE := 1.55
## El model mira cap a +X; `Enemy.look_at` apunta el davant de l'actor cap a -Z.
const MODEL_YAW := PI * 0.5
const ANIM_IDLE := &"Idle"
const ANIM_WALK := &"Walk"
const ANIM_RUN := &"Run"
const ANIM_ATTACK := &"Attack"
const ANIM_HIT := &"Hit"
const ANIM_DEATH := &"Death"
const LOOP_ANIMS: Array[StringName] = [ANIM_IDLE, ANIM_WALK, ANIM_RUN]
const ONE_SHOT_ANIMS: Array[StringName] = [ANIM_ATTACK, ANIM_HIT, ANIM_DEATH]
const ALL_ANIMS: Array[StringName] = [
	ANIM_IDLE, ANIM_WALK, ANIM_RUN, ANIM_ATTACK, ANIM_HIT, ANIM_DEATH,
]
## Llindars de velocitat (m/s) per triar Walk/Run i referència d'escala.
const WALK_SPEED_MIN := 1.0
const RUN_SPEED_MIN := 2.4
const RUN_SPEED_REF := 3.2
## Límit del ritme de la cursa: per sobre, les potes es veuen accelerades.
const RUN_RHYTHM_MAX := 1.9
const LOOP_BLEND := 0.16
## Gir (rad/s) a partir del qual mou les potes encara que no avanci.
const TURN_STEP_RATE := 1.4
const DogLook := preload("res://scripts/dog_look.gd")
const ACTION_BLEND := 0.07

## El que canvia d'un animal a l'altre (`BearModel` en fa servir els seus).
var model_path := MODEL_PATH
var model_scale := MODEL_SCALE
var model_yaw := MODEL_YAW
var loops := LOOP_ANIMS
var walk_speed_ref := 1.8
var run_speed_min := RUN_SPEED_MIN
var run_speed_ref := RUN_SPEED_REF

var _model: Node3D
var _animation_player: AnimationPlayer
var _skeleton: Skeleton3D
var _mesh_instances: Array[MeshInstance3D] = []
var _built := false
var _dead := false
var _alerted := false
var _current_loop: StringName = &""
var _one_shot: StringName = &""
var _look: DogLook


func _ready() -> void:
	setup()


## Carrega el GLB i deixa l'animació `Idle` en marxa. És idempotent.
func setup() -> void:
	if _built:
		return
	_built = true
	var packed := load(model_path) as PackedScene
	if packed == null:
		push_warning("MutantDogModel: no s'ha pogut carregar %s" % model_path)
		return
	_model = packed.instantiate() as Node3D
	if _model == null:
		return
	_model.name = "DogVisual"
	_model.rotation.y = model_yaw
	_model.scale = Vector3.ONE * model_scale
	add_child(_model)
	_animation_player = _find_animation_player(_model)
	_skeleton = _find_skeleton(_model)
	_collect_meshes(_model)
	if _skeleton != null:
		_look = _make_look()
	if _look != null:
		_look.name = "Mirada"
		_skeleton.add_child(_look)
	for mi in _mesh_instances:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		_prepare_materials(mi)
	if _animation_player != null:
		for anim_name in loops:
			if _animation_player.has_animation(String(anim_name)):
				var anim := _animation_player.get_animation(String(anim_name))
				if anim != null:
					anim.loop_mode = Animation.LOOP_LINEAR
		if not _animation_player.animation_finished.is_connected(_on_animation_finished):
			_animation_player.animation_finished.connect(_on_animation_finished)
		_play_loop(ANIM_IDLE, 1.0)


func _make_look() -> DogLook:
	return DogLook.new()


func _prepare_materials(mi: MeshInstance3D) -> void:
	if mi.mesh == null:
		return
	for i in range(mi.mesh.get_surface_count()):
		var mat := mi.get_active_material(i)
		if mat is BaseMaterial3D:
			var bm := mat as BaseMaterial3D
			bm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			if bm is StandardMaterial3D:
				var sm := bm as StandardMaterial3D
				sm.metallic = 0.0
				if sm.normal_texture != null:
					sm.normal_enabled = true
					sm.normal_scale = 1.0


# --- Consultes (també per a proves) -----------------------------------------

func is_built() -> bool:
	return _built and _model != null


func skeleton() -> Skeleton3D:
	return _skeleton


func animation_player() -> AnimationPlayer:
	return _animation_player


func current_animation() -> StringName:
	if _animation_player == null:
		return &""
	var cur := _animation_player.current_animation
	# En pausar una animació (pose final de Death) `current_animation` es buida
	# però `assigned_animation` conserva el clip que deixa la pose aplicada.
	if cur.is_empty():
		cur = _animation_player.assigned_animation
	return StringName(cur)


func is_one_shot_active() -> bool:
	return not _one_shot.is_empty()


func is_dead() -> bool:
	return _dead


## Cert mentre el gos està en estat d'alerta (ha sentit alguna cosa però no
## ha detectat visualment el jugador). L'Idle es reprodueix més viu.
func is_alerted() -> bool:
	return _alerted


func set_alerted(on: bool) -> void:
	if _alerted == on:
		return
	_alerted = on
	if not _dead and _one_shot.is_empty() and _current_loop == ANIM_IDLE:
		_play_loop(ANIM_IDLE, _idle_speed())


func has_all_animations() -> bool:
	if _animation_player == null:
		return false
	for anim_name in ALL_ANIMS:
		if not _animation_player.has_animation(String(anim_name)):
			return false
	return true


# --- Control d'animacions ----------------------------------------------------

## Actualitza l'animació de desplaçament segons la velocitat horitzontal real.
func update_locomotion(speed: float, yaw_rate := 0.0) -> void:
	if _look != null:
		_look.yaw_rate = yaw_rate
		_look.hold = not _one_shot.is_empty()
	if _dead or _animation_player == null or not _one_shot.is_empty():
		return
	if absf(yaw_rate) > TURN_STEP_RATE:
		speed = maxf(speed, WALK_SPEED_MIN)
	if speed >= run_speed_min:
		_play_loop(ANIM_RUN, clampf(speed / run_speed_ref, 0.75, RUN_RHYTHM_MAX))
	elif speed >= WALK_SPEED_MIN:
		_play_loop(ANIM_WALK, clampf(speed / walk_speed_ref, 0.7, 1.25))
	else:
		_play_loop(ANIM_IDLE, _idle_speed())


## Punt del món que segueix amb el cap, o null.
func look_at_point(point: Variant) -> void:
	if _look != null:
		_look.target = point


func _idle_speed() -> float:
	return 1.32 if _alerted else 1.0


func play_idle() -> void:
	if _dead:
		return
	_play_loop(ANIM_IDLE, _idle_speed())


func play_attack() -> void:
	if _dead:
		return
	_play_one_shot(ANIM_ATTACK)


func play_hit() -> void:
	if _dead:
		return
	_play_one_shot(ANIM_HIT)


## Reprodueix la caiguda mortal des del principi (mort en joc).
func play_death() -> void:
	if _animation_player == null or not _animation_player.has_animation(String(ANIM_DEATH)):
		_dead = true
		_stop_looking()
		return
	_dead = true
	_stop_looking()
	_one_shot = ANIM_DEATH
	_current_loop = &""
	_animation_player.speed_scale = 1.0
	_animation_player.play(String(ANIM_DEATH), ACTION_BLEND)
	_animation_player.seek(0.0, true)


## Deixa el cadàver directament en la pose final de `Death` (carregar escena).
func show_death_pose() -> void:
	_dead = true
	_stop_looking()
	_hold_death_pose()


func _stop_looking() -> void:
	if _look != null:
		_look.active = false


func _hold_death_pose() -> void:
	if _animation_player == null or not _animation_player.has_animation(String(ANIM_DEATH)):
		return
	_one_shot = ANIM_DEATH
	_current_loop = &""
	_animation_player.speed_scale = 1.0
	_animation_player.play(String(ANIM_DEATH))
	var anim := _animation_player.get_animation(String(ANIM_DEATH))
	var hold_time := maxf(0.0, anim.length - 0.04)
	_animation_player.seek(hold_time, true)
	_animation_player.pause()


func _play_loop(anim_name: StringName, speed_scale: float) -> void:
	if _animation_player == null or _dead or not _one_shot.is_empty():
		return
	if not _animation_player.has_animation(String(anim_name)):
		return
	if _current_loop == anim_name and _animation_player.is_playing() \
			and String(_animation_player.current_animation) == String(anim_name):
		_animation_player.speed_scale = speed_scale
		return
	_current_loop = anim_name
	_animation_player.speed_scale = speed_scale
	_animation_player.play(String(anim_name), LOOP_BLEND)


func _play_one_shot(anim_name: StringName) -> void:
	if _animation_player == null or _dead:
		return
	if not _animation_player.has_animation(String(anim_name)):
		return
	_one_shot = anim_name
	_animation_player.speed_scale = 1.0
	_animation_player.play(String(anim_name), ACTION_BLEND)
	if anim_name == ANIM_HIT or anim_name == ANIM_ATTACK:
		_animation_player.seek(0.0, true)


func _on_animation_finished(anim_name: StringName) -> void:
	if _dead:
		if anim_name == ANIM_DEATH:
			_hold_death_pose()
		return
	if anim_name == _one_shot:
		_one_shot = &""
		_current_loop = &""
		_play_loop(ANIM_IDLE, _idle_speed())


# --- Utilitats de nodes ------------------------------------------------------

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null


func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null


func _collect_meshes(node: Node) -> void:
	if node is MeshInstance3D:
		_mesh_instances.append(node as MeshInstance3D)
	for child in node.get_children():
		_collect_meshes(child)
