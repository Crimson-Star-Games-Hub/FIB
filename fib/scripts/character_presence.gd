class_name CharacterPresence
extends RefCounted
## Relació d'un `ModularCharacter` amb el que té al voltant: peus al terra i mirada.
## S'aplica després de `CharacterAnimator` i només a prop de la càmera.

const RANGE := 14.0

## Punt del món que mira (`Vector3`), node que segueix (`Node3D`) o `null`.
var look_at: Variant = null
## Cert mentre els peus han de tocar a terra (no assegut, estirat ni a l'aire).
var grounded := false
## Cert si la boca ha de seguir la veu gravada que sona (`VoiceMouth`).
var voiced := false

var _layer := PoseLayer.new()
var _feet := CharacterFeet.new()
var _gaze := CharacterGaze.new()
var _skeleton: Skeleton3D
var _exclude: Array[RID] = []
var _mask := 1
var _body: Node


func _init(skel: Skeleton3D, base: Node) -> void:
	_skeleton = skel
	_feet.bind(skel)
	_gaze.bind(skel, base)


## Cos físic del personatge, perquè els raigs cap a terra no hi topin.
func set_body(body: CollisionObject3D) -> void:
	_body = body
	_exclude = [body.get_rid()]
	_mask = body.collision_mask


## Desfà els retocs del fotograma anterior; va abans de l'animació procedural.
func restore() -> void:
	_layer.restore(_skeleton)


func apply(delta: float) -> void:
	if not is_near():
		return
	if _body != null:
		_feet.apply(_skeleton, _layer, delta, grounded, _ground)
	_gaze.apply(_skeleton, _layer, delta, _target())


func is_near() -> bool:
	if not _skeleton.is_inside_tree():
		return false
	var camera := _skeleton.get_viewport().get_camera_3d()
	return camera != null and camera.global_position.distance_squared_to(_skeleton.global_position) < RANGE * RANGE


## Ulls del personatge, en coordenades del món.
func eye_position() -> Vector3:
	var head := _skeleton.find_bone("head")
	return _skeleton.global_transform * (_skeleton.get_bone_global_pose(head).origin + Vector3(0.0, 0.04, 0.09))


func _target() -> Variant:
	if look_at is Vector3:
		return look_at
	if not is_instance_valid(look_at) or not (look_at as Node3D).is_inside_tree():
		return null
	if (look_at as Node3D).has_method("eye_position"):
		return look_at.eye_position()
	return (look_at as Node3D).global_position


func _ground(at: Vector3) -> Dictionary:
	return GroundProbe.at(_skeleton.get_world_3d(), at, _exclude, _mask, _body)
