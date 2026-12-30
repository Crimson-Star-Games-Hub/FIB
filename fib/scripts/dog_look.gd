extends SkeletonModifier3D
## Vida a sobre dels clips del gos mutant: el cap segueix el que mira, el cos es
## corba i s'inclina en girar i la cua fa de contrapès. S'aplica després de
## l'animació, sense tocar-la.

const HEAD := {"tripo__Head_0": 0.4, "tripo__Head_1": 0.35, "tripo__Head_2": 0.25}
const CHEST := {"tripo__Spine_2": 0.5, "tripo__Spine_3": 0.5}
const TAIL := {"tripo__Tail_0": 0.4, "tripo__Tail_1": 0.3, "tripo__Tail_2": 0.3}
const PELVIS := "tripo__Spine_1"
const MAX_YAW := 1.25
const MAX_PITCH := 0.55
const LOOK_SPEED := 7.0
## Corba i inclinació (radians) per cada radian per segon de gir.
const BEND := 0.09
const LEAN := 0.045
const MAX_BEND := 0.35
const MAX_LEAN := 0.2
const BODY_SPEED := 6.0

## Punt del món que mira, o null.
var target: Variant = null
## Velocitat de gir del cos (rad/s, positiva cap a la seva esquerra).
var yaw_rate := 0.0
## Mentre mossega o acusa un cop, el clip mana.
var hold := false

var _yaw := 0.0
var _pitch := 0.0
var _turn := 0.0


func _process_modification_with_delta(delta: float) -> void:
	var skel := get_skeleton()
	if skel == null:
		return
	var want := Vector2.ZERO
	if target is Vector3 and not hold:
		want = _angles_to(skel, target)
	_yaw = lerpf(_yaw, want.x, minf(1.0, delta * LOOK_SPEED))
	_pitch = lerpf(_pitch, want.y, minf(1.0, delta * LOOK_SPEED))
	_turn = lerpf(_turn, 0.0 if hold else yaw_rate, minf(1.0, delta * BODY_SPEED))
	var bend := clampf(_turn * BEND, -MAX_BEND, MAX_BEND)
	_rotate(skel, PELVIS, Quaternion(Vector3.RIGHT, clampf(-_turn * LEAN, -MAX_LEAN, MAX_LEAN)))
	for bone: String in CHEST:
		_rotate(skel, bone, Quaternion(Vector3.UP, bend * CHEST[bone]))
	for bone: String in TAIL:
		_rotate(skel, bone, Quaternion(Vector3.UP, bend * 1.4 * TAIL[bone]))
	for bone: String in HEAD:
		var share: float = HEAD[bone]
		var side := Quaternion(Vector3.UP, _yaw * share)
		_rotate(skel, bone, side * Quaternion(Vector3.BACK, _pitch * share))


## Gir i inclinació que ha de fer el cap (el model mira cap a +X).
func _angles_to(skel: Skeleton3D, point: Vector3) -> Vector2:
	var head := skel.get_bone_global_pose(skel.find_bone("tripo__Head_0")).origin
	var to := skel.global_transform.affine_inverse() * point - head
	var yaw := atan2(-to.z, to.x)
	# El que té just al darrere no el segueix: es trencaria el coll.
	if absf(yaw) > 2.4:
		return Vector2.ZERO
	return Vector2(clampf(yaw, -MAX_YAW, MAX_YAW),
		clampf(atan2(to.y, Vector2(to.x, to.z).length()), -MAX_PITCH, MAX_PITCH))


static func _rotate(skel: Skeleton3D, bone_name: String, turn: Quaternion) -> void:
	var bone := skel.find_bone(bone_name)
	if bone < 0:
		return
	var pose := skel.get_bone_global_pose(bone)
	pose.basis = Basis(turn) * pose.basis
	skel.set_bone_global_pose(bone, pose)
