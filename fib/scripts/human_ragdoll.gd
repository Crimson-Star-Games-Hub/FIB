extends Node3D
## Caiguda amb física d'un personatge que acaba de morir: el cos es plega segons
## on era, com es movia i d'on venia el cop, i queda ajagut sobre el que hi
## hagi (esglaons, un sofà, una paret). Quan s'atura, els cossos físics
## desapareixen i l'esquelet conserva la postura.
##
## Es construeix en marxa sobre l'esquelet `game_engine`; `npc_corpse.gd` decideix
## quan val la pena i, si no, fa la caiguda animada de sempre.

signal settled(where: Vector3)

## Capa pròpia: els cossos topen amb el món i entre ells, però no frenen ningú.
const LAYER := 1 << 15
const WORLD_MASK := 1
## Peces: os, os on acaba, radi, massa, peça mare i mena d'articulació.
const PARTS := [
	["pelvis", "spine_02", 0.115, 14.0, "", ""],
	["spine_02", "neck_01", 0.125, 18.0, "pelvis", "back"],
	["head", "", 0.095, 5.0, "spine_02", "neck"],
	["upperarm_l", "lowerarm_l", 0.048, 2.4, "spine_02", "shoulder"],
	["upperarm_r", "lowerarm_r", 0.048, 2.4, "spine_02", "shoulder"],
	["lowerarm_l", "hand_l", 0.042, 1.8, "upperarm_l", "elbow"],
	["lowerarm_r", "hand_r", 0.042, 1.8, "upperarm_r", "elbow"],
	["thigh_l", "calf_l", 0.072, 8.0, "pelvis", "hip"],
	["thigh_r", "calf_r", 0.072, 8.0, "pelvis", "hip"],
	["calf_l", "foot_l", 0.055, 4.0, "thigh_l", "knee"],
	["calf_r", "foot_r", 0.055, 4.0, "thigh_r", "knee"],
]
## Obertura i torsió (radians) de les articulacions amb joc en totes direccions.
const CONES := {"back": Vector2(0.32, 0.3), "neck": Vector2(0.6, 0.6),
	"shoulder": Vector2(1.35, 0.8), "hip": Vector2(0.65, 0.3)}
## Recorregut de colzes i genolls (radians).
const HINGE_RANGE := 2.2
## Llargada (metres) dels ossos que no acaben en cap altre.
const HEAD_LENGTH := 0.19
const LINEAR_DAMP := 0.15
const ANGULAR_DAMP := 1.1
## Part de l'empenta que rep cada peça.
const PUSH := {"spine_02": 1.0, "head": 1.15, "pelvis": 0.45}
const PUSH_REST := 0.3
## Els genolls cedeixen endavant (m/s) perquè el cos es plegui i no caigui com
## un tauló.
const KNEE_GIVE := {"thigh_l": 0.9, "thigh_r": 0.6, "calf_l": 0.4, "calf_r": 0.3}
const SAG := 0.7
const REST_SPEED := 0.09
const REST_TIME := 0.5
const TIME_LIMIT := 7.0
const FALL_LIMIT := 25.0
## Caigudes amb física alhora: més enllà, la més antiga queda quieta.
const MAX_ACTIVE := 4
## Velocitat horitzontal màxima que agafa cada peça en deixar anar el cos
## (m/s): un personatge que moria perseguint a 4,5 m/s més l'empenta del cop
## no ha de sortir disparat; el cadàver ha de quedar on ha caigut.
const MAX_INIT_SPEED := 2.2
## Desplaçament horitzontal màxim del pelvis respecte d'on ha mort (m).
## Si el cos roda o llisca més enllà, cada tick se li frena la velocitat
## horitzontal (`TRAVEL_DAMP` per tick físic) perquè s'aturi a prop.
const MAX_TRAVEL := 2.5
const TRAVEL_DAMP := 0.85

static var _active: Array[Node3D] = []

var _skel: Skeleton3D
## Os → [cos, transformació de l'os respecte del cos].
var _bodies: Dictionary = {}
## Índexs dels ossos en ordre jeràrquic, amb el nom.
var _order: Array = []
var _time := 0.0
var _still := 0.0
var _start_y := 0.0
var _start_pos := Vector3.ZERO


## Deixa anar el cos. `velocity` és com es movia i `push` l'empenta (m/s).
func begin(skel: Skeleton3D, velocity: Vector3, push: Vector3) -> void:
	_skel = skel
	top_level = true
	global_transform = Transform3D.IDENTITY
	_start_y = skel.global_position.y
	_start_pos = _bone("pelvis").origin
	for part in PARTS:
		_add_body(part, velocity, push)
	for part in PARTS:
		if part[4] != "":
			_add_joint(part)
	(_bodies["thigh_l"][0] as RigidBody3D).add_collision_exception_with(_bodies["thigh_r"][0])
	for side: String in ["_l", "_r"]:
		(_bodies["upperarm" + side][0] as RigidBody3D).add_collision_exception_with(_bodies["pelvis"][0])
	for i in skel.get_bone_count():
		if _bodies.has(skel.get_bone_name(i)):
			_order.append([i, skel.get_bone_name(i)])
	_active.append(self)
	if _active.size() > MAX_ACTIVE:
		_active[0].call("finish")


static func has_bones(skel: Skeleton3D) -> bool:
	for part in PARTS:
		if skel.find_bone(part[0]) < 0 or (part[1] != "" and skel.find_bone(part[1]) < 0):
			return false
	return true


func _bone(bone: String) -> Transform3D:
	return _skel.global_transform * _skel.get_bone_global_pose(_skel.find_bone(bone))


func _add_body(part: Array, velocity: Vector3, push: Vector3) -> void:
	var bone := _bone(part[0])
	var from := bone.origin
	var to := _bone(part[1]).origin if part[1] != "" \
		else from + _skel.global_basis.y.normalized() * HEAD_LENGTH
	var axis := (to - from).normalized()
	var body := RigidBody3D.new()
	body.collision_layer = LAYER
	body.collision_mask = WORLD_MASK | LAYER
	body.mass = part[3]
	body.linear_damp = LINEAR_DAMP
	body.angular_damp = ANGULAR_DAMP
	body.continuous_cd = true
	var capsule := CapsuleShape3D.new()
	capsule.radius = part[2]
	capsule.height = maxf(from.distance_to(to), float(part[2]) * 2.0)
	var shape := CollisionShape3D.new()
	shape.shape = capsule
	body.add_child(shape)
	add_child(body)
	var side := axis.cross(Vector3.RIGHT if absf(axis.x) < 0.9 else Vector3.BACK).normalized()
	body.global_transform = Transform3D(Basis(side, axis, side.cross(axis)), (from + to) * 0.5)
	var vel := velocity + push * float(PUSH.get(part[0], PUSH_REST)) \
		+ _skel.global_basis.z.normalized() * float(KNEE_GIVE.get(part[0], 0.0)) + Vector3.DOWN * SAG
	# El cos no surt disparat amb l'impuls de la persecució i del cop: el
	# cadàver ha de quedar a prop de qui l'ha abatut, no a 15 m.
	var flat := Vector3(vel.x, 0.0, vel.z)
	if flat.length() > MAX_INIT_SPEED:
		flat = flat.normalized() * MAX_INIT_SPEED
		vel.x = flat.x
		vel.z = flat.z
	body.linear_velocity = vel
	_bodies[part[0]] = [body, body.global_transform.affine_inverse() * bone.orthonormalized()]


func _add_joint(part: Array) -> void:
	var child: RigidBody3D = _bodies[part[0]][0]
	var parent: RigidBody3D = _bodies[part[4]][0]
	var joint: Joint3D
	# Eix transversal del cos: hi giren colzes i genolls.
	var across := _skel.global_basis.x.normalized()
	var along := -child.global_basis.y
	var kind: String = part[5]
	if CONES.has(kind):
		var cone := ConeTwistJoint3D.new()
		cone.swing_span = CONES[kind].x
		cone.twist_span = CONES[kind].y
		joint = cone
	else:
		var hinge := HingeJoint3D.new()
		hinge.set_flag(HingeJoint3D.FLAG_USE_LIMIT, true)
		# El genoll només es doblega enrere i el colze, endavant.
		var bent := _bend(part)
		var knee := kind == "knee"
		hinge.set_param(HingeJoint3D.PARAM_LIMIT_LOWER, -bent if knee else bent - HINGE_RANGE)
		hinge.set_param(HingeJoint3D.PARAM_LIMIT_UPPER, HINGE_RANGE - bent if knee else bent)
		joint = hinge
	add_child(joint)
	var anchor := _bone(part[0]).origin
	if joint is HingeJoint3D:
		# La frontissa gira al voltant del seu eix Z.
		var up := (along - across * along.dot(across)).normalized()
		joint.global_transform = Transform3D(Basis(up.cross(across), up, across), anchor)
	else:
		# El con s'obre al voltant de l'eix X.
		var side := along.cross(across).normalized()
		joint.global_transform = Transform3D(Basis(along, side, along.cross(side)), anchor)
	joint.node_a = joint.get_path_to(parent)
	joint.node_b = joint.get_path_to(child)


## Quant té ja doblegat el colze o el genoll en començar (radians).
func _bend(part: Array) -> float:
	var upper: Vector3 = (_bodies[part[4]][0] as RigidBody3D).global_basis.y
	var lower: Vector3 = (_bodies[part[0]][0] as RigidBody3D).global_basis.y
	return minf(upper.angle_to(lower), HINGE_RANGE)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(_skel) or not _skel.is_inside_tree():
		queue_free()
		return
	_pose()
	_time += delta
	# Si el cos ha rodat o lliscat lluny de qui l'ha abatut, frena'l: el
	# cadàver s'ha de trobar on ha caigut, no a l'altra punta de la sala.
	var away := pelvis_position() - _start_pos
	away.y = 0.0
	if away.length() > MAX_TRAVEL:
		for bone: String in _bodies:
			var body := _bodies[bone][0] as RigidBody3D
			body.linear_velocity.x *= TRAVEL_DAMP
			body.linear_velocity.z *= TRAVEL_DAMP
	var fastest := 0.0
	for bone: String in _bodies:
		fastest = maxf(fastest, (_bodies[bone][0] as RigidBody3D).linear_velocity.length())
	_still = _still + delta if fastest < REST_SPEED else 0.0
	if _still >= REST_TIME or _time >= TIME_LIMIT \
			or pelvis_position().y < _start_y - FALL_LIMIT:
		finish()


func pelvis_position() -> Vector3:
	return (_bodies["pelvis"][0] as RigidBody3D).global_position


## Passa la posició dels cossos als ossos.
func _pose() -> void:
	var inverse := _skel.global_transform.affine_inverse()
	for entry in _order:
		var index: int = entry[0]
		var link: Array = _bodies[entry[1]]
		var target: Transform3D = inverse * (link[0] as RigidBody3D).global_transform * link[1]
		var above := _skel.get_bone_parent(index)
		var local := (_skel.get_bone_global_pose(above).affine_inverse() if above >= 0
			else Transform3D.IDENTITY) * target
		_skel.set_bone_pose_rotation(index, local.basis.get_rotation_quaternion())
		if entry[1] == "pelvis":
			_skel.set_bone_pose_position(index, local.origin)


## Atura la física i deixa el cos tal com és.
func finish() -> void:
	_active.erase(self)
	if _bodies.is_empty():
		return
	set_physics_process(false)
	var where := pelvis_position()
	_bodies.clear()
	settled.emit(where)
	queue_free()


func _exit_tree() -> void:
	_active.erase(self)
