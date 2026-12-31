class_name FirstPersonArms
extends Node3D
## Braços del jugador en primera persona.
##
## Són els braços del cos modular (`fp_arms_{male,female}.glb`), amb el mateix to
## de pell i les mànigues de la peça de roba equipada. Les postures de les mans
## venen fetes de Blender (`weapon_grips.json`, de `build_weapon_grips.py`): per a cada
## arma, on va el canell i com es plega cada dit. Aquí només es resolen el colze i
## l'espatlla, i el moviment del gallet; la recàrrega la porta `FirstPersonReload`.

## Surt una beina de l'arma `id`; `frame` és el lloc de l'arma, en l'espai d'aquest node.
signal casing_ejected(id: StringName, frame: Transform3D, index: int)

const ARMS_PATH := "res://assets/models/characters/fp_arms_%s.glb"
const GRIPS_PATH := "res://assets/models/hero_extra/weapon_grips.json"
const SIDES := ["r", "l"]
const FINGER_BONES := [
	"thumb_01", "thumb_02", "thumb_03", "index_01", "index_02", "index_03",
	"middle_01", "middle_02", "middle_03", "ring_01", "ring_02", "ring_03",
	"pinky_01", "pinky_02", "pinky_03",
]
const ARM_BONE_PREFIXES := [
	"upperarm_", "lowerarm_", "hand_", "thumb_", "index_", "middle_", "ring_", "pinky_",
]
## Espatlles respecte de la càmera. Si la mà queda massa lluny, l'espatlla s'hi
## acosta: queda sempre fora del quadre i no es nota.
const SHOULDERS := {
	"r": Vector3(0.32, -0.27, 0.28),
	"l": Vector3(-0.30, -0.47, 0.10),
	"support": Vector3(-0.14, -0.28, 0.24),   # l'esquerra, quan sosté una pistola
	"reload": Vector3(-0.18, -0.40, 0.24),   # l'esquerra, mentre recarrega
}
## Cap on apunten els colzes: avall i una mica enfora.
const ELBOW_POLES := {"r": Vector3(0.9, -1.0, 0.1), "l": Vector3(-0.45, -1.0, 0.1)}
## Quant busca el colze la línia de la mà, perquè el canell no quedi doblegat.
## Al guardamà n'ha de ser poc: el colze pujaria fins a dins de la vista.
const ELBOW_FOLLOW := {"r": 0.8, "l": 0.3, "support": 0.6, "reload": 0.8}
## Distància entre canells (m) per sota de la qual l'esquerra sosté la dreta.
const SUPPORT_DISTANCE := 0.12
## Quant s'estira el braç quan la mà és lluny. Amb menys, el colze es veu plegat.
const MAX_REACH := 0.99
## Part del gir del canell que segueix l'avantbraç.
const FOREARM_TWIST := 0.6
## Fracció del braç superior sense màniga, com a `build_fp_arms.py`.
const UPPER_CUT := 0.04
## Lloc del braç que no es fa servir: molt per sota i darrere de la càmera.
const HIDDEN := Vector3(0.0, -4.0, 4.0)
const TRIGGER_TIME := 0.10
const BIG_AABB := AABB(Vector3(-2, -2, -2), Vector3(4, 4, 4))

static var _grips: Dictionary = {}
## Mànigues retallades de cada peça: el retall només es fa la primera vegada.
static var _sleeves: Dictionary = {}

var _root: Node
var _skeleton: Skeleton3D
var _body: MeshInstance3D
var _sleeve: MeshInstance3D
var _gender: StringName = &""
var _grip: Dictionary = {}
var _bones: Dictionary = {}
## Cert mentre la mà del costat té on agafar-se.
var _active := {"r": false, "l": false}
var _reload: FirstPersonReload
var _mechanism := WeaponMechanism.new()
var _weapon_id: StringName = &""
var _weapon := Transform3D.IDENTITY
var _finger_weight := {"r": 0.0, "l": 0.0}
var _trigger := 0.0
var _reload_paused := false


func _init() -> void:
	_mechanism.ejected.connect(func(index: int) -> void:
		casing_ejected.emit(_weapon_id, _weapon * _mechanism.spent_frame(), index))


## Taula de postures: id de l'arma → {right, left, mag o load, pull}.
static func grips() -> Dictionary:
	if _grips.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(GRIPS_PATH))
		if parsed is Dictionary:
			for id in parsed:
				_grips[StringName(id)] = _parse(parsed[id])
	return _grips


static func _parse(value: Variant) -> Variant:
	if value is Dictionary:
		var out := {}
		for key in value:
			out[key] = _parse(value[key])
		return out
	if value is Array and value.size() == 4:
		return Quaternion(value[0], value[1], value[2], value[3]).normalized()
	if value is Array and value.size() == 3:
		return Vector3(value[0], value[1], value[2])
	return value


## Aplica el gènere, la pell i la roba actuals del jugador.
func refresh_look() -> void:
	var female: bool = GameState.character_gender == &"dona"
	var gender: StringName = &"female" if female else &"male"
	if _skeleton == null or gender != _gender:
		_load_arms(gender)
	if _skeleton == null:
		return
	var look := GameState.character_appearance_profile()
	_body.set_instance_shader_parameter(&"zones", 0.0)
	_body.material_override = CharacterMaterialLibrary.skin(
		int(look["skin_tone"]), gender, int(look["age"]))
	_dress(gender)


func _load_arms(gender: StringName) -> void:
	if _root != null:
		_root.queue_free()
		_root = null
	_skeleton = null
	_gender = gender
	var scene := load(ARMS_PATH % gender) as PackedScene
	if scene == null:
		return
	_root = scene.instantiate()
	add_child(_root)
	_skeleton = _root.find_children("*", "Skeleton3D", true, false)[0]
	_body = _skeleton.find_children("*", "MeshInstance3D", true, false)[0]
	_body.custom_aabb = BIG_AABB
	_body.lod_bias = HeroWeaponLibrary.VIEWMODEL_LOD_BIAS
	_sleeve = MeshInstance3D.new()
	_sleeve.name = "Sleeves"
	_sleeve.custom_aabb = BIG_AABB
	_skeleton.add_child(_sleeve)
	_sleeve.skeleton = NodePath("..")
	_bones.clear()
	for i in range(_skeleton.get_bone_count()):
		_bones[_skeleton.get_bone_name(i)] = i


## Posa les mànigues de la peça de dalt equipada i amaga la pell de sota.
func _dress(gender: StringName) -> void:
	_sleeve.mesh = null
	for i in range(_body.mesh.get_blend_shape_count()):
		_body.set_blend_shape_value(i, 0.0)
	var top := GameState.equipped_def(GameState.SLOT_TOP)
	if top == null or not ModularCharacter.GARMENT_PATHS.has(top.outfit_mesh):
		return
	var data := _sleeves_for(gender, top.outfit_mesh)
	if data.is_empty():
		return
	_sleeve.mesh = data["mesh"]
	_sleeve.skin = data["skin"]
	for i in range(_sleeve.mesh.get_surface_count()):
		_sleeve.set_surface_override_material(i, CharacterMaterialLibrary.tint_garment(
			data["materials"][i], top.outfit_tint, top.outfit_finish, data["density"]))
	var hide := CharacterWardrobe.hide_key(top.outfit_mesh)
	for i in range(_body.mesh.get_blend_shape_count()):
		if String(_body.mesh.get_blend_shape_name(i)) == hide:
			_body.set_blend_shape_value(i, 1.0)


## Retalla de la peça de roba els triangles lligats als ossos dels braços.
static func _sleeves_for(gender: StringName, mesh_key: StringName) -> Dictionary:
	var key := "%s|%s" % [gender, mesh_key]
	if _sleeves.has(key):
		return _sleeves[key]
	var out := {}
	var scene := load("res://assets/models/characters/garments/%s/%s" % [
		gender, ModularCharacter.GARMENT_PATHS[mesh_key]]) as PackedScene
	if scene != null:
		var root := scene.instantiate()
		var mesh := ArrayMesh.new()
		var materials: Array[Material] = []
		for node in root.find_children("*", "MeshInstance3D", true, false):
			var source := node as MeshInstance3D
			if source.skin == null or not out.is_empty():
				continue
			for i in range(source.mesh.get_surface_count()):
				if _cut_arms(mesh, source, i):
					materials.append(source.mesh.surface_get_material(i))
			if mesh.get_surface_count() > 0:
				out = {
					"mesh": mesh, "skin": source.skin, "materials": materials,
					"density": CharacterMaterialLibrary.uv_density_of(source.mesh),
				}
		root.free()
	_sleeves[key] = out
	return out


static func _cut_arms(target: ArrayMesh, source: MeshInstance3D, surface: int) -> bool:
	var arrays := source.mesh.surface_get_arrays(surface)
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var count: int = (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var per := bones.size() / count
	var is_arm := PackedByteArray()
	# Eix de cada braç superior en repòs: el `bind` és la inversa del repòs de l'os.
	var upper := {}
	var elbow := {}
	for i in range(source.skin.get_bind_count()):
		var bone := String(source.skin.get_bind_name(i))
		is_arm.append(1 if ARM_BONE_PREFIXES.any(func(p): return bone.begins_with(p)) else 0)
		if bone.begins_with("upperarm_"):
			upper[bone.right(1)] = [i, source.skin.get_bind_pose(i).affine_inverse().origin]
		elif bone.begins_with("lowerarm_"):
			elbow[bone.right(1)] = source.skin.get_bind_pose(i).affine_inverse().origin
	var keep := PackedByteArray()
	keep.resize(count)
	for v in range(count):
		var total := 0.0
		for k in range(per):
			if is_arm[bones[v * per + k]]:
				total += weights[v * per + k]
		var side := "l" if vertices[v].x > 0.0 else "r"
		var axis: Vector3 = elbow[side] - upper[side][1]
		var along := (vertices[v] - (upper[side][1] as Vector3)).dot(axis) / axis.length_squared()
		keep[v] = 1 if total > 0.5 and along > UPPER_CUT else 0
		# El pes del tronc, que aquí no es mou, passa al braç superior.
		for k in range(per):
			if not is_arm[bones[v * per + k]]:
				bones[v * per + k] = upper[side][0]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var cut := PackedInt32Array()
	for t in range(0, indices.size(), 3):
		if keep[indices[t]] and keep[indices[t + 1]] and keep[indices[t + 2]]:
			cut.append_array([indices[t], indices[t + 1], indices[t + 2]])
	if cut.is_empty():
		return false
	arrays[Mesh.ARRAY_INDEX] = cut
	arrays[Mesh.ARRAY_BONES] = bones
	var flags := Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if per == 8 else 0
	target.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, flags)
	return true


## Tria la postura de les mans per a l'arma. Sense postura, s'amaguen. `model` és
## l'arma mateixa: la recàrrega en mou el carregador.
func set_weapon(model_id: StringName, model: Node3D = null) -> void:
	_grip = grips().get(model_id, {})
	if _reload == null:
		_reload = FirstPersonReload.new()
		_reload.name = "Reload"
		add_child(_reload)
	_weapon_id = model_id
	_mechanism.setup(model_id, model)
	_reload.setup(model_id, _grip, model, _mechanism)
	_finger_weight = {"r": 0.0, "l": 0.0}
	_trigger = 0.0
	_active = {"r": _grip.has("right"), "l": _grip.has("left")}
	visible = _active["r"]
	if _skeleton == null or not visible:
		return
	for side in SIDES:
		var hand: Dictionary = _grip.get("right" if side == "r" else "left", {})
		if hand.is_empty():
			_hide_arm(side)
		else:
			_pose_fingers(side, hand["fingers"])


## Mou la mà esquerra per canviar el carregador o posar munició.
func play_reload(duration: float, empty := false) -> void:
	if _reload != null:
		_reload_paused = false
		_reload.start(duration, empty)


## Cert si aquesta recàrrega acaba amb la mà dreta a la maneta de l'arma.
func racks_right_side() -> bool:
	return _reload != null and _reload.is_racking() and _grip["rack"]["hand"] == "r"


## Atura la mà on és mentre hi ha un menú obert.
func set_reload_paused(on: bool) -> void:
	_reload_paused = on


func cancel_reload() -> void:
	_reload_paused = false
	if _reload != null:
		_reload.stop()


## Tret: l'índex prem el gallet i el mecanisme fa el cicle. `empty` vol dir que era
## l'última bala.
func fire(cooldown: float, empty: bool) -> void:
	_trigger = 1.0
	_mechanism.fire(cooldown, empty)


## Deixa el mecanisme obert si l'arma es treu amb el carregador buit.
func set_empty(empty: bool) -> void:
	_mechanism.set_locked(empty)


func is_reloading() -> bool:
	return _reload != null and _reload.is_running()


## Enganxa les mans a l'arma, que és a `weapon` (espai d'aquest node, sense escala).
func follow(weapon: Transform3D, delta: float) -> void:
	if _skeleton == null or not visible:
		return
	_weapon = weapon
	_reload.advance(0.0 if _reload_paused else delta)
	_mechanism.advance(delta)
	if _trigger > 0.0 and _grip.has("pull"):
		_trigger = maxf(0.0, _trigger - delta / TRIGGER_TIME)
		_pose_trigger(_trigger)
	_solve_arm("r", _right_target(weapon))
	if _active["l"]:
		_blend_fingers("l", _reload.fingers() if _reload.is_running() else {}, _reload.finger_weight())
		var hold := weapon * _mechanism.ride("l") * hand_transform(_grip["left"])
		_solve_arm("l", _reload.hand_target(weapon, hold))


## La dreta no deixa el puny si no és per accionar el forrellat o la palanca.
func _right_target(weapon: Transform3D) -> Transform3D:
	var hold := weapon * _mechanism.ride("r") * hand_transform(_grip["right"])
	if not _grip.has("rack") or _grip["rack"]["hand"] != "r":
		return hold
	var weight := maxf(_reload.rack_weight("r"), _mechanism.right_reach())
	_blend_fingers("r", _grip["rack"]["fingers"], weight)
	if weight <= 0.0:
		return hold
	var rack := _mechanism.follow_handle(hand_transform(_grip["rack"]), _grip["rack"]["at"])
	return hold.interpolate_with(weapon * rack, weight)


static func hand_transform(hand: Dictionary) -> Transform3D:
	return Transform3D(Basis(hand["rot"] as Quaternion), hand["pos"])


## Col·loca espatlla, colze i canell perquè la mà quedi a `hand` (la seva base és
## el gir de la mà respecte de la postura de repòs de l'esquelet).
func _solve_arm(side: String, hand: Transform3D) -> void:
	var rest_s := _rest("upperarm_" + side)
	var rest_e := _rest("lowerarm_" + side)
	var rest_w := _rest("hand_" + side)
	var upper := rest_s.origin.distance_to(rest_e.origin)
	var lower := rest_e.origin.distance_to(rest_w.origin)
	var hold := "support" if side == "l" and _supports_right() else side
	var shoulder: Vector3 = SHOULDERS[hold]
	var follow_hand: float = ELBOW_FOLLOW[hold]
	if side == "l" and _reload != null:
		var busy := _reload.finger_weight()
		shoulder = shoulder.lerp(SHOULDERS["reload"], busy)
		follow_hand = lerpf(follow_hand, ELBOW_FOLLOW["reload"], busy)
	var wrist := hand.origin
	var reach := (upper + lower) * MAX_REACH
	if shoulder.distance_to(wrist) > reach:
		shoulder = wrist + wrist.direction_to(shoulder) * reach
	var dist := maxf(shoulder.distance_to(wrist), absf(upper - lower) + 0.01)
	var dir := shoulder.direction_to(wrist)
	var along := (upper * upper - lower * lower + dist * dist) / (2.0 * dist)
	var height := sqrt(maxf(upper * upper - along * along, 0.0))
	var pole: Vector3 = ELBOW_POLES[side]
	# Amb el colze al darrere dels dits l'avantbraç hi va de dret.
	var fingers := hand.basis * wrist_line(side)
	pole = pole.normalized() - (fingers - dir * fingers.dot(dir)) * follow_hand
	pole = (pole - dir * pole.dot(dir)).normalized()
	var elbow := shoulder + dir * along + pole * height

	var rest_dir := rest_e.origin.direction_to(rest_w.origin)
	var turn_lower := _swing(rest_dir, elbow.direction_to(wrist))
	var turn_hand := hand.basis.get_rotation_quaternion()
	# L'avantbraç gira sobre si mateix amb la mà, com fan el cúbit i el radi.
	var local := turn_lower.inverse() * turn_hand
	var axial := Vector3(local.x, local.y, local.z).dot(rest_dir)
	var twist := Quaternion(rest_dir, wrapf(2.0 * atan2(axial, local.w), -PI, PI) * FOREARM_TWIST)
	turn_lower = turn_lower * twist
	# El braç gira amb l'avantbraç: si no, tot el gir cau al colze i la malla s'hi escanya.
	var carried := turn_lower * rest_s.origin.direction_to(rest_e.origin)
	var turn_upper := _swing(carried, shoulder.direction_to(elbow)) * turn_lower
	_place("upperarm_" + side, turn_upper, rest_s, shoulder)
	_place("lowerarm_" + side, turn_lower, rest_e, elbow)
	_place("hand_" + side, turn_hand, rest_w, wrist)


## Cert si les dues mans van juntes al puny, com amb una pistola.
func _supports_right() -> bool:
	return _grip.has("left") and (_grip["left"]["pos"] as Vector3).distance_to(_grip["right"]["pos"]) < SUPPORT_DISTANCE


## Cap on miren els dits respecte del canell, en repòs.
func wrist_line(side: String) -> Vector3:
	return _rest("hand_" + side).origin.direction_to(_rest("middle_01_" + side).origin)


## Angle (graus) entre l'avantbraç i la mà. Un canell de debò no passa de 70.
func wrist_bend(side: String) -> float:
	var elbow := _skeleton.get_bone_global_pose(_bones["lowerarm_" + side]).origin
	var wrist := _skeleton.get_bone_global_pose(_bones["hand_" + side]).origin
	var knuckle := _skeleton.get_bone_global_pose(_bones["middle_01_" + side]).origin
	return rad_to_deg(elbow.direction_to(wrist).angle_to(wrist.direction_to(knuckle)))


static func _swing(from: Vector3, to: Vector3) -> Quaternion:
	return Quaternion(from, to) if from.dot(to) > -0.9999 else Quaternion(Vector3.UP, PI)


func _rest(bone: String) -> Transform3D:
	return _skeleton.get_bone_global_rest(_bones[bone])


func _place(bone: String, turn: Quaternion, rest: Transform3D, origin: Vector3) -> void:
	_skeleton.set_bone_global_pose(_bones[bone], Transform3D(Basis(turn) * rest.basis, origin))


## Plega els dits. Cada gir és respecte de la mà, en eixos de l'esquelet en repòs.
func _pose_fingers(side: String, fingers: Dictionary) -> void:
	for bone in FINGER_BONES:
		var parent_turn := Quaternion.IDENTITY
		if not bone.ends_with("_01"):
			parent_turn = fingers[bone.left(-1) + str(int(bone.right(1)) - 1)]
		_pose_finger(bone + "_" + side, parent_turn, fingers[bone])


func _pose_finger(bone: String, parent_turn: Quaternion, turn: Quaternion) -> void:
	var index: int = _bones[bone]
	var parent := _skeleton.get_bone_global_rest(_skeleton.get_bone_parent(index)).basis
	var rest := _skeleton.get_bone_global_rest(index).basis
	var local := (Basis(parent_turn) * parent).inverse() * (Basis(turn) * rest)
	_skeleton.set_bone_pose_rotation(index, local.get_rotation_quaternion())


## Dits d'una mà entre la postura normal (0) i `to` (1).
func _blend_fingers(side: String, to: Dictionary, weight: float) -> void:
	if is_equal_approx(weight, _finger_weight[side]):
		return
	_finger_weight[side] = weight
	var from: Dictionary = _grip["right" if side == "r" else "left"]["fingers"]
	var mixed := from
	if weight > 0.0:
		mixed = {}
		for bone in FINGER_BONES:
			mixed[bone] = (from[bone] as Quaternion).slerp(to[bone], weight)
	_pose_fingers(side, mixed)


## Índex entre la postura de repòs (0) i el gallet premut (1).
func _pose_trigger(amount: float) -> void:
	var relaxed: Dictionary = _grip["right"]["fingers"]
	var parent_turn := Quaternion.IDENTITY
	for bone in ["index_01", "index_02", "index_03"]:
		var turn: Quaternion = (relaxed[bone] as Quaternion).slerp(_grip["pull"][bone], amount)
		_pose_finger(bone + "_r", parent_turn, turn)
		parent_turn = turn


## Les armes d'una mà deixen l'altre braç fora de la vista.
func _hide_arm(side: String) -> void:
	_solve_arm(side, Transform3D(Basis.IDENTITY, HIDDEN))
