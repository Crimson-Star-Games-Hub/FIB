extends RefCounted
## El que fa que un `NPC` sembli que hi és: cap on mira, com posa els peus en un
## desnivell, si la boca segueix la veu gravada i com es mou quan està ferit. No decideix res del que fa; el combat
## (`npc_tactics.gd`) porta la mirada mentre dura.

const MotionScript := preload("res://scripts/character_motion.gd")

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
## El terra es mira a mig peu i no al turmell: si no, la punta entra al graó.
const MID_FOOT := 0.07
## Un peu quiet no torna a mirar-lo fins que s'ha mogut aquesta distància.
const FOOT_STEP := 0.05
## El cos el torna a mirar cada tants metres, i hi puja a aquesta velocitat.
const BODY_STEP := 0.3
const LIFT_SPEED := 0.5

## Distància a què es gira cap a algú que parla.
const SPEAKER_RANGE := 6.0

var npc: NPC
## Cert mentre és l'interlocutor del diàleg obert.
var in_dialogue := false
var _watching := false
var _watch_left := 0.0
var _glance_left := randf_range(1.0, 8.0)
var _glance_yaw := 0.0
var _glancing := false
var _tick := randi() % GROUND_EVERY
# Terra visible per sobre de la col·lisió, sota el cos i sota cada peu.
var _lift := 0.0
var _wanted_lift := 0.0
var _lift_known := false
var _body_probe := Vector3.INF
var _feet_probe: Array[Vector3] = [Vector3.INF, Vector3.INF]
var _feet_ground: Array[Dictionary] = [{}, {}]

## Qui parla ara mateix, perquè els altres el mirin.
static var _speakers: Array[NPC] = []


func _init(owner_npc: NPC) -> void:
	npc = owner_npc
	owner_npc.tree_exiting.connect(func() -> void: _speakers.erase(owner_npc))


func speaking_changed(on: bool) -> void:
	_speakers.erase(npc)
	if on:
		_speakers.append(npc)


func tick(delta: float) -> void:
	var animator = npc._animator
	if animator == null or npc._dead:
		return
	GroundProbe.work()
	_follow_voice(animator)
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
	# Parlant amb el jugador mira la càmera del diàleg, que és des d'on se'l veu.
	if in_dialogue and npc.is_inside_tree():
		var camera := npc.get_viewport().get_camera_3d()
		return camera.global_position if camera != null else _eyes_of(player)
	if npc._flee_hidden:
		return _eyes_of(player)
	if npc._interaction.convo_hold:
		return _partner_eyes()
	if npc._fleeing or npc._chaos_active:
		return null
	if npc._gather_active:
		return npc._fear.gather_focus() + Vector3.UP * 0.2
	if npc._awareness.investigating or npc._hostile:
		return npc._awareness.look_point()
	var speaker := _nearest_speaker()
	if speaker != null:
		return speaker.eye_position()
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


func _nearest_speaker() -> NPC:
	var best: NPC = null
	var closest := SPEAKER_RANGE
	for other in _speakers:
		if other == npc or not other.is_inside_tree():
			continue
		var distance := other.global_position.distance_to(npc.global_position)
		if distance < closest:
			closest = distance
			best = other
	return best


## Els ulls de l'altre NPC de la conversa, encara que ara calli.
func _partner_eyes() -> Vector3:
	var spot: Vector3 = npc._interaction.convo_face
	for other in _speakers:
		if other != npc and other.global_position.distance_to(spot) < 0.6:
			return other.eye_position()
	return spot + Vector3.UP * EYE_HEIGHT


## Mentre sona la veu gravada, la boca la segueix i el gest dura el mateix.
func _follow_voice(animator) -> void:
	var on := in_dialogue and VoiceMouth.is_playing()
	if on:
		animator.play_talk_burst(0.2)
	elif npc._character.voiced:
		animator.set_talking(false)
	npc._character.voiced = on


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
		motion.normal_left = Vector3.UP
		motion.normal_right = Vector3.UP
		return
	var left := _under_foot(skel, 0, animator.bone_index("foot_l"))
	var right := _under_foot(skel, 1, animator.bone_index("foot_r"))
	motion.ground_left = _drop(left)
	motion.ground_right = _drop(right)
	motion.normal_left = skel.global_basis.inverse() * (left.get("normal", Vector3.UP) as Vector3)
	motion.normal_right = skel.global_basis.inverse() * (right.get("normal", Vector3.UP) as Vector3)


func _under_foot(skel: Skeleton3D, side: int, bone: int) -> Dictionary:
	var foot := skel.global_transform * (skel.get_bone_global_pose(bone).origin + Vector3.BACK * MID_FOOT)
	foot.y = npc.global_position.y
	if foot.distance_to(_feet_probe[side]) > FOOT_STEP or not _feet_ground[side].get("exact", true):
		_feet_probe[side] = foot
		_feet_ground[side] = _ground(foot)
	return _feet_ground[side]


## Desnivell respecte del terra on ja és el cos. El que una cama no pot seguir no compta.
func _drop(ground: Dictionary) -> float:
	if ground.is_empty():
		return 0.0
	var drop: float = float(ground["y"]) - npc.global_position.y - _lift
	return drop if absf(drop) <= MotionScript.GROUND_REACH + 0.06 else 0.0


func _ground(at: Vector3) -> Dictionary:
	return GroundProbe.at(npc.get_world_3d(), at, [npc.get_rid()] as Array[RID], npc.collision_mask, npc)


## Alçada del terra visible per sobre de la col·lisió. Val a qualsevol distància:
## sense això els peus queden enterrats. Assegut, l'alçada la mana el seient.
func ground_lift(delta: float) -> float:
	if not npc.is_inside_tree() or not npc.is_visible_in_tree():
		return _lift
	if npc._seat.is_in_control():
		_wanted_lift = 0.0
		_body_probe = Vector3.INF
	elif npc.is_on_floor() and (not _lift_known or npc.global_position.distance_to(_body_probe) > BODY_STEP):
		var first := _body_probe == Vector3.INF or not _lift_known
		_body_probe = npc.global_position
		var ground := _ground(_body_probe)
		_lift_known = ground.get("exact", true)
		_wanted_lift = clampf(float(ground.get("y", _body_probe.y)) - _body_probe.y, 0.0, GroundProbe.MAX_LIFT)
		if first and _lift_known and _lift == 0.0 and not npc._player_nearby:
			_lift = _wanted_lift
	_lift = move_toward(_lift, _wanted_lift, LIFT_SPEED * delta)
	return _lift
