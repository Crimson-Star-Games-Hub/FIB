extends RefCounted
## El que fa que un `NPC` sembli que hi és: cap on mira, com posa els peus en un
## desnivell i com es mou quan està ferit. No decideix res del que fa; el combat
## (`npc_tactics.gd`) porta la mirada mentre dura.

## Distància a què es fixa en qui passa, i a què no deixa de mirar-lo.
const NOTICE_RANGE := 5.5
const CLOSE_RANGE := 2.2
## Estona que mira el jugador i estona que en passa, perquè no l'escruti.
const WATCH_TIME := Vector2(1.6, 3.8)
const IGNORE_TIME := Vector2(2.5, 6.0)
## De tant en tant dona un cop d'ull al voltant: cada quant, quant i fins on.
const GLANCE_EVERY := Vector2(4.0, 11.0)
const GLANCE_TIME := Vector2(0.8, 2.0)
const GLANCE_ANGLE := 0.85
const EYE_HEIGHT := 1.6
const EYE_HEIGHT_CROUCHED := 1.0

## Vida per sota de la qual es nota que coixeja, i on ja és del tot.
const LIMP_START := 0.45
const LIMP_FULL := 0.15

## Els peus només busquen el terra de prop: més lluny no es veuria.
const GROUND_RANGE := 13.0
const GROUND_EVERY := 3
const GROUND_UP := 0.45
const GROUND_DOWN := 0.35

var npc: NPC
var _watching := false
var _watch_left := 0.0
var _glance_left := randf_range(1.0, 8.0)
var _glance_yaw := 0.0
var _glancing := false
var _tick := randi() % GROUND_EVERY


func _init(owner_npc: NPC) -> void:
	npc = owner_npc


func tick(delta: float) -> void:
	var animator = npc._animator
	if animator == null or npc._dead:
		return
	if npc._tactics.target() == null:
		animator.look_at_point(_look_point(delta))
	animator.set_wounded(_limp())
	_tick += 1
	if _tick % GROUND_EVERY == 0:
		_feel_ground(animator)


func _look_point(delta: float) -> Variant:
	if npc._sleeping or npc._going_home:
		return null
	var player := npc._player_node()
	if npc.is_talking() or npc._flee_hidden:
		return _eyes_of(player)
	if npc._interaction.convo_hold:
		return npc._interaction.convo_face + Vector3.UP * EYE_HEIGHT
	if npc._fleeing or npc._chaos_active:
		return null
	if npc._gather_active:
		return npc._fear.gather_focus() + Vector3.UP * 0.2
	if npc._awareness.investigating or npc._hostile:
		return npc._awareness.look_point()
	if npc._lod.is_full() and _wants_to_watch(player, delta):
		return _eyes_of(player)
	return _glance(delta)


func _eyes_of(player: Node3D) -> Variant:
	if player == null or not player.is_inside_tree():
		return null
	return player.global_position + Vector3.UP * (EYE_HEIGHT_CROUCHED
		if npc._hostility.player_is_crouching() else EYE_HEIGHT)


## Segueix amb la mirada qui li passa per davant, a estones.
func _wants_to_watch(player: Node3D, delta: float) -> bool:
	if player == null or not player.is_inside_tree():
		return false
	var dist := player.global_position.distance_to(npc.global_position)
	if dist > NOTICE_RANGE:
		_watching = false
		_watch_left = 0.0
		return false
	if dist < CLOSE_RANGE:
		return true
	if npc.daily_pose == CharacterAnimator.POSE_WORK:
		return false
	_watch_left -= delta
	if _watch_left <= 0.0:
		_watching = not _watching
		var span := WATCH_TIME if _watching else IGNORE_TIME
		_watch_left = randf_range(span.x, span.y)
	return _watching


func _glance(delta: float) -> Variant:
	_glance_left -= delta
	if _glance_left <= 0.0:
		_glancing = not _glancing
		var span := GLANCE_TIME if _glancing else GLANCE_EVERY
		_glance_left = randf_range(span.x, span.y)
		_glance_yaw = randf_range(-GLANCE_ANGLE, GLANCE_ANGLE)
	if not _glancing:
		return null
	return npc.global_position + Vector3.UP * randf_range(1.5, 1.52) \
		- npc.global_basis.z.rotated(Vector3.UP, _glance_yaw) * 6.0


func _limp() -> float:
	if npc.health == null:
		return 0.0
	var ratio := npc.health.current_hp() / maxf(1.0, npc.max_hp)
	return clampf((LIMP_START - ratio) / (LIMP_START - LIMP_FULL), 0.0, 1.0)


## Desnivell sota cada peu: en un esglaó o un pendent, un genoll es doblega.
func _feel_ground(animator) -> void:
	var motion = animator.motion
	var skel: Skeleton3D = npc._body.skeleton
	var camera := npc.get_viewport().get_camera_3d() if npc.is_inside_tree() else null
	if skel == null or camera == null or not npc.is_on_floor() or npc._seat.is_in_control() \
			or not npc._lod.is_full() \
			or camera.global_position.distance_squared_to(npc.global_position) \
				> GROUND_RANGE * GROUND_RANGE:
		motion.ground_left = 0.0
		motion.ground_right = 0.0
		return
	motion.ground_left = _drop_under(skel, animator.bone_index("foot_l"))
	motion.ground_right = _drop_under(skel, animator.bone_index("foot_r"))


func _drop_under(skel: Skeleton3D, bone: int) -> float:
	var foot := skel.global_transform * skel.get_bone_global_pose(bone).origin
	foot.y = npc.global_position.y
	var hit := npc.get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(foot + Vector3.UP * GROUND_UP,
			foot + Vector3.DOWN * GROUND_DOWN, 1, [npc.get_rid()]))
	if not hit.get("collider") is StaticBody3D:
		return 0.0
	return (hit.position as Vector3).y - npc.global_position.y
