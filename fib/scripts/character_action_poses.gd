extends RefCounted
## Poses de braços i tronc que no són cops: postures de por i de sigil, gestos
## d'una sola vegada i la conversa.
##
## Totes escriuen a `d` girs absoluts respecte del repòs, os per os.

const AttackPoses := preload("res://scripts/character_attack_poses.gd")

const GESTURE_POINT := &"point"
const GESTURE_STARTLE := &"startle"
const GESTURE_WAVE := &"wave"

const STANCES := {
	&"crouch": {"spine_01": Vector3(0.22, 0.0, 0.0), "spine_02": Vector3(0.26, 0.0, 0.0),
		"upperarm_r": Vector3(-0.35, 0.0, -0.05), "lowerarm_r": Vector3(-0.95, 0.15, 0.0), "hand_r": Vector3(-0.85, 0.15, 0.0),
		"upperarm_l": Vector3(-0.35, 0.0, 0.05), "lowerarm_l": Vector3(-0.95, -0.15, 0.0), "hand_l": Vector3(-0.85, -0.15, 0.0)},
	&"cower": {"spine_01": Vector3(0.34, 0.0, 0.0), "spine_02": Vector3(0.48, 0.0, 0.0),
		"neck_01": Vector3(0.75, 0.0, 0.0), "head": Vector3(0.85, 0.0, 0.0),
		"upperarm_r": Vector3(-1.75, 0.10, -0.25), "lowerarm_r": Vector3(-3.10, 0.75, 0.0), "hand_r": Vector3(-3.45, 0.80, 0.0),
		"upperarm_l": Vector3(-1.75, -0.10, 0.25), "lowerarm_l": Vector3(-3.10, -0.75, 0.0), "hand_l": Vector3(-3.45, -0.80, 0.0)},
	&"hands_up": {"spine_02": Vector3(-0.06, 0.0, 0.0),
		"upperarm_r": Vector3(-0.35, 0.0, -1.55), "lowerarm_r": Vector3(-0.35, 0.55, -2.75), "hand_r": Vector3(-0.15, 1.1, -2.95),
		"upperarm_l": Vector3(-0.35, 0.0, 1.55), "lowerarm_l": Vector3(-0.35, -0.55, 2.75), "hand_l": Vector3(-0.15, -1.1, 2.95)},
}
## Mà esquerra al costat ferit.
const WOUNDED := {"upperarm_l": Vector3(-0.10, 0.0, 0.10), "lowerarm_l": Vector3(-1.05, -0.95, 0.0),
	"hand_l": Vector3(-1.10, -1.25, 0.0)}

const GESTURES := {
	GESTURE_POINT: {"upperarm_r": Vector3(-1.42, -0.05, 0.0), "lowerarm_r": Vector3(-1.50, 0.0, 0.0),
		"hand_r": Vector3(-1.45, 0.0, 0.0), "spine_02": Vector3(0.04, 0.22, 0.0)},
	GESTURE_STARTLE: {"spine_01": Vector3(-0.10, 0.0, 0.0), "spine_02": Vector3(0.22, 0.0, 0.0),
		"upperarm_r": Vector3(-0.75, 0.0, -0.30), "lowerarm_r": Vector3(-2.10, 0.35, 0.0), "hand_r": Vector3(-1.70, 0.35, 0.0),
		"upperarm_l": Vector3(-0.75, 0.0, 0.30), "lowerarm_l": Vector3(-2.10, -0.35, 0.0), "hand_l": Vector3(-1.70, -0.35, 0.0)},
	GESTURE_WAVE: {"upperarm_r": Vector3(-0.60, 0.0, -0.95), "lowerarm_r": Vector3(-1.10, 0.0, -2.30),
		"hand_r": Vector3(-0.60, 0.0, -2.70)},
}

## Gestos de conversa. El buit és tenir els braços avall.
const TALK := [
	{},
	{"upperarm_r": Vector3(-0.32, 0.0, -0.08), "lowerarm_r": Vector3(-1.25, -0.25, 0.0), "hand_r": Vector3(-1.05, -0.45, -0.35)},
	{"upperarm_r": Vector3(-0.28, 0.0, -0.10), "lowerarm_r": Vector3(-1.15, -0.30, 0.0), "hand_r": Vector3(-0.95, -0.45, -0.40),
		"upperarm_l": Vector3(-0.28, 0.0, 0.10), "lowerarm_l": Vector3(-1.15, 0.30, 0.0), "hand_l": Vector3(-0.95, 0.45, 0.40)},
	{"upperarm_l": Vector3(-0.35, 0.0, 0.06), "lowerarm_l": Vector3(-1.30, 0.20, 0.0), "hand_l": Vector3(-1.10, 0.40, 0.30)},
	{"upperarm_r": Vector3(-0.40, 0.0, 0.10), "lowerarm_r": Vector3(-1.70, 0.85, 0.0), "hand_r": Vector3(-1.70, 1.15, 0.0)},
	{"upperarm_r": Vector3(-0.30, 0.0, 0.05), "lowerarm_r": Vector3(-1.05, 0.70, 0.0), "hand_r": Vector3(-0.85, 0.85, 0.0),
		"upperarm_l": Vector3(-0.30, 0.0, -0.05), "lowerarm_l": Vector3(-1.05, -0.70, 0.0), "hand_l": Vector3(-0.85, -0.85, 0.0)},
]
const TALK_ARMS: Array[String] = ["upperarm_r", "lowerarm_r", "hand_r", "upperarm_l", "lowerarm_l", "hand_l"]
const TALK_HOLD_MIN := 0.9
const TALK_HOLD_MAX := 2.6
const TALK_SHIFT := 0.42

# Conversa: gest d'on ve, gest on va i quan fa que canvia.
var _from := {}
var _to: Dictionary = TALK[1]
var _t := 0.0
var _hold := 1.0
var _last := 1


static func fill(d: Dictionary, source: Dictionary) -> void:
	for bone: String in source:
		d[bone] = AttackPoses.rotation(source[bone])


## Braços i tronc de la postura, amb una mica de vida pròpia.
static func stance(d: Dictionary, id: StringName, time: float) -> void:
	if not STANCES.has(id):
		return
	fill(d, STANCES[id])
	if id == &"cower" or id == &"hands_up":
		var shake := (sin(time * 23.0) + sin(time * 31.0)) * 0.012
		for bone in ["lowerarm_r", "lowerarm_l", "head"]:
			if d.has(bone):
				d[bone] = Quaternion(Vector3.RIGHT, shake) * d[bone]


## Gest d'una sola vegada: `t` va de 0 a 1.
static func gesture(d: Dictionary, id: StringName, t: float) -> void:
	if not GESTURES.has(id):
		return
	fill(d, GESTURES[id])
	if id == GESTURE_WAVE:
		var wave := Quaternion(Vector3.BACK, sin(t * TAU * 3.0) * 0.28)
		d["lowerarm_r"] = wave * d["lowerarm_r"]
		d["hand_r"] = wave * d["hand_r"]


static func gesture_weight(t: float) -> float:
	return smoothstep(0.0, 0.16, t) * (1.0 - smoothstep(0.72, 1.0, t))


func advance_talk(delta: float) -> void:
	_t += delta
	if _t < _hold + TALK_SHIFT:
		return
	_from = _to
	var next := randi() % TALK.size()
	if next == _last:
		next = (next + 1) % TALK.size()
	_last = next
	_to = TALK[next]
	_t = 0.0
	_hold = randf_range(TALK_HOLD_MIN, TALK_HOLD_MAX)


## Conversa: canvia de gest de tant en tant, marca les paraules amb la mà i
## acompanya amb el cap. No repeteix cap cicle.
func talk(d: Dictionary, time: float, with_arms: bool) -> void:
	var stress := maxf(0.0, sin(time * 5.3) * sin(time * 1.9 + 0.6))
	var nod := 0.03 + sin(time * 3.7) * 0.035 + stress * 0.10
	d["spine_02"] = Quaternion(Vector3.RIGHT, 0.02 + sin(time * 1.1) * 0.025) \
		* Quaternion(Vector3.BACK, sin(time * 0.7) * 0.03)
	d["neck_01"] = Quaternion(Vector3.UP, sin(time * 0.9) * 0.05) * Quaternion(Vector3.RIGHT, nod * 0.5)
	d["head"] = Quaternion(Vector3.UP, sin(time * 0.9) * 0.10 + sin(time * 2.3) * 0.03) \
		* Quaternion(Vector3.RIGHT, nod) * Quaternion(Vector3.BACK, sin(time * 1.3 + 0.4) * 0.05)
	if not with_arms:
		return
	var k := smoothstep(0.0, 1.0, _t / TALK_SHIFT)
	for bone in TALK_ARMS:
		var from := AttackPoses.rotation(_from.get(bone, Vector3.ZERO))
		var to := AttackPoses.rotation(_to.get(bone, Vector3.ZERO))
		var pose := from.slerp(to, k)
		if _to.has(bone) and not bone.begins_with("upperarm"):
			pose = Quaternion(Vector3.RIGHT, -stress * (0.22 if bone.begins_with("hand") else 0.14)) * pose
		d[bone] = pose
