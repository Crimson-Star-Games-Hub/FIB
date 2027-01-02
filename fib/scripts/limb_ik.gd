extends RefCounted
## Cinemàtica inversa de dos ossos: cuixa-panxell-peu o braç-avantbraç-mà.
## Tot és en espai de l'esquelet; qui escriu les rotacions és l'animador, que
## després les sap desfer (`CharacterAnimator.write_rotation`).

## Estirament màxim: amb la cama del tot recta, el genoll faria salts.
const MAX_REACH := 0.997
const MIN_FOLD := 0.02


## Porta la punta de l'extremitat a `target`. `pole` és cap on ha de sortir el
## genoll o el colze i `end_rotation`, l'orientació final del peu o de la mà. `twist`
## és la part del gir de la punta sobre el seu eix que ja fa l'os del mig.
static func solve(animator, upper: int, lower: int, end: int, target: Vector3,
		pole: Vector3, end_rotation: Quaternion, twist := 0.0) -> void:
	var skel: Skeleton3D = animator.skeleton()
	var upper_pose := skel.get_bone_global_pose(upper)
	var lower_pose := skel.get_bone_global_pose(lower)
	var a := upper_pose.origin
	var thigh := lower_pose.origin - a
	var shin := skel.get_bone_global_pose(end).origin - lower_pose.origin
	var la := thigh.length()
	var lb := shin.length()
	var to := target - a
	if la < 0.001 or lb < 0.001 or to.length_squared() < 0.0001:
		return
	var dir := to.normalized()
	var dist := clampf(to.length(), absf(la - lb) + MIN_FOLD, (la + lb) * MAX_REACH)
	var side := pole - dir * pole.dot(dir)
	if side.length_squared() < 0.0001:
		return
	side = side.normalized()
	var cos_a := clampf((la * la + dist * dist - lb * lb) / (2.0 * la * dist), -1.0, 1.0)
	var joint := a + dir * (la * cos_a) + side * (la * sqrt(1.0 - cos_a * cos_a))
	var turn_upper := Quaternion(thigh / la, (joint - a).normalized())
	var upper_q := (turn_upper * upper_pose.basis.get_rotation_quaternion()).normalized()
	var turn_lower := Quaternion((turn_upper * shin).normalized(),
		(a + dir * dist - joint).normalized())
	var lower_q := (turn_lower * turn_upper
		* lower_pose.basis.get_rotation_quaternion()).normalized()
	if twist > 0.0:
		var axis := skel.get_bone_rest(end).origin.normalized()
		var local := lower_q.inverse() * end_rotation \
			* skel.get_bone_rest(end).basis.get_rotation_quaternion().inverse()
		var angle := wrapf(2.0 * atan2(Vector3(local.x, local.y, local.z).dot(axis), local.w), -PI, PI)
		lower_q = (lower_q * Quaternion(axis, angle * twist)).normalized()
	var parent := skel.get_bone_parent(upper)
	var parent_q := skel.get_bone_global_pose(parent).basis.get_rotation_quaternion() \
		if parent >= 0 else Quaternion.IDENTITY
	animator.write_rotation(upper, parent_q.inverse() * upper_q)
	animator.write_rotation(lower, upper_q.inverse() * lower_q)
	animator.write_rotation(end, lower_q.inverse() * end_rotation)
