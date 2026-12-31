class_name ClavegueramCorpses
extends RefCounted
## Cadàvers humans a mig menjar del clavegueram.
##
## Reutilitza els personatges modulars realistes (`ModularCharacter`, els
## mateixos models MakeHuman/MPFB2 i roba estripada que porten els NPCs) en
## lloc de malles primitives. El cos es tomba d'esquena a terra, s'atura
## l'animació `Idle` i es posa una pose de cadàver (braços i cames desmanegats,
## un braç cap a la nota del contracte) i, si escau, una cama a mig menjar
## col·lapsant la part inferior. El bassal de sang, els draps i les restes
## d'ossos són props PBR a terra.

const MaterialFactoryScript := preload("res://scripts/material_factory.gd")

## Alçada del centre del cos dins del model modular (els peus són a Y=0).
const BODY_CENTER_Y := 0.86
## El cos tombat necessita una mica d'alçada perquè l'esquena no traspassi
## la vorera (el gruix del tors és d'uns 0,24 m).
const BODY_LIFT := 0.14
## Distància del terra a l'eix del cos tombat.
const BLOOD_Y := 0.006

## Posicions de les dues mostres: un home i una dona, amb roba estripada del
## mateix catàleg que la resta de personatges.
const STYLES: Array[Dictionary] = [
	{
		"gender": &"home", "skin_tone": 3, "hair_style": 2, "hair_tone": 2,
		"beard_style": 2, "top": &"camiseta_estripada", "bottom": &"texans_estripats",
	},
	{
		"gender": &"dona", "skin_tone": 0, "hair_style": 7, "hair_tone": 1,
		"beard_style": 0, "top": &"camisa_estripada", "bottom": &"texans_estripats",
	},
]

## Ossos que es fan servir per tombar el cos i donar-li una pose de cadàver.
const LIMB_BONES: Array[String] = [
	"pelvis", "spine_01", "spine_02", "spine_03", "neck_01", "head",
	"clavicle_l", "upperarm_l", "lowerarm_l", "hand_l",
	"clavicle_r", "upperarm_r", "lowerarm_r", "hand_r",
	"thigh_l", "calf_l", "foot_l", "thigh_r", "calf_r", "foot_r",
]


static func build(parent: Node3D, pos: Vector3, yaw_deg: float,
		missing_leg: bool, seed_v: int) -> Node3D:
	var root := Node3D.new()
	root.name = "CadaverMigMenjat"
	root.position = pos
	root.rotation_degrees.y = yaw_deg
	parent.add_child(root)

	var blood := MaterialFactoryScript.make_material(
		Color(0.15, 0.018, 0.014), 0.2, 0.0, 0.55, 2.2, seed_v + 4)
	var cloth_dark := MaterialFactoryScript.make_material(
		Color(0.12, 0.12, 0.10), 0.96, 0.0, 0.6, 3.2, seed_v + 1)
	var bone_mat := MaterialFactoryScript.make_material(
		Color(0.42, 0.38, 0.29), 0.84, 0.0, 0.65, 3.5, seed_v + 3)

	_build_blood_pool(root, blood, seed_v)
	_build_cloth_scraps(root, cloth_dark, seed_v)
	_build_body(root, missing_leg, seed_v)
	if missing_leg:
		_build_bone_stump(root, bone_mat, blood)
	return root


## Bassal de sang irregular format per discs aixafats i esquitxades.
static func _build_blood_pool(root: Node3D, mat: Material, seed_v: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	_part(root, MeshFactory.cylinder(0.48, 0.006, 22),
		Vector3(0.05, BLOOD_Y, 0.02), Vector3.ZERO, mat, Vector3(1.0, 1.0, 0.62))
	_part(root, MeshFactory.cylinder(0.30, 0.005, 18),
		Vector3(-0.28, BLOOD_Y + 0.001, 0.18), Vector3.ZERO, mat, Vector3(0.9, 1.0, 0.65))
	_part(root, MeshFactory.cylinder(0.22, 0.005, 16),
		Vector3(0.34, BLOOD_Y + 0.001, -0.34), Vector3.ZERO, mat, Vector3(0.8, 1.0, 0.7))
	for i in range(7):
		var ang := rng.randf_range(0.0, TAU)
		var dist := rng.randf_range(0.55, 0.95)
		_part(root, MeshFactory.cylinder(rng.randf_range(0.025, 0.07), 0.004, 10),
			Vector3(cos(ang) * dist, BLOOD_Y + 0.002, sin(ang) * dist * 0.7),
			Vector3.ZERO, mat)


## Draps estripats i restes de roba escampats vora el cos.
static func _build_cloth_scraps(root: Node3D, mat: Material, seed_v: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v + 31
	for i in range(4):
		var ang := rng.randf_range(0.0, TAU)
		var dist := rng.randf_range(0.48, 0.82)
		_part(root, MeshFactory.box(Vector3(rng.randf_range(0.16, 0.30), 0.012,
			rng.randf_range(0.10, 0.20))),
			Vector3(cos(ang) * dist, 0.014, sin(ang) * dist * 0.7),
			Vector3(0.0, rng.randf_range(-0.8, 0.8), 0.04), mat)


## Cos modular tombat d'esquena. El pivot gira el personatge -90° sobre X:
## el cap queda cap a -Z local i la cara mira cap amunt.
static func _build_body(root: Node3D, missing_leg: bool, seed_v: int) -> ModularCharacter:
	var pivot := Node3D.new()
	pivot.name = "Cos"
	pivot.position = Vector3(0.0, BODY_LIFT, 0.0)
	pivot.rotation.x = -PI * 0.5
	root.add_child(pivot)

	var character := ModularCharacter.new()
	character.name = "ModularCharacter"
	pivot.add_child(character)
	var style: Dictionary = STYLES[0 if missing_leg else 1]
	character.position = Vector3(0.0, -BODY_CENTER_Y, 0.0)
	character.setup({
		"gender": style["gender"],
		"skin_tone": style["skin_tone"],
		"hair_style": style["hair_style"],
		"hair_tone": style["hair_tone"],
		"beard_style": style["beard_style"],
		"top": style["top"],
		"bottom": style["bottom"],
		"face_traits": seed_v, "build": 1, "dirt": 1.0,
		"zone": "clavegueram",
	})
	var ap := character.animation_player()
	if ap != null:
		ap.stop(true)
		ap.active = false
	var skel := character.skeleton()
	if skel != null:
		_reset_pose(skel)
		_apply_dead_pose(skel, missing_leg)
	return character


## Posa els ossos en una postura de cadàver: cames desmanegades, un braç
## estès cap a la nota i l'altre caigut sobre el cos.
static func _apply_dead_pose(skel: Skeleton3D, missing_leg: bool) -> void:
	# Les mans i els avantbraços descansen al pla del terra.
	_rotate_bone_world(skel, "lowerarm_l", Vector3.RIGHT, 0.95)
	_rotate_bone_world(skel, "hand_l", Vector3.RIGHT, 0.8)
	_rotate_bone_world(skel, "lowerarm_r", Vector3.RIGHT, 0.95)
	_rotate_bone_world(skel, "hand_r", Vector3.RIGHT, 0.8)
	# Braç esquerre una mica obert; el dret estès cap enfora.
	_rotate_bone_world(skel, "upperarm_l", Vector3.BACK, 0.28)
	_rotate_bone_world(skel, "upperarm_r", Vector3.BACK, -0.62)
	_rotate_bone_world(skel, "lowerarm_r", Vector3.BACK, -0.22)
	# Cap tombat cap a un costat i espatlla desmanegada.
	_rotate_bone_world(skel, "neck_01", Vector3.BACK, 0.16)
	_rotate_bone_world(skel, "head", Vector3.BACK, 0.28)
	_rotate_bone_world(skel, "spine_02", Vector3.BACK, 0.05)
	# Cames: una de recta i l'altra lleugerament doblegada.
	_rotate_bone_world(skel, "thigh_l", Vector3.BACK, 0.15)
	_rotate_bone_world(skel, "thigh_r", Vector3.BACK, -0.19)
	if not missing_leg:
		_rotate_bone_world(skel, "thigh_l", Vector3.RIGHT, -0.30)
		_rotate_bone_world(skel, "calf_l", Vector3.RIGHT, 0.62)
		_rotate_bone_world(skel, "foot_l", Vector3.RIGHT, -0.25)
	else:
		# Cama dreta a mig menjar: la part sota el genoll queda col·lapsada.
		_rotate_bone_world(skel, "thigh_r", Vector3.RIGHT, -0.18)
		_collapse_bone(skel, "calf_r", 0.025)
		_collapse_bone(skel, "foot_r", 0.025)


## Tros d'os i sang a la cama rosegada.
static func _build_bone_stump(root: Node3D, bone_mat: Material, blood: Material) -> void:
	# Coordenades aproximades del genoll dret dins del root tombat.
	_part(root, MeshFactory.cylinder(0.017, 0.19, 8),
		Vector3(-0.24, 0.05, 0.34), Vector3(0.0, 0.5, PI * 0.5), bone_mat,
		Vector3(1.0, 1.0, 0.7))
	_part(root, MeshFactory.cylinder(0.13, 0.005, 14),
		Vector3(-0.26, BLOOD_Y + 0.003, 0.32), Vector3.ZERO, blood,
		Vector3(0.75, 1.0, 1.15))


## Reinicia l'esquelet a la pose de repòs abans d'aplicar-hi la pose de mort.
static func _reset_pose(skel: Skeleton3D) -> void:
	for i in range(skel.get_bone_count()):
		var rest := skel.get_bone_rest(i)
		skel.set_bone_pose_position(i, rest.origin)
		skel.set_bone_pose_rotation(i, rest.basis.get_rotation_quaternion())
		skel.set_bone_pose_scale(i, rest.basis.get_scale())


## Col·lapsa un os cap al seu origen (simula el membre rosegat).
static func _collapse_bone(skel: Skeleton3D, bone_name: String, factor: float) -> void:
	var idx := skel.find_bone(bone_name)
	if idx < 0:
		return
	skel.set_bone_pose_scale(idx, Vector3.ONE * factor)


## Rota un os al voltant d'un eix expressat en l'espai de l'esquelet.
static func _rotate_bone_world(skel: Skeleton3D, bone_name: String,
		axis: Vector3, angle: float) -> void:
	var idx := skel.find_bone(bone_name)
	if idx < 0 or absf(angle) < 0.0001:
		return
	var parent := skel.get_bone_parent(idx)
	var parent_rot := _global_rotation(skel, parent)
	var axis_local := (parent_rot.inverse() * axis).normalized()
	var q := Quaternion(axis_local, angle)
	skel.set_bone_pose_rotation(idx, q * skel.get_bone_pose_rotation(idx))


static func _global_rotation(skel: Skeleton3D, idx: int) -> Quaternion:
	var chain: Array[int] = []
	var cur := idx
	while cur >= 0:
		chain.push_front(cur)
		cur = skel.get_bone_parent(cur)
	var q := Quaternion.IDENTITY
	for b in chain:
		q = q * skel.get_bone_pose_rotation(b)
	return q


static func _part(parent: Node3D, mesh: Mesh, pos: Vector3, rot: Vector3,
		mat: Material, scale_v := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	mi.scale = scale_v
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(mi)
	return mi
