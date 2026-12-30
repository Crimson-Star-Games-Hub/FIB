class_name CharacterGaze
extends RefCounted
## Mirada d'un personatge: els ulls van de seguida cap al que mira, el cap i el
## coll els segueixen més a poc a poc, i els ulls compensen el moviment del cap.

## Angles màxims (radians): ulls de costat i amunt/avall, i cap més coll.
const EYE_YAW := 0.42
const EYE_PITCH := 0.26
const HEAD_YAW := 0.95
const HEAD_PITCH := 0.40
## Més enllà d'això ho té al darrere i no s'hi gira.
const GIVE_UP := 1.9
## Part del gir que fa el cap; la resta la fan els ulls.
const HEAD_SHARE := 0.75
const NECK_SHARE := 0.35
const HEAD_SPEED := 5.0
const EYE_SPEED := 22.0
const BLEND := 3.0
## Els ulls no es queden mai clavats: petits salts cada poc temps.
const DART := 0.035
const DART_MIN := 0.5
const DART_MAX := 2.4
const PARAMETER := &"gaze"

var _neck := -1
var _head := -1
var _forward := Quaternion.IDENTITY
var _eyes: Array[MeshInstance3D] = []
var _weight := 0.0
var _turn := Vector2.ZERO
var _look := Vector2.ZERO
var _written := Vector2.ZERO
var _dart := Vector2.ZERO
var _next_dart := 0.0


func bind(skel: Skeleton3D, base: Node) -> void:
	_neck = skel.find_bone("neck_01")
	_head = skel.find_bone("head")
	if _head >= 0:
		_forward = skel.get_bone_global_rest(_head).basis.get_rotation_quaternion().inverse()
	for node in base.find_children("Eyes", "MeshInstance3D", true, false):
		_eyes.append(node)


## `target` és un punt del món, o `null` per mirar endavant.
func apply(skel: Skeleton3D, layer: PoseLayer, delta: float, target: Variant) -> void:
	if _head < 0 or _neck < 0:
		return
	_advance_darts(delta)
	var facing := _facing(skel)
	var wanted := angles(facing * Vector3.BACK)
	var seen := false
	if target != null:
		var from := skel.get_bone_global_pose(_head).origin + facing * Vector3(0.0, 0.04, 0.09)
		wanted = angles(skel.global_transform.affine_inverse() * (target as Vector3) - from)
		seen = absf(wanted.x) < GIVE_UP
	_weight = move_toward(_weight, 1.0 if seen else 0.0, delta * BLEND)
	var now := angles(facing * Vector3.BACK)
	if _weight > 0.0:
		var need := Vector2.ZERO
		if seen:
			need = (wanted - now) * HEAD_SHARE
			need = Vector2(clampf(need.x, -HEAD_YAW - now.x, HEAD_YAW - now.x),
				clampf(need.y, -HEAD_PITCH - now.y, HEAD_PITCH - now.y))
		_turn = _turn.lerp(need, 1.0 - exp(-HEAD_SPEED * delta))
		var turn := _turn * smoothstep(0.0, 1.0, _weight)
		layer.rotate(skel, _neck, _rotation(turn * NECK_SHARE, now.x))
		layer.rotate(skel, _head, _rotation(turn * (1.0 - NECK_SHARE), now.x))
	else:
		_turn = Vector2.ZERO
	var eyes := _dart
	if seen:
		# El que queda per mirar, vist des del cap tal com ha acabat.
		var direction := _direction(wanted)
		eyes += angles(_facing(skel).inverse() * direction)
	eyes = Vector2(clampf(eyes.x, -EYE_YAW, EYE_YAW), clampf(eyes.y, -EYE_PITCH, EYE_PITCH))
	_look = _look.lerp(eyes, 1.0 - exp(-EYE_SPEED * delta))
	if _look.distance_to(_written) > 0.004:
		_written = _look
		for eye in _eyes:
			eye.set_instance_shader_parameter(PARAMETER, _look)


func eyes() -> Vector2:
	return _look


func head_turn() -> Vector2:
	return _turn * _weight


## Angle cap a l'esquerra del personatge (+X) i cap amunt d'una direcció.
static func angles(direction: Vector3) -> Vector2:
	return Vector2(atan2(direction.x, direction.z),
		atan2(direction.y, Vector2(direction.x, direction.z).length()))


static func _direction(angle: Vector2) -> Vector3:
	return Vector3(sin(angle.x) * cos(angle.y), sin(angle.y), cos(angle.x) * cos(angle.y))


## Gira de costat al voltant de la vertical i amunt respecte de cap on ja mirava.
static func _rotation(turn: Vector2, yaw: float) -> Quaternion:
	var side := Vector3(cos(yaw), 0.0, -sin(yaw))
	return Quaternion(Vector3.UP, turn.x) * Quaternion(side, -turn.y)


## Orientació del cap: porta el davant (+Z) cap on mira ara.
func _facing(skel: Skeleton3D) -> Quaternion:
	return skel.get_bone_global_pose(_head).basis.get_rotation_quaternion() * _forward


func _advance_darts(delta: float) -> void:
	_next_dart -= delta
	if _next_dart <= 0.0:
		_next_dart = randf_range(DART_MIN, DART_MAX)
		_dart = Vector2(randf_range(-1.0, 1.0), randf_range(-0.6, 0.6)) * DART
