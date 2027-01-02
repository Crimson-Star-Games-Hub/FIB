extends RefCounted
## Mans a l'arma dels personatges. Apuntant, l'arma es col·loca davant dels ulls
## i són els braços els que hi van (`LimbIk`): el canó queda recte cap al blanc i
## la mà esquerra aguanta el guardamà o la culata. També porta la recàrrega.

const LimbIk := preload("res://scripts/limb_ik.gd")

## Les postures de mans i dits són les del jugador, calculades sobre la malla de cada
## arma (`weapon_grips.json`): `FirstPersonArms` en té la taula.
## Separació entre canells a partir de la qual l'esquerra va al guardamà: més juntes,
## les dues mans abracen el puny d'una pistola.
const LONG_GAP := 0.12
const FINGER_BONES: Array[String] = ["thumb", "index", "middle", "ring", "pinky"]
## Lloc de l'arma respecte de la base del coll, mirant endavant (+Z), per a una cama de
## 0,87 m. Les llargues, amb la culata a l'espatlla; la pistola, amb la mira als ulls.
const HOLD_LONG := Vector3(-0.095, 0.015, 0.0)
const HOLD_PISTOL := Vector3(-0.02, 0.03, 0.53)
## On recolza la culata, i el mínim que cal davant del coll perquè hi càpiga el braç dret.
const SHOULDER_POCKET := 0.06
const LONG_MIN_AHEAD := 0.36
## Arma avall mentre recarrega, i arma baixa quan no apunta.
const HOLD_RELOAD := Vector3(-0.08, -0.22, 0.40)
const HOLD_READY_LONG := Vector3(-0.06, -0.27, 0.36)
const HOLD_READY_PISTOL := Vector3(-0.02, -0.33, 0.47)
const READY_TILT := 0.62
const RELOAD_TILT := -0.55
const RELOAD_ROLL := 0.45
## Del canell al mig del palmell, i gruix del palmell.
const PALM_LENGTH := 0.085
const PALM_DEPTH := 0.028
## Moviments de la mà esquerra en una recàrrega: moment i lloc (0 arma, 1 butxaca).
const RELOAD_KEYS := [[0.0, 0.0], [0.16, 0.0], [0.34, 1.0], [0.46, 1.0], [0.66, 0.0],
	[0.74, 0.35], [0.84, 0.0], [1.0, 0.0]]
## Si el braç esquerre no arriba al guardamà, la mà recula fins aquí (metres).
const SLIDE_MAX := 0.14
const SLIDE_STEP := 0.01
## Quant busca el colze la línia de la mà, perquè el canell no quedi doblegat.
const ELBOW_FOLLOW := 0.7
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
## Part del gir de la mà que ja fa l'avantbraç, com el cúbit i el radi: si tot el gir
## cau al canell, la malla s'hi escanya.
const FOREARM_TWIST := 0.6
const RECOIL_BACK := 0.055
const RECOIL_RISE := 0.20


## Postura de les mans del jugador amb aquesta arma (buida si no en té).
static func hands(weapon_id: StringName) -> Dictionary:
	return FirstPersonArms.grips().get(weapon_id, {})


static func grip_ids() -> Array:
	return FirstPersonArms.grips().keys()


static func is_long(weapon_id: StringName) -> bool:
	var grip := hands(weapon_id)
	return grip.has("left") and (grip["left"]["pos"] as Vector3) \
		.distance_to(grip["right"]["pos"]) > LONG_GAP


## Lloc d'un os de la mà respecte de l'arma. A la taula, el gir és respecte del repòs.
static func hand_pose(animator, side: String, hand: Dictionary) -> Transform3D:
	var skel: Skeleton3D = animator.skeleton()
	var rest := skel.get_bone_global_rest(animator.bone_index("hand" + side)).basis
	return Transform3D(Basis((hand["rot"] as Quaternion) * rest.get_rotation_quaternion()), hand["pos"])


## `offset` és la transformació de l'arma respecte de la mà dreta. `recoil` i
## `reload` van de 0 a 1 (`reload` < 0: no recarrega). `aim` és quant apunta: a 0,
## porta l'arma baixa i a punt. `stock` és el que surt l'arma per darrere del puny.
static func apply(animator, weapon_id: StringName, offset: Transform3D, stock: float, weight: float,
		aim_weight: float, pitch: float, recoil: float, reload: float) -> void:
	var skel: Skeleton3D = animator.skeleton()
	var hand_r: int = animator.bone_index("hand_r")
	if hand_r < 0 or animator.bone_index("hand_l") < 0 or weight <= 0.001:
		return
	var long := is_long(weapon_id)
	var anchor := skel.get_bone_global_pose(animator.bone_index("neck_01")).origin
	var busy := 0.0
	if reload >= 0.0:
		busy = smoothstep(0.0, 0.14, reload) * (1.0 - smoothstep(0.88, 1.0, reload))
	var size: float = animator.motion.leg_length() / 0.87
	var aimed := HOLD_PISTOL * size
	if long:
		aimed = HOLD_LONG * size
		aimed.z = maxf(LONG_MIN_AHEAD * size, SHOULDER_POCKET + stock)
	var hold := ((HOLD_READY_LONG if long else HOLD_READY_PISTOL) * size).lerp(Quaternion(Vector3.RIGHT, pitch) * aimed, aim_weight) \
		.lerp(HOLD_RELOAD * size, busy)
	var turn := Quaternion(Vector3.RIGHT,
		lerpf(lerpf(READY_TILT, pitch, aim_weight), RELOAD_TILT, busy) - recoil * RECOIL_RISE)
	hold -= Vector3(0.0, 0.0, recoil * RECOIL_BACK)
	# El canó canònic apunta a -Z i el personatge mira cap a +Z.
	var aim := turn * Quaternion(Vector3.BACK, RELOAD_ROLL * busy) * Quaternion(Vector3.UP, PI)
	var goal := Transform3D(Basis(aim), anchor + hold) * offset.affine_inverse()
	_reach(animator, skel, "_r", goal.origin, goal.basis.get_rotation_quaternion(),
		Vector3(-0.75, -0.65, 0.0) if long else Vector3(-0.45, -0.9, 0.0), weight)
	var grip := hands(weapon_id)
	if not grip.has("left"):
		return
	# La dreta pot no arribar-hi del tot: l'esquerra busca l'arma on és de debò.
	var held := skel.get_bone_global_pose(hand_r) * offset
	var support := held * hand_pose(animator, "_l", grip["left"])
	if long:
		support.origin += held.basis.z.normalized() * _slide(animator, skel, support.origin, held.basis.z.normalized())
	if reload >= 0.0:
		support.origin = support.origin.lerp(POCKET * size, _pocket(reload))
	_reach(animator, skel, "_l", support.origin, support.basis.get_rotation_quaternion(),
		Vector3(0.55, -0.85, 0.0), weight)


## Les dues mans al mànec d'una arma cos a cos que és a `weapon` (espai de l'esquelet).
static func hold_handle(animator, weapon: Transform3D, grip: Dictionary, weight: float) -> void:
	var skel: Skeleton3D = animator.skeleton()
	if animator.bone_index("hand_r") < 0 or animator.bone_index("hand_l") < 0 or weight <= 0.001:
		return
	var right := hand_pose(animator, "_r", grip["right"])
	var goal := weapon * right
	_reach(animator, skel, "_r", goal.origin, goal.basis.get_rotation_quaternion(),
		Vector3(-0.8, -0.6, 0.0), weight)
	var held := skel.get_bone_global_pose(animator.bone_index("hand_r")) * right.affine_inverse()
	goal = held * hand_pose(animator, "_l", grip["left"])
	_reach(animator, skel, "_l", goal.origin, goal.basis.get_rotation_quaternion(),
		Vector3(0.8, -0.6, 0.0), weight)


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
## al clip i a 1, puny tancat. El puny surt del repòs de l'os i no del clip, que ja
## porta els dits mig plegats: sumant-los, les puntes sortien pel dors de la mà.
static func close_hand(animator, out: Dictionary, side: String, weight: float) -> void:
	if weight <= 0.001:
		return
	for joint in FINGER_CURL.size():
		var curl := Quaternion(Vector3.RIGHT, FINGER_CURL[joint])
		for finger in FINGERS:
			_curl(animator, out, "%s_0%d%s" % [finger, joint + 1, side], curl, weight)
		var thumb := Quaternion(Vector3.RIGHT, THUMB_CURL[joint])
		if joint == 0:
			thumb = Quaternion(Vector3.UP, THUMB_ACROSS * (1.0 if side == "_r" else -1.0)) * thumb
		_curl(animator, out, "thumb_0%d%s" % [joint + 1, side], thumb, weight)


## Com `close_hand`, però amb els dits de la taula, tancats sobre l'arma. Cada gir de
## la taula és respecte de la mà, en eixos de l'esquelet en repòs.
static func grip_hand(animator, out: Dictionary, side: String, fingers: Dictionary,
		weight: float) -> void:
	if weight <= 0.001:
		return
	var skel: Skeleton3D = animator.skeleton()
	for finger in FINGER_BONES:
		var above := Quaternion.IDENTITY
		for joint in 3:
			var bone := "%s_0%d" % [finger, joint + 1]
			var index: int = animator.bone_index(bone + side)
			if index < 0:
				break
			var turn: Quaternion = fingers[bone]
			var parent := skel.get_bone_global_rest(skel.get_bone_parent(index)).basis.get_rotation_quaternion()
			var rest := skel.get_bone_global_rest(index).basis.get_rotation_quaternion()
			out[index] = [((above * parent).inverse() * turn * rest).normalized(), minf(weight, 1.0)]
			above = turn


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


## Quant ha de recular la mà pel guardamà perquè el braç esquerre hi arribi.
static func _slide(animator, skel: Skeleton3D, at: Vector3, back: Vector3) -> float:
	var shoulder := skel.get_bone_global_pose(animator.bone_index("upperarm_l")).origin
	var elbow := skel.get_bone_global_pose(animator.bone_index("lowerarm_l")).origin
	var wrist := skel.get_bone_global_pose(animator.bone_index("hand_l")).origin
	var reach := (shoulder.distance_to(elbow) + elbow.distance_to(wrist)) * LimbIk.MAX_REACH
	var slide := 0.0
	while slide < SLIDE_MAX and shoulder.distance_to(at + back * slide) > reach:
		slide += SLIDE_STEP
	return slide


static func _reach(animator, skel: Skeleton3D, side: String, where: Vector3, rotation: Quaternion,
		pole: Vector3, weight: float) -> void:
	var hand: int = animator.bone_index("hand" + side)
	var now := skel.get_bone_global_pose(hand)
	# Amb el colze al darrere dels dits, l'avantbraç hi va de dret.
	var fingers := rotation * skel.get_bone_rest(animator.bone_index("middle_01" + side)).origin.normalized()
	LimbIk.solve(animator, animator.bone_index("upperarm" + side),
		animator.bone_index("lowerarm" + side), hand, now.origin.lerp(where, weight),
		pole.normalized() - fingers * ELBOW_FOLLOW,
		now.basis.get_rotation_quaternion().slerp(rotation, weight), FOREARM_TWIST * weight)


## Quant surt el model per darrere del puny (la culata), en metres.
static func stock_length(model: Node3D) -> float:
	var back := 0.0
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		var to_model := mesh.transform
		var parent := mesh.get_parent()
		while parent != model and parent is Node3D:
			to_model = (parent as Node3D).transform * to_model
			parent = parent.get_parent()
		back = maxf(back, (to_model * mesh.get_aabb()).end.z)
	return back
