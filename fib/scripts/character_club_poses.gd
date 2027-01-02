extends RefCounted
## Armes cos a cos que s'agafen amb dues mans. Aquí mana l'arma: cada clau diu on és
## el mànec i cap on apunta la punta, i els dos braços hi van amb `CharacterGrip`.
## El tronc, l'avanç i els moments del cop són els de `character_attack_poses.gd`.

const AttackPoses := preload("res://scripts/character_attack_poses.gd")
const Grip := preload("res://scripts/character_grip.gd")

const TWO_HANDED: Array[StringName] = [&"bat_violencia", &"katana"]
## Alçada de cada canell al mànec del bat. El jugador l'agafa amb una sola mà.
const BAT := &"bat_violencia"
const BAT_RIGHT := 0.139
const BAT_LEFT := 0.046

## Mànec respecte de la base del coll i direcció de la punta, amb el pit mirant a +Z
## (+X és la seva esquerra). Giren amb el tronc.
const GUARD := [Vector3(-0.13, -0.24, 0.25), Vector3(-0.30, 0.90, -0.20)]
## Una fila per cada clau del mateix cop a `AttackPoses.KEYS`.
const KEYS := {
	AttackPoses.OVERHEAD: [
		[Vector3(-0.13, 0.17, 0.22), Vector3(-0.15, 0.70, -0.70)],
		[Vector3(-0.13, 0.22, 0.18), Vector3(-0.15, 0.50, -0.86)],
		[Vector3(0.00, -0.16, 0.42), Vector3(-0.25, 0.22, 1.00)],
		[Vector3(0.05, -0.36, 0.34), Vector3(-0.15, -0.60, 0.78)],
	],
	AttackPoses.SWING: [
		[Vector3(-0.19, -0.14, 0.20), Vector3(-0.55, 0.60, -0.60)],
		[Vector3(-0.20, -0.13, 0.18), Vector3(-0.55, 0.45, -0.72)],
		[Vector3(0.00, -0.24, 0.40), Vector3(-0.35, 0.05, 1.00)],
		[Vector3(0.14, -0.20, 0.32), Vector3(0.95, 0.12, 0.25)],
	],
}

static var _bat := {}


static func is_two_handed(weapon_id: StringName) -> bool:
	return weapon_id in TWO_HANDED


## Postura de les dues mans. La del bat surt de la dreta del jugador, emmirallada.
static func grip(weapon_id: StringName) -> Dictionary:
	if weapon_id != BAT:
		return Grip.hands(weapon_id)
	if _bat.is_empty():
		var hand: Dictionary = Grip.hands(BAT).get("right", {})
		if hand.is_empty():
			return {}
		var at: Vector3 = hand["pos"]
		var fingers := {}
		for bone: String in hand["fingers"]:
			fingers[bone] = _mirror(hand["fingers"][bone])
		_bat = {
			"right": {"pos": Vector3(at.x, BAT_RIGHT, at.z), "rot": hand["rot"], "fingers": hand["fingers"]},
			"left": {"pos": Vector3(-at.x, BAT_LEFT, at.z), "rot": _mirror(hand["rot"]), "fingers": fingers},
		}
	return _bat


static func _mirror(q: Quaternion) -> Quaternion:
	return Quaternion(q.x, -q.y, -q.z, q.w)


## Porta les dues mans al mànec. `attack` és el cop en marxa (buit: guàrdia) i `t`,
## el moment (0..1).
static func apply(animator, weapon_id: StringName, attack: StringName, t: float, weight: float) -> void:
	var skel: Skeleton3D = animator.skeleton()
	var chest: int = animator.bone_index("spine_03")
	if chest < 0 or weight <= 0.001:
		return
	var place := sample(attack, t)
	var turn: Quaternion = skel.get_bone_global_pose(chest).basis.get_rotation_quaternion() \
		* animator.reference_rotation(chest).inverse()
	var neck := skel.get_bone_global_pose(animator.bone_index("neck_01")).origin
	var tip := turn * (place[1] as Vector3)
	var at := turn * (place[0] as Vector3)
	# Els canells van pel costat de l'arma que mira el pit: el colze no s'ha de torçar.
	var back := -at - tip * tip.dot(-at)
	if back.length_squared() < 0.0001:
		return
	back = back.normalized()
	Grip.hold_handle(animator, Transform3D(Basis(tip.cross(back), tip, back), neck + at),
		grip(weapon_id), weight)


## Mànec i direcció de la punta al moment `t`.
static func sample(attack: StringName, t: float) -> Array:
	var rest: Vector3 = (GUARD[1] as Vector3).normalized()
	if not KEYS.has(attack):
		return [GUARD[0], rest]
	var span := AttackPoses.span(attack, t)
	var rows: Array = KEYS[attack]
	var next: int = span[0]
	var from: Array = GUARD if next == 0 else rows[next - 1]
	var to: Array = GUARD if next == rows.size() else rows[next]
	return [(from[0] as Vector3).lerp(to[0], span[1]),
		(from[1] as Vector3).normalized().slerp((to[1] as Vector3).normalized(), span[1])]
