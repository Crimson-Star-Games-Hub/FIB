class_name CharacterFeet
extends RefCounted
## Peus ajustats al terra: cada cama es plega el que cal perquè la sola reposi al
## graó, a la vorera o al pendent on és, i la pelvis baixa fins al peu més baix.
##
## Només canvia alçades i la inclinació del peu: la passada continua sent la del clip.

const SIDES: Array[String] = ["l", "r"]
## Desnivells més grans que això no els arregla una cama: s'ignoren.
const MAX_DOWN := 0.32
const MAX_UP := 0.30
## Rapidesa amb què el peu segueix el terra i amb què entra i surt l'ajust.
const FOLLOW := 14.0
const BLEND := 5.0
## Un peu quiet no torna a mirar el terra fins que s'ha mogut aquesta distància.
const REPROBE := 0.06
const RETRY_TIME := 0.3
const MAX_TILT := 0.6
## El terra es mira a mig peu i no al turmell: si no, la punta entra al graó.
const MID_FOOT := 0.07
## Alçada del turmell, per sobre del repòs, a què el peu ja no toca a terra.
const LIFTED := 0.10

var _thigh: Array[int] = []
var _calf: Array[int] = []
var _foot: Array[int] = []
var _pelvis := -1
var _ankle_rest := 0.0
var _weight := 0.0
var _height: Array[float] = [0.0, 0.0]
var _normal: Array[Vector3] = [Vector3.UP, Vector3.UP]
var _wanted: Array[float] = [0.0, 0.0]
var _wanted_normal: Array[Vector3] = [Vector3.UP, Vector3.UP]
var _probed: Array[Vector3] = [Vector3.INF, Vector3.INF]
var _retry: Array[float] = [0.0, 0.0]


func bind(skel: Skeleton3D) -> void:
	_pelvis = skel.find_bone("pelvis")
	for side in SIDES:
		_thigh.append(skel.find_bone("thigh_" + side))
		_calf.append(skel.find_bone("calf_" + side))
		_foot.append(skel.find_bone("foot_" + side))
	if is_valid():
		_ankle_rest = skel.get_bone_global_rest(_foot[0]).origin.y


func is_valid() -> bool:
	return _pelvis >= 0 and not (_thigh + _calf + _foot).has(-1)


## `ground` rep un punt del món i torna el que diu `GroundProbe.at()`.
func apply(skel: Skeleton3D, layer: PoseLayer, delta: float, on: bool, ground: Callable) -> void:
	if not is_valid():
		return
	_weight = move_toward(_weight, 1.0 if on else 0.0, delta * BLEND)
	if _weight <= 0.0:
		_probed = [Vector3.INF, Vector3.INF]
		return
	var base := skel.global_position.y - ModularCharacter.FOOT_GROUND_OFFSET
	var ankles: Array[Transform3D] = []
	for i in 2:
		ankles.append(skel.get_bone_global_pose(_foot[i]))
		if on:
			_look_down(i, skel.global_transform * (ankles[i].origin + Vector3.BACK * MID_FOOT), base, delta, ground)
		var follow := 1.0 - exp(-FOLLOW * delta)
		_height[i] = lerpf(_height[i], _wanted[i], follow)
		_normal[i] = _normal[i].lerp(_wanted_normal[i], follow).normalized()
	var heights: Array[float] = [_height[0] * _weight, _height[1] * _weight]
	if absf(heights[0]) < 0.004 and absf(heights[1]) < 0.004 and minf(_normal[0].y, _normal[1].y) > 0.999:
		return
	layer.move(skel, _pelvis, Vector3.UP * minf(heights[0], heights[1]))
	for i in 2:
		_reach(skel, layer, i, ankles[i].origin + Vector3.UP * heights[i])
		var planted := 1.0 - smoothstep(0.0, LIFTED, ankles[i].origin.y - _ankle_rest)
		var tilt := _tilt(skel.global_basis.inverse() * _normal[i], planted * _weight)
		layer.set_global_rotation(skel, _foot[i], tilt * ankles[i].basis.get_rotation_quaternion())


func height_of(side: int) -> float:
	return _height[side] * _weight


func _look_down(i: int, ankle: Vector3, base: float, delta: float, ground: Callable) -> void:
	_retry[i] -= delta
	var at := Vector3(ankle.x, base, ankle.z)
	if at.distance_to(_probed[i]) < REPROBE and _retry[i] > 0.0:
		return
	_probed[i] = at
	var found: Dictionary = ground.call(at)
	_retry[i] = INF if found.get("exact", true) else RETRY_TIME
	var height: float = float(found["y"]) - base if not found.is_empty() else 0.0
	if height < -MAX_DOWN or height > MAX_UP:
		height = 0.0
		found = {}
	_wanted[i] = height
	_wanted_normal[i] = found.get("normal", Vector3.UP)


static func _tilt(normal: Vector3, weight: float) -> Quaternion:
	var axis := Vector3.UP.cross(normal)
	if axis.length() < 0.001 or weight <= 0.0:
		return Quaternion.IDENTITY
	return Quaternion(axis.normalized(), minf(Vector3.UP.angle_to(normal), MAX_TILT) * weight)


## Dos ossos: porta el turmell a `target` plegant el genoll cap on ja mirava.
func _reach(skel: Skeleton3D, layer: PoseLayer, i: int, target: Vector3) -> void:
	var hip := skel.get_bone_global_pose(_thigh[i]).origin
	var knee := skel.get_bone_global_pose(_calf[i]).origin
	var ankle := skel.get_bone_global_pose(_foot[i]).origin
	var bent := solve_knee(hip, knee, ankle, target)
	layer.rotate(skel, _thigh[i], _arc(knee - hip, bent - hip))
	knee = skel.get_bone_global_pose(_calf[i]).origin
	ankle = skel.get_bone_global_pose(_foot[i]).origin
	layer.rotate(skel, _calf[i], _arc(ankle - knee, target - knee))


## On ha d'anar el genoll perquè el turmell arribi a `target` (o tan a prop com pugui).
static func solve_knee(hip: Vector3, knee: Vector3, ankle: Vector3, target: Vector3) -> Vector3:
	var upper := hip.distance_to(knee)
	var lower := knee.distance_to(ankle)
	var way := (target - hip).normalized()
	var reach := clampf(hip.distance_to(target), absf(upper - lower) + 0.01, upper + lower - 0.001)
	# Amb la cama recta no se sap cap on es plega: sempre endavant (+Z del model).
	var pole := (knee - hip) + Vector3.BACK * 0.02
	pole = (pole - way * pole.dot(way)).normalized()
	var along := (upper * upper - lower * lower + reach * reach) / (2.0 * reach)
	return hip + way * along + pole * sqrt(maxf(0.0, upper * upper - along * along))


static func _arc(from: Vector3, to: Vector3) -> Quaternion:
	if from.length_squared() < 0.000001 or to.length_squared() < 0.000001:
		return Quaternion.IDENTITY
	return Quaternion(from.normalized(), to.normalized())
