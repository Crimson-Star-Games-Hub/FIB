class_name PoseLayer
extends RefCounted
## Retocs d'ossos per sobre de la postura d'un fotograma (peus i mirada).
##
## L'`AnimationPlayer` no torna a escriure els ossos que un clip no mou: sense
## desfer-los, els girs s'acumularien. `restore()` va abans de `CharacterAnimator`
## i només toca el que continua igual que ho vam deixar.

## Os → [valor del clip, valor aplicat].
var _rotations: Dictionary = {}
var _positions: Dictionary = {}


func restore(skel: Skeleton3D) -> void:
	for bone: int in _rotations:
		if skel.get_bone_pose_rotation(bone).is_equal_approx(_rotations[bone][1]):
			skel.set_bone_pose_rotation(bone, _rotations[bone][0])
	for bone: int in _positions:
		if skel.get_bone_pose_position(bone).is_equal_approx(_positions[bone][1]):
			skel.set_bone_pose_position(bone, _positions[bone][0])
	_rotations.clear()
	_positions.clear()


## Orienta l'os amb un gir global (espai de l'esquelet).
func set_global_rotation(skel: Skeleton3D, bone: int, rotation: Quaternion) -> void:
	var parent := skel.get_bone_parent(bone)
	var parent_q := Quaternion.IDENTITY
	if parent >= 0:
		parent_q = skel.get_bone_global_pose(parent).basis.get_rotation_quaternion()
	var before := skel.get_bone_pose_rotation(bone)
	skel.set_bone_pose_rotation(bone, (parent_q.inverse() * rotation).normalized())
	var first: Quaternion = _rotations[bone][0] if _rotations.has(bone) else before
	_rotations[bone] = [first, skel.get_bone_pose_rotation(bone)]


## Hi afegeix un gir, també en espai de l'esquelet.
func rotate(skel: Skeleton3D, bone: int, turn: Quaternion) -> void:
	set_global_rotation(skel, bone, turn * skel.get_bone_global_pose(bone).basis.get_rotation_quaternion())


func move(skel: Skeleton3D, bone: int, offset: Vector3) -> void:
	var parent := skel.get_bone_parent(bone)
	if parent >= 0:
		offset = skel.get_bone_global_pose(parent).basis.inverse() * offset
	var before := skel.get_bone_pose_position(bone)
	skel.set_bone_pose_position(bone, before + offset)
	var first: Vector3 = _positions[bone][0] if _positions.has(bone) else before
	_positions[bone] = [first, skel.get_bone_pose_position(bone)]
