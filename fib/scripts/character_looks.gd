class_name CharacterLooks
extends RefCounted
## Cara, cabell i barba d'un `ModularCharacter`: quines malles es veuen i quines
## shape keys s'activen. Les formes i els trets surten de
## `assets/models/characters_source/face_shapes.py`.

## Els blens són targetes soltes: el LOD normal els esborraria massa aviat.
const HAIR_LOD_BIAS := 2.0
## Les sabates de MakeHuman tenen 16.000 triangles: es simplifiquen abans.
const SHOE_LOD_BIAS := 0.35
const DETAIL_RANGES := {"Eyelashes": 10.0, "Eyebrows": 18.0, "Eyes": 28.0}
## Malles que segueixen la forma de la cara, a més de les barbes.
const FACE_MESHES: Array[String] = ["Body", "Eyebrows", "Eyelashes"]
const TRAIT_PREFIX := "Trait"
const AGE_TRAIT := "TraitAge"
## Pes del tret d'edat per a jove, adult i gran.
const AGE_WEIGHTS: Array[float] = [-0.35, 0.0, 0.85]
## Fins on poden arribar els trets a l'atzar (en tots dos sentits).
const TRAIT_RANGE := 0.60
const STUBBLE_MAX := 0.8
const FRECKLED := 0.3


## Pes de cada tret per a una llavor (0 = cara neutra). Sempre surt igual.
static func trait_weights(traits: int, age: int) -> Dictionary:
	var out := {AGE_TRAIT: AGE_WEIGHTS[clampi(age, 0, AGE_WEIGHTS.size() - 1)]}
	var rng := RandomNumberGenerator.new()
	rng.seed = traits
	for key in CharacterStyleLibrary.FACE_TRAIT_NAMES:
		if key != AGE_TRAIT:
			out[key] = 0.0 if traits <= 0 else rng.randf_range(-TRAIT_RANGE, TRAIT_RANGE)
	return out


static func apply_face(meshes: Array[MeshInstance3D], face_shape: int, traits: int, age: int, strength: float, amount: float = 1.0) -> void:
	var weights := trait_weights(traits, age)
	weights[CharacterStyleLibrary.FACE_NODE_NAMES[face_shape]] = strength
	for mi in meshes:
		if mi.mesh == null or not (FACE_MESHES.has(String(mi.name)) or CharacterStyleLibrary.BEARD_NODE_NAMES.has(String(mi.name))):
			continue
		for i in range(mi.mesh.get_blend_shape_count()):
			var key := String(mi.mesh.get_blend_shape_name(i))
			if key.begins_with("Face") or key.begins_with(TRAIT_PREFIX):
				mi.set_blend_shape_value(i, float(weights.get(key, 0.0)) * amount)


## Pell de cada persona: ombra de barba, pigues, clapes, brutícia i pell de Ghoul. Van com a
## paràmetres d'instància i no parteixen el material compartit.
static func apply_skin(meshes: Array[MeshInstance3D], opts: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(opts["traits"]) + 77
	var male: bool = opts["gender"] == CharacterStyleLibrary.GENDER_MALE
	var bearded := int(opts["beard_style"]) != CharacterStyleLibrary.BEARD_NONE
	var stubble := 0.45 if bearded else rng.randf_range(0.0, STUBBLE_MAX)
	var fair := int(opts["skin_tone"]) <= 1
	for mi in meshes:
		if String(mi.name) != "Body":
			continue
		mi.set_instance_shader_parameter(&"stubble", stubble if male and int(opts["age"]) != 0 else 0.0)
		mi.set_instance_shader_parameter(&"freckles", rng.randf_range(0.3, 1.0) if fair and rng.randf() < FRECKLED else 0.0)
		mi.set_instance_shader_parameter(&"blotch_offset", rng.randf())
		mi.set_instance_shader_parameter(&"dirt", float(opts["dirt"]))
		mi.set_instance_shader_parameter(&"decay", float(opts.get("ghoul", 0.0)))


## Celles, pestanyes i ulls no es distingeixen de lluny, i són tres malles amb
## pell pròpia per personatge.
static func apply_detail_ranges(meshes: Array[MeshInstance3D]) -> void:
	for mi in meshes:
		if DETAIL_RANGES.has(String(mi.name)):
			mi.visibility_range_end = DETAIL_RANGES[String(mi.name)]
			mi.visibility_range_end_margin = 1.0
			# La seva ombra no es veu mai: el cap i el cabell ja en fan.
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif mi.name == &"Shoes":
			mi.lod_bias = SHOE_LOD_BIAS


static func apply_hair(meshes: Array[MeshInstance3D], hair_style: int) -> void:
	for mi in meshes:
		var idx := CharacterStyleLibrary.HAIR_NODE_NAMES.find(String(mi.name))
		if idx >= 0:
			mi.visible = hair_style == idx
			mi.lod_bias = HAIR_LOD_BIAS


static func apply_beard(meshes: Array[MeshInstance3D], beard_style: int) -> void:
	for mi in meshes:
		var idx := CharacterStyleLibrary.BEARD_NODE_NAMES.find(String(mi.name))
		if idx >= 0:
			mi.visible = beard_style == idx + 1
			mi.lod_bias = HAIR_LOD_BIAS
