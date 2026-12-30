class_name CharacterGaze
extends RefCounted
## Ulls d'un personatge. El coll i el cap els gira `character_motion.gd`; els ulls
## hi van de seguida i cobreixen el que el cap encara no ha girat, també quan
## assenteix o es balanceja.

## Angles màxims (radians): de costat i amunt/avall.
const EYE_YAW := 0.42
const EYE_PITCH := 0.26
## Més enllà d'això ho té al darrere i no ho mira.
const GIVE_UP := 1.95
const EYE_SPEED := 22.0
## Els ulls no es queden mai clavats: petits salts cada poc temps.
const DART := 0.035
const DART_MIN := 0.5
const DART_MAX := 2.4
## Més lluny d'això no es veuen.
const RANGE := 14.0
const PARAMETER := &"gaze"
## Dels ulls respecte de l'os del cap, amb el cap dret.
const EYES_FROM_HEAD := Vector3(0.0, 0.04, 0.09)

var _skeleton: Skeleton3D
var _head := -1
var _upright := Quaternion.IDENTITY
var _eyes: Array[MeshInstance3D] = []
var _look := Vector2.ZERO
var _written := Vector2.ZERO
var _dart := Vector2.ZERO
var _next_dart := 0.0


func _init(skel: Skeleton3D, base: Node) -> void:
	_skeleton = skel
	_head = skel.find_bone("head")
	if _head >= 0:
		_upright = skel.get_bone_global_rest(_head).basis.get_rotation_quaternion().inverse()
	for node in base.find_children("Eyes", "MeshInstance3D", true, false):
		_eyes.append(node)


## `target` és un punt del món, o `null` per mirar endavant.
func update(delta: float, target: Variant) -> void:
	if _head < 0 or not is_near():
		return
	_advance_darts(delta)
	var wanted := _dart
	if target is Vector3:
		var way := _skeleton.global_transform.affine_inverse() * (target as Vector3) - _eyes_origin()
		if absf(angles(way).x) < GIVE_UP:
			wanted += angles(_facing().inverse() * way)
	wanted = Vector2(clampf(wanted.x, -EYE_YAW, EYE_YAW), clampf(wanted.y, -EYE_PITCH, EYE_PITCH))
	_look = _look.lerp(wanted, 1.0 - exp(-EYE_SPEED * delta))
	if _look.distance_to(_written) > 0.004:
		_written = _look
		for eye in _eyes:
			eye.set_instance_shader_parameter(PARAMETER, _look)


func eyes() -> Vector2:
	return _look


## Punt del món on té els ulls, perquè els altres el mirin a la cara.
func eye_position() -> Vector3:
	return _skeleton.global_transform * _eyes_origin()


func is_near() -> bool:
	if not _skeleton.is_inside_tree():
		return false
	var camera := _skeleton.get_viewport().get_camera_3d()
	return camera != null \
		and camera.global_position.distance_squared_to(_skeleton.global_position) < RANGE * RANGE


## Angle cap a l'esquerra del personatge (+X) i cap amunt d'una direcció.
static func angles(direction: Vector3) -> Vector2:
	return Vector2(atan2(direction.x, direction.z),
		atan2(direction.y, Vector2(direction.x, direction.z).length()))


func _eyes_origin() -> Vector3:
	return _skeleton.get_bone_global_pose(_head).origin + _facing() * EYES_FROM_HEAD


## Orientació del cap: porta el davant (+Z) cap on mira ara.
func _facing() -> Quaternion:
	return _skeleton.get_bone_global_pose(_head).basis.get_rotation_quaternion() * _upright


func _advance_darts(delta: float) -> void:
	_next_dart -= delta
	if _next_dart <= 0.0:
		_next_dart = randf_range(DART_MIN, DART_MAX)
		_dart = Vector2(randf_range(-1.0, 1.0), randf_range(-0.6, 0.6)) * DART
