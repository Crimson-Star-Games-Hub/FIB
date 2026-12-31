class_name CharacterWardrobe
extends RefCounted
## Com encaixa la roba d'un `ModularCharacter`: quina pell queda tapada, quines
## camises van per dins del pantaló i quines sabates porta cadascú.

## Peces que amaguen la mateixa pell que una altra (`Hide_<peça>` del cos).
const HIDE_LIKE := {
	"top_vest": "top_tank", "top_hoodie": "top_sweater", "top_trench": "top_sweater",
	"bottom_skirt": "bottom_shorts", "bottom_overalls": "bottom_trousers", "bottom_tucked": "bottom_trousers",
}
## Parts de baix amb cinturó o pitet: la camisa s'hi posa per dins.
const BELTED: Array[String] = ["bottom_skirt", "bottom_overalls", "bottom_tucked"]
const BIB := "bottom_overalls"
## Parts de dalt que sempre van per fora.
const OUTER: Array[String] = [
	"top_jacket", "top_militar", "top_leather", "top_doctor_coat", "top_coat_worn", "top_suit", "top_trench", "top_vest", "top_fisherman",
]
## La gavardina tapa els pantalons fins a mitja cuixa.
const LONG_COAT := "top_trench"
const COAT_LOW := -0.62
## Alçada del cinturó entre la cuixa (0) i el coll (1), com a `gear_kit.Rig.y`.
const BELT := 0.135
## Per sobre del cinturó, el pitet arriba fins aquí i fa aquesta mitja amplada.
const BIB_WAIST := 0.20
## Darrere la camisa hi entra més: en ajupir-se s'hi veuria l'esquena.
const TUCK_BACK := 0.07
const BIB_TOP := 0.50
const BIB_HALF := 0.10
## Més enllà ja són les mànigues.
const TRUNK_HALF := 0.24
const LOD_ANGLE := 25.0
## Els plecs ja són a la llum cuita: la malla es pot simplificar abans.
const CLOTH_LOD_BIAS := 0.4

const SHOE_COLORS: Array[Color] = [
	Color(0.075, 0.066, 0.060), Color(0.150, 0.090, 0.058), Color(0.045, 0.045, 0.048),
	Color(0.260, 0.170, 0.100), Color(0.130, 0.125, 0.105),
]
## Mitjana lineal de la textura de les sabates (cuir negre).
const SHOE_LEVEL := 0.016
## Amb menys brutícia que aquesta, les sabates van enllustrades.
const POLISHED := 0.11

static var _cuts: Dictionary = {}
static var _shoes: Dictionary = {}


static func hide_key(mesh_key: StringName) -> String:
	return "Hide_" + String(HIDE_LIKE.get(String(mesh_key), String(mesh_key)))


static func cover_skin(body: MeshInstance3D, mesh_keys: Array[StringName]) -> void:
	var active := mesh_keys.map(hide_key)
	for i in range(body.mesh.get_blend_shape_count()):
		var shape := String(body.mesh.get_blend_shape_name(i))
		# Les formes de cara també són shape keys del cos: no es toquen.
		if shape.begins_with("Hide_"):
			body.set_blend_shape_value(i, 1.0 if active.has(shape) else 0.0)


## Retalla les malles que quedarien l'una dins de l'altra: la camisa va per dins
## del pantaló amb cinturó, i sota un abric no hi surten ni cinturó ni butxaques.
static func layer(top: Node, bottom: Node, top_key: StringName, bottom_key: StringName, skeleton: Skeleton3D) -> void:
	var belted := BELTED.has(String(bottom_key))
	var outer := OUTER.has(String(top_key))
	var top_cut := ""
	if belted and not outer:
		top_cut = "bib" if String(bottom_key) == BIB else "tuck"
	var bottom_cut := ""
	if String(top_key) == LONG_COAT:
		bottom_cut = "coat"
	elif belted and outer:
		bottom_cut = "straps" if String(bottom_key) == BIB else "belt"
	_apply_cut(top, top_cut, skeleton)
	_apply_cut(bottom, bottom_cut, skeleton)


static func _apply_cut(garment: Node, cut: String, skeleton: Skeleton3D) -> void:
	if garment == null:
		return
	for mi: MeshInstance3D in garment.find_children("*", "MeshInstance3D", true, false):
		if not mi.has_meta(&"whole"):
			if cut.is_empty():
				continue
			mi.set_meta(&"whole", mi.mesh)
		var whole: Mesh = mi.get_meta(&"whole")
		mi.mesh = whole if cut.is_empty() else _cut_mesh(whole, cut, skeleton)


## Cert si el punt (alçada `h` del tors) queda tapat per l'altra peça.
static func _is_covered(cut: String, surface: int, h: float, p: Vector3) -> bool:
	match cut:
		"tuck":
			return h < (BELT if p.z > -0.03 else BELT - TUCK_BACK) and absf(p.x) < TRUNK_HALF
		"bib":
			return absf(p.x) < TRUNK_HALF and (h < (BIB_WAIST if p.z > -0.03 else BELT - TUCK_BACK) or (h < BIB_TOP and absf(p.x) < BIB_HALF and p.z > 0.03))
		"belt":
			return surface > 0 and h > BELT - 0.12
		"straps":
			return h > BELT
		"coat":
			return h > COAT_LOW
	return false


static func _cut_mesh(whole: Mesh, cut: String, skeleton: Skeleton3D) -> Mesh:
	var key := "%s|%s" % [whole.get_instance_id(), cut]
	if _cuts.has(key):
		return _cuts[key][1]
	var hip := skeleton.get_bone_global_rest(skeleton.find_bone("thigh_l")).origin.y
	var span := skeleton.get_bone_global_rest(skeleton.find_bone("neck_01")).origin.y - hip
	var out := ImporterMesh.new()
	for s in range(whole.get_surface_count()):
		var arrays := whole.surface_get_arrays(s)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var kept := PackedInt32Array()
		for t in range(0, indices.size(), 3):
			var mid := (points[indices[t]] + points[indices[t + 1]] + points[indices[t + 2]]) / 3.0
			if not _is_covered(cut, s, (mid.y - hip) / span, mid):
				kept.append_array([indices[t], indices[t + 1], indices[t + 2]])
		if kept.is_empty():
			kept.append_array([0, 0, 0])
		arrays[Mesh.ARRAY_INDEX] = kept
		out.add_surface(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, whole.surface_get_material(s))
	out.generate_lods(60.0, LOD_ANGLE, [])
	# La malla sencera es guarda amb la retallada: si no, l'identificador es reutilitzaria.
	_cuts[key] = [whole, out.get_mesh()]
	return _cuts[key][1]


## Sabates de cadascú: color segons la persona i pols segons com va de brut.
static func shoe_material(source: BaseMaterial3D, traits: int, dirt: float) -> ShaderMaterial:
	var color := 2 if dirt < POLISHED and traits > 0 else traits % SHOE_COLORS.size()
	var worn := snappedf(clampf(0.25 + dirt, 0.0, 1.0), 0.25)
	var key := "%d|%d|%.2f" % [source.get_instance_id(), color, worn]
	if _shoes.has(key):
		return _shoes[key]
	var mat := ShaderMaterial.new()
	mat.resource_name = "CH_Shoes"
	mat.shader = load(CharacterFabrics.CLOTH_SHADER) as Shader
	mat.set_shader_parameter("albedo_tex", source.albedo_texture)
	mat.set_shader_parameter("normal_tex", source.normal_texture)
	mat.set_shader_parameter("grime_tex", MaterialFactory.grime_noise())
	mat.set_shader_parameter("tint", SHOE_COLORS[color])
	mat.set_shader_parameter("texture_level", SHOE_LEVEL)
	mat.set_shader_parameter("mono", true)
	mat.set_shader_parameter("unbaked", Color(1.0, 0.55, 0.0, worn))
	mat.set_shader_parameter("weave_strength", 0.0)
	mat.set_shader_parameter("normal_strength", 0.9)
	mat.set_shader_parameter("grime_scale", 2.0)
	mat.set_shader_parameter("roughness", lerpf(0.46, 0.78, worn))
	mat.set_shader_parameter("specular", 0.35)
	mat.set_shader_parameter("sheen", 0.0)
	mat.set_shader_parameter("wear", worn)
	mat.set_shader_parameter("dirt", worn)
	_shoes[key] = mat
	return mat
