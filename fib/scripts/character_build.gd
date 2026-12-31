class_name CharacterBuild
extends RefCounted
## Complexió dels personatges (prim, fort, gras...) sense malles noves ni cost
## per fotograma: s'escala la matriu d'enllaç de cada os en els eixos que no en
## segueixen la llargada, i el cos i tota la roba s'engreixen o s'aprimen alhora.

const NORMAL := 0
const NAMES: Array[String] = ["Normal", "Prima", "Forta", "Grassa", "Escanyolida"]
## Gruix de cada grup d'ossos. `belly` només empeny endavant i als costats.
const SHAPES: Array[Dictionary] = [
	{},
	{"torso": 0.92, "belly": 0.90, "arm": 0.88, "leg": 0.91, "neck": 0.93},
	{"torso": 1.09, "belly": 1.03, "arm": 1.24, "leg": 1.09, "neck": 1.17},
	{"torso": 1.13, "belly": 1.34, "arm": 1.22, "leg": 1.17, "neck": 1.18},
	{"torso": 0.87, "belly": 0.80, "arm": 0.76, "leg": 0.80, "neck": 0.86},
]
const GROUPS := {
	"spine_03": "torso", "clavicle_l": "torso", "clavicle_r": "torso",
	"spine_02": "belly", "spine_01": "belly", "pelvis": "belly",
	"upperarm_l": "arm", "upperarm_r": "arm", "lowerarm_l": "arm", "lowerarm_r": "arm",
	"thigh_l": "leg", "thigh_r": "leg", "calf_l": "leg", "calf_r": "leg", "neck_01": "neck",
}

## (Skin original, complexió) -> Skin escalada; la comparteixen tots els personatges.
static var _skins: Dictionary = {}


static func sanitize(value: int) -> int:
	return clampi(value, 0, SHAPES.size() - 1)


static func skin_for(source: Skin, skeleton: Skeleton3D, build: int) -> Skin:
	if build == NORMAL or source == null:
		return source
	var key := "%d|%d" % [source.get_instance_id(), build]
	if _skins.has(key):
		return _skins[key]
	var out := source.duplicate() as Skin
	var shape := SHAPES[sanitize(build)]
	for i in range(out.get_bind_count()):
		var bone := skeleton.find_bone(out.get_bind_name(i)) if not out.get_bind_name(i).is_empty() else out.get_bind_bone(i)
		if bone < 0:
			continue
		var thick := float(shape.get(GROUPS.get(skeleton.get_bone_name(bone), ""), 1.0))
		if is_equal_approx(thick, 1.0):
			continue
		var bind := out.get_bind_pose(i)
		out.set_bind_pose(i, Transform3D(Basis.from_scale(_across(skeleton, bone, thick)), Vector3.ZERO) * bind)
	# Guardada amb la font: si no, l'identificador es podria reutilitzar.
	out.set_meta(&"source", source)
	_skins[key] = out
	return out


## Escala `thick` als dos eixos perpendiculars a l'os.
static func _across(skeleton: Skeleton3D, bone: int, thick: float) -> Vector3:
	var along := Vector3.UP
	for child in skeleton.get_bone_children(bone):
		var step := skeleton.get_bone_rest(child).origin
		if step.length() > along.length() * 0.01 and not String(skeleton.get_bone_name(child)).begins_with("clavicle"):
			along = step
			break
	var scale := Vector3.ONE * thick
	scale[along.abs().max_axis_index()] = 1.0
	return scale


static func apply(meshes: Array[MeshInstance3D], skeleton: Skeleton3D, build: int) -> void:
	if build == NORMAL or skeleton == null:
		return
	for mi in meshes:
		mi.skin = skin_for(mi.skin, skeleton, build)
