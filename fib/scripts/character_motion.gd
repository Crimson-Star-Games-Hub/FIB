extends RefCounted
## Moviment de tot el cos per sobre del clip i de les poses d'acció: peus que no
## rellisquen, maluc, equilibri, mirada, impactes i mà esquerra a l'arma.
##
## `CharacterAnimator` l'aplica en acabat de les seves poses. Els girs d'aquí són
## additius (mouen l'os i tot el que en penja); les cames i el braç esquerre es
## resolen amb `LimbIk`. La marxa és a `CharacterGait`.

const GaitScript := preload("res://scripts/character_gait.gd")
const LimbIk := preload("res://scripts/limb_ik.gd")

# --- Mirada -------------------------------------------------------------------
## Fins on giren el cap i la vista (radians) abans de deixar córrer el blanc.
const LOOK_YAW_MAX := 1.15
const LOOK_YAW_GIVE_UP := 1.95
const LOOK_PITCH_MAX := 0.55
const LOOK_SPEED := 6.5
## Repartiment del gir entre l'esquena, el coll i el cap.
const LOOK_BONES := {"spine_03": 0.16, "neck_01": 0.32, "head": 0.52}

# --- Postures de cos sencer ---------------------------------------------------
const STANCE_NONE := &""
const STANCE_CROUCH := &"crouch"
const STANCE_COWER := &"cower"
const STANCE_HANDS_UP := &"hands_up"
## Quant baixa la pelvis (metres, per a una cama de 0,87 m).
const STANCE_DROP := {STANCE_CROUCH: 0.27, STANCE_COWER: 0.44, STANCE_HANDS_UP: 0.03}
const STANCE_SPEED := 4.0

# --- Impactes -----------------------------------------------------------------
## Molla que retorna el cos al lloc després d'un cop.
const SPRING := 95.0
const SPRING_DAMP := 13.0
const IMPULSE_MAX := 0.16
const SPRING_STEP := 0.034

# --- Peus ---------------------------------------------------------------------
## Desnivell màxim que un peu pot seguir (un esglaó).
const GROUND_REACH := 0.24
const GROUND_SPEED := 9.0
## Inclinació màxima de la sola, i alçada a què el peu ja no toca a terra.
const FOOT_TILT_MAX := 0.6
const FOOT_LIFTED := 0.10
## Mitja separació dels peus dret i quiet; el clip els deixa massa oberts.
const STAND_WIDTH := 0.135

var gait := GaitScript.new()
var stance: StringName = STANCE_NONE
## Punt del món que mira, o null.
var look_target: Variant = null
## Punt del món a on apunta l'arma, o null.
var aim_target: Variant = null
## Desnivell del terra sota cada peu respecte de l'origen del cos.
var ground_left := 0.0
var ground_right := 0.0
## Normal del terra sota cada peu, en espai de l'esquelet.
var normal_left := Vector3.UP
var normal_right := Vector3.UP
## Avanç del cos en un cop (metres); el posa l'animador.
var lunge := 0.0
## Llavor perquè dos veïns quiets no es balancegin alhora.
var seed_offset := randf() * 100.0

var _time := 0.0
var _stance_drop := 0.0
var _stance_blend := 0.0
var _shown_stance: StringName = STANCE_NONE
var _look := Vector2.ZERO
var _look_weight := 0.0
var _aim_pitch := 0.0
var _foot_ground := Vector2.ZERO
var _foot_normal: Array[Vector3] = [Vector3.UP, Vector3.UP]
var _impulse := Vector3.ZERO
var _impulse_speed := Vector3.ZERO
var _leg := 0.87
var _rest_feet: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]


## Mesura les cames i on té els peus quan està dret (pose de referència).
func bind(skel: Skeleton3D) -> void:
	for i in 2:
		var side := "_l" if i == 0 else "_r"
		var foot := skel.find_bone("foot" + side)
		if foot < 0:
			continue
		_rest_feet[i] = skel.get_bone_global_pose(foot).origin
		var hip := skel.get_bone_global_pose(skel.find_bone("thigh" + side)).origin
		var knee := skel.get_bone_global_pose(skel.find_bone("calf" + side)).origin
		_leg = hip.distance_to(knee) + knee.distance_to(_rest_feet[i])


func leg_length() -> float:
	return _leg


func set_stance(value: StringName) -> void:
	stance = value


## Empenta d'un cop, en espai de l'esquelet i en m/s.
func push(direction: Vector3, strength: float) -> void:
	_impulse_speed += Vector3(direction.x, 0.0, direction.z).limit_length(1.0) * strength


## Pes i nom de la postura de cos sencer que es veu ara mateix.
func stance_blend() -> float:
	return _stance_blend


func shown_stance() -> StringName:
	return _shown_stance


func aim_pitch() -> float:
	return _aim_pitch


func advance(delta: float) -> void:
	_time += delta
	gait.advance(delta)
	# Per canviar de postura, primer es redreça de l'anterior.
	var settle := _shown_stance != stance and _stance_blend > 0.0
	_stance_blend = move_toward(_stance_blend,
		0.0 if settle or stance == STANCE_NONE else 1.0, delta * STANCE_SPEED)
	if _stance_blend <= 0.0:
		_shown_stance = stance
	var drop: float = STANCE_DROP.get(_shown_stance, 0.0)
	_stance_drop = drop * smoothstep(0.0, 1.0, _stance_blend) * _leg / 0.87
	# A passos curts: lluny del jugador els fotogrames s'ajunten i la molla petaria.
	var left := minf(delta, 0.4)
	while left > 0.0:
		var step := minf(left, SPRING_STEP)
		_impulse_speed += (-_impulse * SPRING - _impulse_speed * SPRING_DAMP) * step
		_impulse = (_impulse + _impulse_speed * step).limit_length(IMPULSE_MAX)
		left -= step
	_foot_ground = _foot_ground.lerp(Vector2(
		clampf(ground_left, -GROUND_REACH, GROUND_REACH),
		clampf(ground_right, -GROUND_REACH, GROUND_REACH)), minf(1.0, delta * GROUND_SPEED))
	for i in 2:
		_foot_normal[i] = _foot_normal[i].lerp(normal_left if i == 0 else normal_right,
			minf(1.0, delta * GROUND_SPEED)).normalized()


## Segueix la mirada i la punteria. Va a part perquè necessita l'esquelet.
func track(skel: Skeleton3D, delta: float) -> void:
	var wanted := Vector2.ZERO
	var weight := 0.0
	if look_target is Vector3 and skel.is_inside_tree():
		var to := _direction_to(skel, "head", look_target)
		if to.length_squared() > 0.04 and absf(to.x) + absf(to.z) > 0.01:
			var yaw := atan2(to.x, to.z)
			if absf(yaw) < LOOK_YAW_GIVE_UP:
				wanted = Vector2(clampf(yaw, -LOOK_YAW_MAX, LOOK_YAW_MAX),
					clampf(-atan2(to.y, Vector2(to.x, to.z).length()), -LOOK_PITCH_MAX, LOOK_PITCH_MAX))
				weight = 1.0
	_look_weight = move_toward(_look_weight, weight, delta * 2.5)
	if weight > 0.0:
		_look = _look.lerp(wanted, minf(1.0, delta * LOOK_SPEED))
	elif _look_weight <= 0.0:
		_look = Vector2.ZERO
	var pitch := 0.0
	if aim_target is Vector3 and skel.is_inside_tree():
		var to := _direction_to(skel, "neck_01", aim_target)
		pitch = clampf(-atan2(to.y, maxf(0.3, Vector2(to.x, to.z).length())), -0.7, 0.7)
	_aim_pitch = lerpf(_aim_pitch, pitch, minf(1.0, delta * 8.0))


func _direction_to(skel: Skeleton3D, bone: String, point: Vector3) -> Vector3:
	var index := skel.find_bone(bone)
	return skel.global_transform.affine_inverse() * point - skel.get_bone_global_pose(index).origin


## `combat` és el pes de la guàrdia, `aiming` el d'apuntar i `seated` el d'estar
## assegut (les cames les porta la seva postura).
func apply(animator, combat: float, aiming: float, seated: float) -> void:
	var skel: Skeleton3D = animator.skeleton()
	var pelvis: int = animator.bone_index("pelvis")
	if pelvis < 0:
		return
	var legs := 1.0 - seated
	var feet: Array[Transform3D] = [
		skel.get_bone_global_pose(animator.bone_index("foot_l")),
		skel.get_bone_global_pose(animator.bone_index("foot_r"))]
	if legs > 0.001:
		_place_pelvis(animator, skel, pelvis, combat, legs)
	_turn_spine(animator, combat, aiming, legs)
	if legs > 0.001:
		_place_feet(animator, skel, feet, combat, legs)


func _place_pelvis(animator, skel: Skeleton3D, pelvis: int, combat: float, legs: float) -> void:
	var pose := skel.get_bone_global_pose(pelvis)
	var still := 1.0 - gait.moving
	var offset := gait.pelvis_offset(_leg)
	offset.y -= _stance_drop + 0.055 * combat * still
	offset += _impulse * 0.75
	offset.z += lunge
	offset.y -= maxf(0.0, lunge) * 0.35
	# Quiet, el pes passa a poc a poc d'una cama a l'altra.
	var shift := _weight_shift() * still * (1.0 - combat) * (1.0 - _stance_blend)
	offset.x += shift * 0.032
	offset.y -= absf(shift) * 0.006
	if combat > 0.0:
		offset.y += sin((_time + seed_offset) * 3.1) * 0.008 * combat * still
	# El peu més baix mana: la pelvis hi baixa i l'altra cama es doblega.
	offset.y += minf(0.0, minf(_foot_ground.x, _foot_ground.y))
	var yaw := (gait.hip_yaw() + gait.pelvis_swing()) * legs
	var turn := Quaternion(Vector3.UP, yaw) * Quaternion(Vector3.BACK, shift * 0.045)
	var parent := skel.get_bone_parent(pelvis)
	var parent_pose := skel.get_bone_global_pose(parent) if parent >= 0 else Transform3D.IDENTITY
	animator.write_position(pelvis,
		parent_pose.affine_inverse() * (pose.origin + offset * legs))
	animator.write_rotation(pelvis, parent_pose.basis.get_rotation_quaternion().inverse()
		* turn * pose.basis.get_rotation_quaternion())


## Ona lenta que s'està una estona a cada banda.
func _weight_shift() -> float:
	return clampf(sin((_time + seed_offset) * 0.42) * 2.2, -1.0, 1.0)


func _turn_spine(animator, combat: float, aiming: float, legs: float) -> void:
	var counter := -(gait.hip_yaw() + gait.pelvis_swing() * 1.9) * legs
	var lean := gait.lean() * legs + _impulse * 2.6
	if gait.wounded > 0.0:
		lean.z += 0.16 * gait.wounded
		lean.x += 0.05 * gait.wounded
	var tilt := Quaternion.IDENTITY
	if lean.length_squared() > 0.000001:
		tilt = Quaternion(Vector3(lean.z, 0.0, -lean.x).normalized(), lean.length())
	var breath := sin((_time + seed_offset) * (1.5 + gait.run * 2.0 + combat)) * 0.012
	var aim := _aim_pitch * aiming
	_add(animator, "spine_01", Quaternion(Vector3.UP, counter * 0.5) * tilt)
	_add(animator, "spine_02", Quaternion(Vector3.UP, counter * 0.5)
		* Quaternion(Vector3.RIGHT, breath + aim * 0.5))
	if absf(aim) > 0.001:
		_add(animator, "spine_03", Quaternion(Vector3.RIGHT, aim * 0.5))
	# Els ulls volen anar drets encara que el cos s'inclini.
	var level := -lean.z * 0.55 - aim * 0.4
	var look := _look * smoothstep(0.0, 1.0, _look_weight)
	for bone: String in LOOK_BONES:
		var share: float = LOOK_BONES[bone]
		var turn := Quaternion(Vector3.UP, look.x * share) \
			* Quaternion(Vector3.RIGHT, (look.y + level) * share)
		_add(animator, bone, turn)


## Gira un os, i tot el que en penja, en espai de l'esquelet.
static func _add(animator, bone: String, turn: Quaternion) -> void:
	if absf(turn.w) > 0.9999999:
		return
	var index: int = animator.bone_index(bone)
	if index < 0:
		return
	var skel: Skeleton3D = animator.skeleton()
	var parent := skel.get_bone_global_pose(skel.get_bone_parent(index)) \
		.basis.get_rotation_quaternion()
	animator.write_rotation(index,
		parent.inverse() * turn * parent * skel.get_bone_pose_rotation(index))


static func ground_tilt(normal: Vector3, weight: float) -> Quaternion:
	var axis := Vector3.UP.cross(normal)
	if axis.length() < 0.001 or weight <= 0.0:
		return Quaternion.IDENTITY
	return Quaternion(axis.normalized(), minf(Vector3.UP.angle_to(normal), FOOT_TILT_MAX) * weight)


func _place_feet(animator, skel: Skeleton3D, clip: Array[Transform3D], combat: float,
		legs: float) -> void:
	var still := 1.0 - gait.moving
	var hip_yaw := gait.hip_yaw()
	for i in 2:
		var left := i == 0
		var side := 1.0 if left else -1.0
		var suffix := "_l" if left else "_r"
		var rest := _rest_feet[i]
		rest.x = side * STAND_WIDTH * _leg / 0.87
		rest.z = lerpf(rest.z, 0.0, 0.5)
		# En guàrdia, el peu esquerre davant i el dret enrere, ben plantat.
		var guard := maxf(combat, _stance_blend * float(_shown_stance != STANCE_HANDS_UP)) * still
		rest.x += side * 0.035 * guard
		rest.z += (0.17 if left else -0.19) * guard
		var goal: Array = gait.foot_target(left, clip[i].origin, rest, _leg)
		var target: Vector3 = goal[0]
		target.y += _foot_ground.x if left else _foot_ground.y
		var foot: int = animator.bone_index("foot" + suffix)
		var yaw := hip_yaw + (0.10 * side + (0.0 if left else -0.45) * guard) * still
		var flat: Quaternion = Quaternion(Vector3.UP, yaw) * animator.reference_rotation(foot)
		var clip_q := Quaternion(Vector3.UP, hip_yaw) * clip[i].basis.get_rotation_quaternion()
		var end := flat.slerp(clip_q, goal[2])
		if absf(float(goal[1])) > 0.001:
			end = Quaternion(Vector3(cos(hip_yaw), 0.0, -sin(hip_yaw)), goal[1]) * end
		# La sola segueix el pendent mentre el peu és a terra.
		var planted := 1.0 - smoothstep(0.0, FOOT_LIFTED, (goal[0] as Vector3).y - rest.y)
		end = ground_tilt(_foot_normal[i], planted) * end
		if legs < 0.999:
			target = clip[i].origin.lerp(target, legs)
			end = clip[i].basis.get_rotation_quaternion().slerp(end, legs)
		# El genoll surt endavant, una mica cap enfora i seguint el peu.
		var pole := Vector3(sin(yaw) + side * (0.10 + 0.25 * _stance_blend), 0.0, cos(yaw))
		LimbIk.solve(animator, animator.bone_index("thigh" + suffix),
			animator.bone_index("calf" + suffix), foot, target, pole, end)
