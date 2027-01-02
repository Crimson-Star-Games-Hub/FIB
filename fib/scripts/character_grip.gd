extends RefCounted
## Mans a l'arma dels personatges. Apuntant, l'arma es col·loca davant dels ulls
## i són els braços els que hi van (`LimbIk`): el canó queda recte cap al blanc i
## la mà esquerra aguanta el guardamà o la culata. També porta la recàrrega.

const LimbIk := preload("res://scripts/limb_ik.gd")

## Armes que s'encaren a l'espatlla; la resta s'agafen com una pistola.
const LONG_WEAPONS: Array[StringName] = [&"escopeta_rovell", &"arc_voltage",
	&"mauser_m43", &"cetme_c", &"dragunov_svd"]
## Lloc de la mà dreta respecte de la base del coll, mirant endavant (+Z).
const HOLD_LONG := Vector3(-0.115, -0.06, 0.27)
const HOLD_PISTOL := Vector3(-0.035, -0.075, 0.49)
## Arma avall mentre recarrega, i arma baixa quan no apunta.
const HOLD_RELOAD := Vector3(-0.10, -0.27, 0.30)
const HOLD_READY := Vector3(-0.09, -0.30, 0.27)
const READY_TILT := 0.62
const RELOAD_TILT := -0.55
const RELOAD_ROLL := 0.45
## Mà esquerra respecte de l'arma (canó cap a -Z): on toca el palmell, cap on van
## els dits i cap on mira el palmell.
## A les armes llargues el punt és la base del guardamà de cada model, a l'abast del
## braç: més endavant, el braç s'estira del tot i la mà queda a l'aire.
const SUPPORT_LONG := {
	&"escopeta_rovell": [Vector3(0.019, 0.010, -0.16), Vector3(0.90, 0.0, -0.43), Vector3.UP],
	&"arc_voltage": [Vector3(0.015, -0.014, -0.16), Vector3(0.90, 0.0, -0.43), Vector3.UP],
}
const SUPPORT_PISTOL := [Vector3(0.0, -0.05, 0.0), Vector3(0.25, -0.25, -0.94), Vector3.RIGHT]
## Del canell al mig del palmell, i gruix del palmell.
const PALM_LENGTH := 0.085
const PALM_DEPTH := 0.028
## El palmell no mira ben bé al +X de l'os: amb aquest gir queda pla sota el guardamà.
const CRADLE_ROLL := 0.95
## Moviments de la mà esquerra en una recàrrega: moment i lloc (0 arma, 1 butxaca).
const RELOAD_KEYS := [[0.0, 0.0], [0.16, 0.0], [0.34, 1.0], [0.46, 1.0], [0.66, 0.0],
	[0.74, 0.35], [0.84, 0.0], [1.0, 0.0]]
const POCKET := Vector3(0.17, 0.96, 0.10)
## Mans al cap: lloc de cada canell respecte de l'os del cap.
const SHIELD := Vector3(0.12, 0.07, 0.03)
## Empunyadura d'una arma fixa: del seu eix al palmell.
const HANDLE_DEPTH := 0.036
## Mà tancada en puny: gir de cada falange, de l'arrel a la punta. Els nusos dels
## dits giren sobre l'eix X de l'os, igual a les dues mans: sobre el Z es torcen de
## costat. El polze, a més, creua el palmell (Y, mirallat) i es posa sobre els dits.
const FINGERS: Array[String] = ["index", "middle", "ring", "pinky"]
const FINGER_CURL: Array[float] = [1.30, 1.70, 0.30]
const THUMB_CURL: Array[float] = [0.30, 0.80, 0.80]
const THUMB_ACROSS := -0.35
## Mà oberta sota un guardamà: els dits es dobleguen a l'arrel i pugen pel costat.
const CRADLE_CURL: Array[float] = [1.25, 0.45, 0.30]
const CRADLE_THUMB: Array[float] = [0.0, 0.15, 0.20]
const CRADLE_ACROSS := 0.40
const RECOIL_BACK := 0.055
const RECOIL_RISE := 0.20


static func is_long(weapon_id: StringName) -> bool:
	return weapon_id in LONG_WEAPONS


## `offset` és la transformació de l'arma respecte de la mà dreta. `recoil` i
## `reload` van de 0 a 1 (`reload` < 0: no recarrega). `aim` és quant apunta: a 0,
## porta l'arma baixa i a punt.
static func apply(animator, weapon_id: StringName, offset: Transform3D, weight: float,
		aim_weight: float, pitch: float, recoil: float, reload: float) -> void:
	var skel: Skeleton3D = animator.skeleton()
	var hand_r: int = animator.bone_index("hand_r")
	var hand_l: int = animator.bone_index("hand_l")
	if hand_r < 0 or hand_l < 0 or weight <= 0.001:
		return
	var long := is_long(weapon_id)
	var anchor := skel.get_bone_global_pose(animator.bone_index("neck_01")).origin
	var busy := 0.0
	if reload >= 0.0:
		busy = smoothstep(0.0, 0.14, reload) * (1.0 - smoothstep(0.88, 1.0, reload))
	var hold := HOLD_READY.lerp(Quaternion(Vector3.RIGHT, pitch)
		* (HOLD_LONG if long else HOLD_PISTOL), aim_weight).lerp(HOLD_RELOAD, busy)
	var turn := Quaternion(Vector3.RIGHT,
		lerpf(lerpf(READY_TILT, pitch, aim_weight), RELOAD_TILT, busy) - recoil * RECOIL_RISE)
	hold -= Vector3(0.0, 0.0, recoil * RECOIL_BACK)
	# El canó canònic apunta a -Z i el personatge mira cap a +Z.
	var aim := turn * Quaternion(Vector3.BACK, RELOAD_ROLL * busy) * Quaternion(Vector3.UP, PI)
	var weapon := Transform3D(Basis(aim), anchor + hold)
	var goal := weapon * offset.affine_inverse()
	_reach(animator, skel, "_r", goal.origin, goal.basis.get_rotation_quaternion(),
		Vector3(-0.75, -0.65, 0.0) if long else Vector3(-0.45, -0.9, 0.0), weight)
	# La dreta pot no arribar-hi del tot: l'esquerra busca l'arma on és de debò.
	weapon = skel.get_bone_global_pose(hand_r) * offset
	# Els dits de la mà van cap al seu +Y; el palmell de l'esquerra mira al +X.
	var hint: Array = SUPPORT_LONG[weapon_id] if long else SUPPORT_PISTOL
	var fingers := (hint[1] as Vector3).normalized()
	var palm := ((hint[2] as Vector3) - fingers * fingers.dot(hint[2])).normalized()
	var wrist: Vector3 = hint[0] - fingers * PALM_LENGTH - palm * PALM_DEPTH
	var support := weapon * wrist
	if reload >= 0.0:
		support = support.lerp(POCKET * animator.motion.leg_length() / 0.87, _pocket(reload))
	var facing := (weapon.basis * Basis(palm, fingers, palm.cross(fingers))) \
		.get_rotation_quaternion()
	if long:
		facing *= Quaternion(Vector3.UP, CRADLE_ROLL)
	_reach(animator, skel, "_l", support, facing, Vector3(0.55, -0.85, 0.0), weight)


## Les dues mans a les empunyadures verticals d'una arma fixa: palmells cap a dins i polzes amunt.
static func hold_mounted(animator, mount: Dictionary) -> void:
	var skel: Skeleton3D = animator.skeleton()
	if not skel.is_inside_tree() or animator.bone_index("hand_r") < 0 or animator.bone_index("hand_l") < 0:
		return
	var local := skel.global_transform.affine_inverse()
	var ahead := (local.basis * (mount["ahead"] as Vector3)).normalized()
	for side: String in ["_r", "_l"]:
		var out := -1.0 if side == "_r" else 1.0
		var palm := Vector3.UP.cross(ahead).normalized() * -out
		var thumb := ahead.cross(palm) * -out
		var wrist: Vector3 = local * (mount[side] as Vector3) - ahead * PALM_LENGTH - palm * HANDLE_DEPTH
		# El +X de la mà esquerra surt pel palmell; el de la dreta, pel dors.
		var turn := Basis(palm * out, ahead, thumb).get_rotation_quaternion()
		_reach(animator, skel, side, wrist, turn, Vector3(out * 0.7, -0.75, -0.1), 1.0)


## Mans al cap, per a qui s'encongeix de por.
static func shield_head(animator, weight: float) -> void:
	var skel: Skeleton3D = animator.skeleton()
	var head_index: int = animator.bone_index("head")
	if head_index < 0 or weight <= 0.001:
		return
	var head := skel.get_bone_global_pose(head_index)
	var turn: Quaternion = head.basis.get_rotation_quaternion() \
		* animator.reference_rotation(head_index).inverse()
	for side: String in ["_r", "_l"]:
		var out := -1.0 if side == "_r" else 1.0
		var hand: int = animator.bone_index("hand" + side)
		var now := skel.get_bone_global_pose(hand).basis.get_rotation_quaternion()
		_reach(animator, skel, side, head.origin + turn * Vector3(SHIELD.x * out, SHIELD.y, SHIELD.z),
			Quaternion(Vector3.BACK, out * 0.8) * now, Vector3(out * 0.8, -0.3, 0.6), weight)


## Afegeix a `out` (os → [gir local, pes]) els dits d'una mà: a `weight` 0 queda com
## al clip i a 1, puny tancat (o, amb `cradle`, sota un guardamà). El puny surt del repòs de l'os i no del clip, que ja
## porta els dits mig plegats: sumant-los, les puntes sortien pel dors de la mà.
static func close_hand(animator, out: Dictionary, side: String, weight: float,
		cradle := false) -> void:
	if weight <= 0.001:
		return
	var fingers := CRADLE_CURL if cradle else FINGER_CURL
	var thumbs := CRADLE_THUMB if cradle else THUMB_CURL
	for joint in fingers.size():
		var curl := Quaternion(Vector3.RIGHT, fingers[joint])
		for finger in FINGERS:
			_curl(animator, out, "%s_0%d%s" % [finger, joint + 1, side], curl, weight)
		var thumb := Quaternion(Vector3.RIGHT, thumbs[joint])
		if joint == 0:
			thumb = Quaternion(Vector3.UP,
				(CRADLE_ACROSS if cradle else THUMB_ACROSS) * (1.0 if side == "_r" else -1.0)) * thumb
		_curl(animator, out, "thumb_0%d%s" % [joint + 1, side], thumb, weight)


static func _curl(animator, out: Dictionary, bone: String, turn: Quaternion,
		weight: float) -> void:
	var index: int = animator.bone_index(bone)
	if index >= 0:
		var rest: Quaternion = animator.skeleton().get_bone_rest(index).basis.get_rotation_quaternion()
		out[index] = [(rest * turn).normalized(), minf(weight, 1.0)]


static func _pocket(t: float) -> float:
	for i in range(1, RELOAD_KEYS.size()):
		if t <= float(RELOAD_KEYS[i][0]):
			var from: Array = RELOAD_KEYS[i - 1]
			return lerpf(from[1], RELOAD_KEYS[i][1],
				smoothstep(float(from[0]), float(RELOAD_KEYS[i][0]), t))
	return 0.0


static func _reach(animator, skel: Skeleton3D, side: String, where: Vector3, rotation: Quaternion,
		pole: Vector3, weight: float) -> void:
	var hand: int = animator.bone_index("hand" + side)
	var now := skel.get_bone_global_pose(hand)
	LimbIk.solve(animator, animator.bone_index("upperarm" + side),
		animator.bone_index("lowerarm" + side), hand, now.origin.lerp(where, weight), pole,
		now.basis.get_rotation_quaternion().slerp(rotation, weight))
