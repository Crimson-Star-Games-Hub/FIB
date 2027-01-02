extends RefCounted
## Cops dels personatges per fotogrames clau: cada atac s'anuncia (s'arma i
## s'aguanta un instant), connecta en un moment concret i es recull.
##
## El mal arriba a `impact_time()`, no quan comença l'animació: el jugador té
## temps de veure'l venir i bloquejar-lo o apartar-se.

const OVERHEAD := &"overhead"
const SWING := &"swing"
const THRUST := &"thrust"
const PUNCH_LEFT := &"punch_left"
const PUNCH_RIGHT := &"punch_right"

const PUNCH_DURATION := 0.48
const MELEE_DURATION := 0.92
const THRUST_DURATION := 0.70

## Cada clau: moment (0..1), avanç del cos (metres) i girs (x, y, z) dels ossos
## respecte del repòs. El primer i l'últim tram surten de la guàrdia i hi tornen.
const KEYS := {
	OVERHEAD: [
		[0.28, -0.05, {"upperarm_r": Vector3(-2.45, 0.0, -0.30), "lowerarm_r": Vector3(-3.65, 0.10, -0.10),
			"hand_r": Vector3(-3.55, 0.10, 0.0), "upperarm_l": Vector3(-0.95, -0.25, 0.10),
			"lowerarm_l": Vector3(-1.75, -0.30, 0.0), "hand_l": Vector3(-1.75, -0.30, 0.0),
			"spine_01": Vector3(-0.10, -0.16, 0.0), "spine_02": Vector3(-0.16, -0.34, 0.0),
			"neck_01": Vector3(0.0, -0.10, 0.0), "head": Vector3(0.05, 0.0, 0.0)}],
		[0.40, -0.07, {"upperarm_r": Vector3(-2.60, -0.05, -0.32), "lowerarm_r": Vector3(-3.85, 0.10, -0.10),
			"hand_r": Vector3(-3.80, 0.10, 0.0), "upperarm_l": Vector3(-1.05, -0.25, 0.10),
			"lowerarm_l": Vector3(-1.70, -0.30, 0.0), "hand_l": Vector3(-1.70, -0.30, 0.0),
			"spine_01": Vector3(-0.12, -0.18, 0.0), "spine_02": Vector3(-0.19, -0.38, 0.0),
			"neck_01": Vector3(0.0, -0.10, 0.0), "head": Vector3(0.05, 0.0, 0.0)}],
		[0.51, 0.15, {"upperarm_r": Vector3(-1.35, 0.20, 0.05), "lowerarm_r": Vector3(-1.45, 0.25, 0.0),
			"hand_r": Vector3(-1.05, 0.25, 0.0), "upperarm_l": Vector3(0.15, 0.0, 0.25),
			"lowerarm_l": Vector3(-0.90, -0.10, 0.0), "hand_l": Vector3(-0.90, -0.10, 0.0),
			"spine_01": Vector3(0.20, 0.16, 0.0), "spine_02": Vector3(0.34, 0.34, 0.0),
			"neck_01": Vector3(0.12, 0.10, 0.0), "head": Vector3(-0.02, 0.0, 0.0)}],
		[0.64, 0.17, {"upperarm_r": Vector3(-0.55, 0.35, 0.15), "lowerarm_r": Vector3(-0.80, 0.50, 0.0),
			"hand_r": Vector3(-0.45, 0.50, 0.0), "upperarm_l": Vector3(0.30, 0.0, 0.30),
			"lowerarm_l": Vector3(-0.70, 0.0, 0.0), "hand_l": Vector3(-0.70, 0.0, 0.0),
			"spine_01": Vector3(0.26, 0.22, 0.0), "spine_02": Vector3(0.44, 0.44, 0.0),
			"neck_01": Vector3(0.12, 0.14, 0.0), "head": Vector3(-0.05, 0.0, 0.0)}],
	],
	SWING: [
		[0.28, -0.04, {"upperarm_r": Vector3(-0.55, -0.75, -0.95), "lowerarm_r": Vector3(-2.35, -0.95, -0.20),
			"hand_r": Vector3(-2.45, -0.95, 0.0), "upperarm_l": Vector3(-1.05, 0.15, 0.0),
			"lowerarm_l": Vector3(-1.65, 0.45, 0.0), "hand_l": Vector3(-1.65, 0.45, 0.0),
			"spine_01": Vector3(0.02, -0.24, 0.0), "spine_02": Vector3(0.0, -0.52, 0.0),
			"neck_01": Vector3(0.0, -0.18, 0.0), "head": Vector3(0.04, 0.0, 0.0)}],
		[0.40, -0.05, {"upperarm_r": Vector3(-0.60, -0.90, -0.98), "lowerarm_r": Vector3(-2.40, -1.10, -0.20),
			"hand_r": Vector3(-2.55, -1.10, 0.0), "upperarm_l": Vector3(-1.05, 0.15, 0.0),
			"lowerarm_l": Vector3(-1.65, 0.45, 0.0), "hand_l": Vector3(-1.65, 0.45, 0.0),
			"spine_01": Vector3(0.02, -0.27, 0.0), "spine_02": Vector3(0.0, -0.58, 0.0),
			"neck_01": Vector3(0.0, -0.20, 0.0), "head": Vector3(0.04, 0.0, 0.0)}],
		[0.51, 0.13, {"upperarm_r": Vector3(-1.25, 0.05, -0.15), "lowerarm_r": Vector3(-1.45, 0.25, 0.0),
			"hand_r": Vector3(-1.45, 0.45, 0.0), "upperarm_l": Vector3(0.10, 0.0, 0.35),
			"lowerarm_l": Vector3(-1.10, -0.10, 0.0), "hand_l": Vector3(-1.10, -0.10, 0.0),
			"spine_01": Vector3(0.10, 0.18, 0.0), "spine_02": Vector3(0.16, 0.40, 0.0),
			"neck_01": Vector3(0.05, 0.10, 0.0), "head": Vector3(0.0, 0.0, 0.0)}],
		[0.64, 0.14, {"upperarm_r": Vector3(-1.10, 0.85, 0.0), "lowerarm_r": Vector3(-1.25, 1.35, 0.0),
			"hand_r": Vector3(-1.25, 1.60, 0.0), "upperarm_l": Vector3(0.25, 0.0, 0.40),
			"lowerarm_l": Vector3(-0.85, 0.0, 0.0), "hand_l": Vector3(-0.85, 0.0, 0.0),
			"spine_01": Vector3(0.12, 0.28, 0.0), "spine_02": Vector3(0.18, 0.62, 0.0),
			"neck_01": Vector3(0.05, 0.22, 0.0), "head": Vector3(0.0, 0.05, 0.0)}],
	],
	THRUST: [
		[0.24, -0.06, {"upperarm_r": Vector3(0.55, 0.0, -0.18), "lowerarm_r": Vector3(-1.05, 0.05, 0.0),
			"hand_r": Vector3(-1.20, 0.05, 0.0), "upperarm_l": Vector3(-1.05, -0.10, 0.05),
			"lowerarm_l": Vector3(-1.80, 0.35, 0.0), "hand_l": Vector3(-1.80, 0.35, 0.0),
			"spine_01": Vector3(0.06, -0.18, 0.0), "spine_02": Vector3(0.05, -0.42, 0.0),
			"neck_01": Vector3(0.0, -0.12, 0.0), "head": Vector3(0.04, 0.0, 0.0)}],
		[0.33, -0.07, {"upperarm_r": Vector3(0.62, 0.0, -0.18), "lowerarm_r": Vector3(-1.05, 0.05, 0.0),
			"hand_r": Vector3(-1.20, 0.05, 0.0), "upperarm_l": Vector3(-1.05, -0.10, 0.05),
			"lowerarm_l": Vector3(-1.80, 0.35, 0.0), "hand_l": Vector3(-1.80, 0.35, 0.0),
			"spine_01": Vector3(0.06, -0.20, 0.0), "spine_02": Vector3(0.05, -0.46, 0.0),
			"neck_01": Vector3(0.0, -0.12, 0.0), "head": Vector3(0.04, 0.0, 0.0)}],
		[0.46, 0.19, {"upperarm_r": Vector3(-1.35, 0.15, 0.0), "lowerarm_r": Vector3(-1.45, 0.15, 0.0),
			"hand_r": Vector3(-0.95, -0.85, 0.0), "upperarm_l": Vector3(0.25, 0.0, 0.25),
			"lowerarm_l": Vector3(-1.10, 0.0, 0.0), "hand_l": Vector3(-1.10, 0.0, 0.0),
			"spine_01": Vector3(0.16, 0.20, 0.0), "spine_02": Vector3(0.22, 0.46, 0.0),
			"neck_01": Vector3(0.05, 0.12, 0.0), "head": Vector3(-0.04, 0.0, 0.0)}],
		[0.58, 0.18, {"upperarm_r": Vector3(-1.32, 0.15, 0.0), "lowerarm_r": Vector3(-1.42, 0.15, 0.0),
			"hand_r": Vector3(-0.95, -0.85, 0.0), "upperarm_l": Vector3(0.25, 0.0, 0.25),
			"lowerarm_l": Vector3(-1.10, 0.0, 0.0), "hand_l": Vector3(-1.10, 0.0, 0.0),
			"spine_01": Vector3(0.16, 0.20, 0.0), "spine_02": Vector3(0.22, 0.44, 0.0),
			"neck_01": Vector3(0.05, 0.12, 0.0), "head": Vector3(-0.04, 0.0, 0.0)}],
	],
	PUNCH_LEFT: [
		[0.18, -0.02, {"upperarm_l": Vector3(0.05, 0.0, -0.20), "lowerarm_l": Vector3(-2.05, 0.10, 0.0),
			"hand_l": Vector3(-2.05, 0.10, 0.0), "spine_01": Vector3(0.05, 0.10, 0.0),
			"spine_02": Vector3(0.05, 0.22, 0.0), "neck_01": Vector3(0.0, 0.08, 0.0), "head": Vector3(0.10, 0.0, 0.0)}],
		[0.40, 0.12, {"upperarm_l": Vector3(-1.45, -0.18, 0.0), "lowerarm_l": Vector3(-1.52, -0.18, 0.0),
			"hand_l": Vector3(-1.52, -0.18, 0.0), "spine_01": Vector3(0.12, -0.14, 0.0),
			"spine_02": Vector3(0.14, -0.36, 0.0), "neck_01": Vector3(0.0, -0.12, 0.0), "head": Vector3(0.10, 0.0, 0.0)}],
		[0.52, 0.12, {"upperarm_l": Vector3(-1.42, -0.18, 0.0), "lowerarm_l": Vector3(-1.52, -0.18, 0.0),
			"hand_l": Vector3(-1.52, -0.18, 0.0), "spine_01": Vector3(0.12, -0.14, 0.0),
			"spine_02": Vector3(0.14, -0.34, 0.0), "neck_01": Vector3(0.0, -0.12, 0.0), "head": Vector3(0.10, 0.0, 0.0)}],
	],
	PUNCH_RIGHT: [
		[0.20, -0.04, {"upperarm_r": Vector3(0.25, 0.0, 0.10), "lowerarm_r": Vector3(-1.95, -0.05, 0.0),
			"hand_r": Vector3(-1.95, -0.05, 0.0), "spine_01": Vector3(0.04, -0.16, 0.0),
			"spine_02": Vector3(0.04, -0.34, 0.0), "neck_01": Vector3(0.0, -0.10, 0.0), "head": Vector3(0.10, 0.0, 0.0)}],
		[0.42, 0.17, {"upperarm_r": Vector3(-1.45, 0.22, 0.0), "lowerarm_r": Vector3(-1.52, 0.22, 0.0),
			"hand_r": Vector3(-1.52, 0.22, 0.0), "spine_01": Vector3(0.16, 0.22, 0.0),
			"spine_02": Vector3(0.20, 0.52, 0.0), "neck_01": Vector3(0.0, 0.18, 0.0), "head": Vector3(0.08, 0.0, 0.0)}],
		[0.54, 0.16, {"upperarm_r": Vector3(-1.40, 0.22, 0.0), "lowerarm_r": Vector3(-1.52, 0.22, 0.0),
			"hand_r": Vector3(-1.52, 0.22, 0.0), "spine_01": Vector3(0.16, 0.22, 0.0),
			"spine_02": Vector3(0.20, 0.50, 0.0), "neck_01": Vector3(0.0, 0.18, 0.0), "head": Vector3(0.08, 0.0, 0.0)}],
	],
}
## Clau de cada atac en què el cop connecta.
const IMPACT_KEY := {OVERHEAD: 2, SWING: 2, THRUST: 2, PUNCH_LEFT: 1, PUNCH_RIGHT: 1}


static func duration_of(pose: StringName) -> float:
	match pose:
		PUNCH_LEFT, PUNCH_RIGHT:
			return PUNCH_DURATION
		THRUST:
			return THRUST_DURATION
	return MELEE_DURATION


## Segons des que comença l'atac fins que el cop arriba.
static func impact_time(pose: StringName) -> float:
	if not KEYS.has(pose):
		return 0.0
	return float(KEYS[pose][IMPACT_KEY[pose]][0]) * duration_of(pose)


## Brandament que toca: el ganivet punxa; bats i barres alternen.
static func pick_melee(weapon_id: StringName, previous: StringName) -> StringName:
	if weapon_id == &"ganivet":
		return THRUST
	return SWING if previous == OVERHEAD else OVERHEAD


static func rotation(angles: Vector3) -> Quaternion:
	return Quaternion(Vector3.UP, angles.y) * Quaternion(Vector3.RIGHT, angles.x) \
		* Quaternion(Vector3.BACK, angles.z)


## Tram del cop al moment `t`: [clau cap on va, quant n'ha fet (0..1)].
static func span(pose: StringName, t: float) -> Array:
	var keys: Array = KEYS[pose]
	var next := 0
	while next < keys.size() and t >= float(keys[next][0]):
		next += 1
	var from_t := 0.0 if next == 0 else float(keys[next - 1][0])
	var to_t := 1.0 if next == keys.size() else float(keys[next][0])
	var k := clampf((t - from_t) / maxf(0.001, to_t - from_t), 0.0, 1.0)
	# El cop surt accelerant; la resta de trams comencen i acaben suaus.
	return [next, k * k if next == int(IMPACT_KEY[pose]) else smoothstep(0.0, 1.0, k)]


## Substitueix a `d` (girs de la guàrdia) els ossos que mou el cop al moment `t`.
## Retorna l'avanç del cos en metres.
static func apply(d: Dictionary, pose: StringName, t: float) -> float:
	var keys: Array = KEYS.get(pose, [])
	if keys.is_empty():
		return 0.0
	var at := span(pose, t)
	var next: int = at[0]
	var k: float = at[1]
	var bones: Dictionary = keys[mini(next, keys.size() - 1)][2]
	for bone: String in bones:
		var guard: Quaternion = d.get(bone, Quaternion.IDENTITY)
		var from := guard if next == 0 else rotation(keys[next - 1][2][bone])
		var to := guard if next == keys.size() else rotation(keys[next][2][bone])
		d[bone] = from.slerp(to, k)
	return lerpf(0.0 if next == 0 else float(keys[next - 1][1]),
		0.0 if next == keys.size() else float(keys[next][1]), k)
