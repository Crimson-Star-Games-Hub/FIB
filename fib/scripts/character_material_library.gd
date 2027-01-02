class_name CharacterMaterialLibrary
extends RefCounted
## Materials dels personatges modulars realistes (MakeHuman/MPFB + Blender).
##
## Els GLB de `assets/models/characters/` porten textures PBR reals incrustades
## (pell, ulls, celles, pestanyes, cabells, barbes, sabates i roba). Aquesta biblioteca:
##   - Substitueix la pell per una de les 6 variants reals de cada gènere a
##     `assets/models/characters/skins/{male,female}/m_N|f_N.jpg` (+ normals),
##     de manera que cada NPC pot tenir un to de pell i un rostre creïbles.
##   - Configura els ulls (brillantor), celles/pestanyes/cabells/barbes (retall
##     alfa i doble cara) i sabates.
##   - Tenyeix la roba conservant la difusa (neutra o a tot color) i el mapa de
##     normals del GLB; el tint multiplica el teixit i la paleta de zona s'hi
##     aplica a sobre (excepte a les peces a tot color amb tint blanc).
##   - Manté la roba interior amb `PbrShaderMaterial` (teixit procedural PBR en
##     espai objecte) perquè no depèn de textures incrustades.

const SKIN_TONES: Array[Color] = [
	Color(1.00, 0.93, 0.86), Color(1.00, 0.88, 0.80), Color(1.00, 0.84, 0.72),
	Color(1.00, 0.78, 0.64), Color(0.92, 0.76, 0.62), Color(0.84, 0.66, 0.52),
]
## Colors de cabell reals: la mitjana visible és `to × 0,58` (vegeu el shader).
const HAIR_TONES: Array[Color] = [
	Color(0.95, 0.92, 0.87), Color(0.47, 0.37, 0.29), Color(0.31, 0.285, 0.265),
	Color(0.87, 0.735, 0.55), Color(0.72, 0.45, 0.29), Color(0.67, 0.665, 0.65),
]
## Iris: marró fosc, marró, avellana, verd, blau gris, gris i el blanquinós dels Ghouls.
const EYE_TONES: Array[Color] = [
	Color(0.30, 0.18, 0.11), Color(0.42, 0.26, 0.15), Color(0.48, 0.37, 0.20),
	Color(0.38, 0.45, 0.31), Color(0.38, 0.49, 0.58), Color(0.46, 0.50, 0.52),
	Color(0.78, 0.76, 0.62),
]
const GHOUL_EYE := 6
## Reflectància real (lineal) que ha de tenir la cara de cada to de pell, i la mitjana
## de la cara a cada textura: les originals eren massa blanques i amb el sol es cremaven.
const SKIN_TARGET: Array[Vector3] = [
	Vector3(0.46, 0.283, 0.205), Vector3(0.42, 0.244, 0.163), Vector3(0.37, 0.212, 0.133),
	Vector3(0.29, 0.155, 0.092), Vector3(0.175, 0.084, 0.048), Vector3(0.108, 0.056, 0.036),
]
const SKIN_MEAN := {
	"m": [Vector3(0.798, 0.527, 0.397), Vector3(0.657, 0.378, 0.246), Vector3(0.500, 0.301, 0.167),
		Vector3(0.300, 0.152, 0.082), Vector3(0.164, 0.072, 0.037), Vector3(0.083, 0.042, 0.025)],
	"f": [Vector3(0.883, 0.654, 0.526), Vector3(0.686, 0.412, 0.284), Vector3(0.570, 0.381, 0.240),
		Vector3(0.351, 0.171, 0.092), Vector3(0.178, 0.078, 0.041), Vector3(0.105, 0.065, 0.047)],
}
## Contrast de la textura: les arrugues pintades de les pells grans eren massa marcades.
const SKIN_CONTRAST := 1.25
const SKIN_CONTRAST_OLD := 0.85
const SKIN_RELIEF := 0.55
const SKIN_RELIEF_OLD := 1.0
const SKIN_ROUGHNESS := 0.52
const SKIN_ROUGHNESS_OLD := 0.60
const SKIN_DIR := "res://assets/models/characters/skins"
## Edat a partir de la qual la pell fa servir les variants envellides (`_old`).
const AGED_FROM := 2
## Claus de les textures de cicatriu (`skins/{male,female}/scar_<clau>.png`).
const SCAR_TEXTURE_KEYS: Array[String] = ["", "cheek", "brow", "chin"]
const SKIN_SHADER := "res://shaders/character_skin.gdshader"
const HAIR_SHADER := "res://shaders/character_hair.gdshader"
const EYE_SHADER := "res://shaders/character_eye.gdshader"
const CLOTH_SHADER := "res://shaders/character_cloth.gdshader"
const FABRIC_DIR := "res://assets/materials/ambientcg"
## Mida real que ocupa una repetició del teixit fi.
const WEAVE_METERS := {&"cloth": 0.10, &"leather": 0.16}
## Mida d'una repetició de les taques de brutícia i desgast.
const GRIME_METERS := 0.75
const WEAVE_TEXTURES := {&"cloth": "fabric030", &"leather": "leather037"}
const HAIR_NORMAL_DIR := "res://assets/models/characters/skins/hair"
## Atles de brins compartit per tots els pentinats, barbes i celles (`characters_source/hair`).
const HAIR_CARDS := "hair_cards"
## Textura de cada rol de cabell, barba o celles.
const HAIR_TEXTURE_FILES := {
	"HairShort": HAIR_CARDS, "HairShortAlt": HAIR_CARDS, "HairMilitary": HAIR_CARDS,
	"HairAfro": HAIR_CARDS, "HairLong": HAIR_CARDS, "HairBob": HAIR_CARDS,
	"HairBobSilver": HAIR_CARDS, "HairPonytail": HAIR_CARDS, "HairBraid": HAIR_CARDS,
	"HairSwept": HAIR_CARDS, "HairCrest": HAIR_CARDS, "HairUndercut": HAIR_CARDS,
	"HairUpdo": HAIR_CARDS, "HairWavyBob": HAIR_CARDS, "HairBangsBob": HAIR_CARDS,
	"HairBraidBun": HAIR_CARDS, "HairHazel": HAIR_CARDS,
	"HairShaved": HAIR_CARDS, "HairBalding": HAIR_CARDS, "HairDreads": HAIR_CARDS,
	"HairCornrows": HAIR_CARDS, "HairMullet": HAIR_CARDS, "HairCurtains": HAIR_CARDS,
	"HairSlickPart": HAIR_CARDS, "HairCurlyTop": HAIR_CARDS, "HairManBun": HAIR_CARDS,
	"HairRoughLong": HAIR_CARDS, "HairPixie": HAIR_CARDS, "HairSideShave": HAIR_CARDS,
	"HairTwinBraids": HAIR_CARDS, "HairSpaceBuns": HAIR_CARDS, "HairCurlyLong": HAIR_CARDS,
	"HairDecoWave": HAIR_CARDS, "HairMessyBun": HAIR_CARDS,
	"BeardScruffy": HAIR_CARDS, "BeardFull": HAIR_CARDS, "BeardMoustache": HAIR_CARDS,
	"BeardGoatee": HAIR_CARDS, "BeardLong": HAIR_CARDS, "BeardMutton": HAIR_CARDS,
	"Eyebrows": HAIR_CARDS,
}
## Lluminositat mitjana de cada textura de cabell/barba/celles (per normalitzar
## el tint i poder fer cabells blancs fins i tot sobre textures fosques).
const HAIR_CARDS_LUMA := 0.32
## Cabells sense una direcció clara: brillen com un volum i no com una cinta.
const HAIR_CURLY: Array[String] = [
	"HairAfro", "HairMilitary", "HairShaved", "HairDreads", "HairCornrows", "HairCurlyTop", "HairCurlyLong",
	"BeardFull", "BeardScruffy", "BeardGoatee", "BeardLong", "BeardMutton", "Eyebrows",
]
## Les celles i les pestanyes són més fosques que el cabell.
const BROW_DARKEN := 0.08
const LASH_DARKEN := 0.80
const UNDERWEAR_TOP_COLOR := Color(0.78, 0.78, 0.74)
const UNDERWEAR_BOTTOM_COLOR := Color(0.16, 0.19, 0.25)

static var _cache: Dictionary = {}


static func _wrap(value: int, size: int) -> int:
	return posmod(value, maxi(size, 1))


static func _load_tex(path: String) -> Texture2D:
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D


## Material de pell realista a partir de les textures externes de MakeHuman.
## `gender`: &"home"/&"male" (masculí) o &"dona"/&"female" (femení).
## `age`: 0 jove, 1 adult, 2 gran (a partir de 2 usa les textures `_old` amb
## arrugues i taques d'edat). `scar`: 0 cap, 1 galta, 2 cella, 3 barbeta.
static func skin(tone: int, gender: StringName = &"home", age: int = 0, scar: int = 0) -> Material:
	var idx := _wrap(tone, SKIN_TONES.size())
	var female := gender == &"dona" or gender == &"female"
	var folder := "female" if female else "male"
	var prefix := "f" if female else "m"
	var scar_idx := clampi(scar, 0, SCAR_TEXTURE_KEYS.size() - 1)
	var aged := age >= AGED_FROM
	var key := "skin|%s|%d|%d|%d" % [folder, idx, 1 if aged else 0, scar_idx]
	if _cache.has(key):
		return _cache[key] as Material
	var suffix := "_old" if aged else ""
	var albedo := _load_tex("%s/%s/%s_%d%s.jpg" % [SKIN_DIR, folder, prefix, idx, suffix])
	if albedo == null:
		albedo = _load_tex("%s/male/m_0.jpg" % SKIN_DIR)
	if albedo == null:
		return null
	var nrm := _load_tex("%s/%s/%s_%d%s_n.jpg" % [SKIN_DIR, folder, prefix, idx, suffix])
	if nrm == null and aged:
		nrm = _load_tex("%s/%s/%s_%d_n.jpg" % [SKIN_DIR, folder, prefix, idx])
	var mat := ShaderMaterial.new()
	mat.resource_name = "CH_Skin_%s_%d%s" % [prefix, idx, suffix]
	mat.shader = load(SKIN_SHADER) as Shader
	mat.set_shader_parameter("albedo_tex", albedo)
	mat.set_shader_parameter("normal_tex", nrm)
	mat.set_shader_parameter("pore_tex", MaterialFactory.pore_normal())
	mat.set_shader_parameter("blotch_tex", MaterialFactory.grime_noise())
	mat.set_shader_parameter("mean", SKIN_MEAN[prefix][idx])
	mat.set_shader_parameter("target", SKIN_TARGET[idx])
	mat.set_shader_parameter("contrast", SKIN_CONTRAST_OLD if aged else SKIN_CONTRAST)
	mat.set_shader_parameter("normal_strength", SKIN_RELIEF_OLD if aged else SKIN_RELIEF)
	mat.set_shader_parameter("roughness", SKIN_ROUGHNESS_OLD if aged else SKIN_ROUGHNESS)
	# La melanina absorbeix la llum que es dispersa per sota.
	mat.set_shader_parameter("scatter", lerpf(1.0, 0.45, idx / float(SKIN_TONES.size() - 1)))
	mat.set_shader_parameter("use_scar", false)
	if scar_idx > 0:
		var scar_key := SCAR_TEXTURE_KEYS[scar_idx]
		var scar_tex := _load_tex("%s/%s/scar_%s.png" % [SKIN_DIR, folder, scar_key])
		if scar_tex != null:
			mat.set_shader_parameter("use_scar", true)
			mat.set_shader_parameter("scar_tex", scar_tex)
			mat.set_shader_parameter("scar_normal_tex",
				_load_tex("%s/%s/scar_%s_n.png" % [SKIN_DIR, folder, scar_key]))
	_cache[key] = mat
	return mat


## Color d'ulls creïble per a un aspecte: fosc a les pells fosques i variat a les
## clares, lligat al cabell. No és una opció nova: surt sempre igual.
static func eye_tone_for(skin_tone: int, hair_tone: int, face_shape: int) -> int:
	if _wrap(skin_tone, SKIN_TONES.size()) >= 3:
		return 0
	match _wrap(hair_tone, HAIR_TONES.size()):
		3:
			return 4
		4:
			return 3
	return [1, 2, 0, 5, 1, 3, 0][posmod(face_shape, 7)]


static func eyes(source: Material, eye_tone: int) -> ShaderMaterial:
	var tex := (source as BaseMaterial3D).albedo_texture if source is BaseMaterial3D else null
	if tex == null:
		return null
	var mat := ShaderMaterial.new()
	mat.resource_name = "CH_Eyes"
	mat.shader = load(EYE_SHADER) as Shader
	mat.set_shader_parameter("source_tex", tex)
	mat.set_shader_parameter("iris_color", EYE_TONES[_wrap(eye_tone, EYE_TONES.size())])
	return mat


## Tint de cabell (multiplicatiu sobre la textura del GLB).
static func hair_tint(tone: int) -> Color:
	return HAIR_TONES[_wrap(tone, HAIR_TONES.size())]


## Deriva un material del GLB (textures incrustades) i l'adapta al seu paper.
## `age` i `scar` només afecten la pell; `beard_tone` permet pintar la barba
## d'un color diferent del cabell (per defecte, el mateix to).
static func base_material_for_role(role: String, source: Material, skin_tone: int, hair_tone: int,
		gender: StringName = &"home", age: int = 0, beard_tone: int = -1, scar: int = 0,
		eye_tone: int = 0) -> Material:
	match role:
		"Body":
			var sk := skin(skin_tone, gender, age, scar)
			if sk != null:
				return sk
		"UnderwearTop":
			return underwear_top()
		"UnderwearBottom":
			return underwear_bottom()
	if source == null:
		return material_for_name(role)
	var female := gender == &"dona" or gender == &"female"
	var is_beard := role.begins_with("Beard")
	var tone_idx := _wrap(beard_tone if is_beard and beard_tone >= 0 else hair_tone, HAIR_TONES.size())
	var key := "base|%s|%s|%d|%d|%s" % [role, "f" if female else "m", tone_idx, eye_tone, str(source.get_instance_id())]
	if _cache.has(key):
		return _cache[key] as Material
	if source is StandardMaterial3D:
		var src := source as StandardMaterial3D
		var bm := src.duplicate() as StandardMaterial3D
		bm.resource_name = "CH_" + role
		bm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if role == "Eyes":
			var eye_mat := eyes(source, eye_tone)
			if eye_mat != null:
				_cache[key] = eye_mat
				return eye_mat
		elif role == "Shoes":
			bm.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
			bm.cull_mode = BaseMaterial3D.CULL_BACK
			bm.roughness = 0.48
			bm.metallic = 0.0
			bm.metallic_specular = 0.32
			bm.normal_scale = 0.85
		elif role == "Eyebrows" or role == "Eyelashes" or role.begins_with("Hair") or is_beard:
			var is_eyebrow := role == "Eyebrows"
			var is_hair := role.begins_with("Hair") or is_eyebrow or is_beard
			if is_hair:
				var hair_mat := _hair_material(role, source, tone_idx, is_beard, is_eyebrow)
				if hair_mat != null:
					_cache[key] = hair_mat
					return hair_mat
			# Les pestanyes són fils opacs que s'afinen: no necessiten alfa.
			bm.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
			bm.albedo_texture = null
			bm.vertex_color_use_as_albedo = false
			bm.cull_mode = BaseMaterial3D.CULL_DISABLED
			bm.roughness = 0.6
			bm.metallic = 0.0
			bm.albedo_color = hair_tint(tone_idx).darkened(LASH_DARKEN)
		else:
			bm.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
			bm.cull_mode = BaseMaterial3D.CULL_BACK
		_cache[key] = bm
		return bm
	# Si el material no és StandardMaterial3D, el deixem tal qual.
	return source


## Material de cabell/barba/celles amb tint real mitjançant `character_hair`:
## conserva el detall i l'alfa de la textura incrustada del GLB i aplica el to
## triat (blanc, gris, negre, castany, ros o pèl-roig) de manera uniforme.
static func _hair_material(role: String, source: Material, tone_idx: int,
		is_beard: bool, is_eyebrow: bool) -> ShaderMaterial:
	if not ResourceLoader.exists(HAIR_SHADER):
		return null
	var src_tex: Texture2D = null
	if source is BaseMaterial3D:
		src_tex = (source as BaseMaterial3D).albedo_texture
	var texture_file := String(HAIR_TEXTURE_FILES.get(role, ""))
	var is_cards := texture_file == HAIR_CARDS
	if is_cards:
		src_tex = _load_tex("%s/%s.png" % [HAIR_NORMAL_DIR, HAIR_CARDS])
	if src_tex == null:
		return null
	var shader := load(HAIR_SHADER) as Shader
	if shader == null:
		return null
	var mat := ShaderMaterial.new()
	mat.resource_name = "CH_" + role
	mat.shader = shader
	mat.set_shader_parameter("source_tex", src_tex)
	var tone := hair_tint(tone_idx)
	if is_beard:
		tone = tone.darkened(0.10)
	if is_eyebrow:
		tone = tone.darkened(BROW_DARKEN)
	mat.set_shader_parameter("hair_tone", tone)
	mat.set_shader_parameter("source_luma", HAIR_CARDS_LUMA if is_cards else 0.20)
	mat.set_shader_parameter("card_data", is_cards)
	mat.set_shader_parameter("alpha_threshold", 0.06)
	mat.set_shader_parameter("roughness", 0.78 if (is_beard or is_eyebrow) else 0.50)
	mat.set_shader_parameter("specular_amount", 0.5 if (is_beard or is_eyebrow) else 1.0)
	mat.set_shader_parameter("anisotropy", 0.25 if HAIR_CURLY.has(role) else 1.0)
	mat.set_shader_parameter("strand_contrast", 0.7 if is_cards else 1.0)
	if not texture_file.is_empty():
		var normal_path := "%s/%s_n.png" % [HAIR_NORMAL_DIR, texture_file]
		var normal_tex := _load_tex(normal_path)
		if normal_tex != null:
			mat.set_shader_parameter("normal_tex", normal_tex)
			mat.set_shader_parameter("use_normal", true)
			mat.set_shader_parameter("normal_strength", 1.0 if (is_beard or is_eyebrow) else 1.25)
	return mat


## Material d'una peça de roba: textura i plecs del GLB, tint de l'objecte i un
## teixit fi a sobre. `finish`: &"cloth" (mat) o &"leather" (cuir amb capa).
## `uv_density`: UV per metre de la malla (`uv_density_of`), per a la mida del fil.
static func tint_garment(source: Material, color: Color, finish: StringName = &"cloth",
		uv_density: float = 1.0, wear: float = 0.5, baked: bool = false) -> Material:
	if CharacterFabrics.is_fabric(source):
		return CharacterFabrics.for_source(source, color, wear)
	if not (source is BaseMaterial3D) or (source as BaseMaterial3D).albedo_texture == null:
		return garment(color)
	var src := source as BaseMaterial3D
	var leather := finish == &"leather"
	var kind: StringName = &"leather" if leather else &"cloth"
	var key := "cloth|%s|%s|%s|%.2f|%.2f|%s" % [src.get_instance_id(), color.to_html(), kind, uv_density, wear, baked]
	if _cache.has(key):
		return _cache[key] as Material
	var mat := ShaderMaterial.new()
	mat.resource_name = "CH_Garment_" + kind
	mat.shader = load(CLOTH_SHADER) as Shader
	mat.set_shader_parameter("albedo_tex", src.albedo_texture)
	mat.set_shader_parameter("normal_tex", src.normal_texture)
	var folder: String = WEAVE_TEXTURES[kind]
	mat.set_shader_parameter("weave_tex", _load_tex("%s/%s/%s_normal.jpg" % [FABRIC_DIR, folder, folder]))
	mat.set_shader_parameter("weave_scale", 1.0 / maxf(uv_density * float(WEAVE_METERS[kind]), 0.01))
	mat.set_shader_parameter("tint", color)
	mat.set_shader_parameter("grime_tex", MaterialFactory.grime_noise())
	mat.set_shader_parameter("grime_scale", 1.0 / maxf(uv_density * GRIME_METERS, 0.01))
	mat.set_shader_parameter("baked", baked)
	mat.set_shader_parameter("roughness", 0.66 if leather else 0.88)
	mat.set_shader_parameter("specular", 0.34 if leather else 0.22)
	mat.set_shader_parameter("sheen", 0.0 if leather else 0.10)
	mat.set_shader_parameter("coat", 0.05 if leather else 0.0)
	mat.set_shader_parameter("wear", wear)
	mat.set_shader_parameter("dirt", wear)
	_cache[key] = mat
	return mat


## Si la malla porta l'oclusió i el desgast als colors de vèrtex.
static func has_vertex_data(mesh: Mesh) -> bool:
	return mesh is ArrayMesh and mesh.get_surface_count() > 0 \
		and ((mesh as ArrayMesh).surface_get_format(0) & Mesh.ARRAY_FORMAT_COLOR) != 0


## UV per metre d'una malla (mitjana per àrea); es desa a la mateixa malla.
static func uv_density_of(mesh: Mesh) -> float:
	if mesh.has_meta(&"uv_density"):
		return mesh.get_meta(&"uv_density")
	var arrays := mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var area := 0.0
	var uv_area := 0.0
	for t in range(0, index.size() - 2, 3):
		var a := index[t]
		var b := index[t + 1]
		var c := index[t + 2]
		area += (points[b] - points[a]).cross(points[c] - points[a]).length()
		uv_area += absf((uvs[b] - uvs[a]).cross(uvs[c] - uvs[a]))
	var density := sqrt(uv_area / area) if area > 0.0 and uv_area > 0.0 else 1.0
	mesh.set_meta(&"uv_density", density)
	return density


# ---------------------------------------------------------------------------
#  Roba interior i materials de reserva (PBR en espai objecte)
# ---------------------------------------------------------------------------
static func _pbr_make(key: String, folder: String, tint: Color, roughness: float,
		normal: float, uv_scale: float, extra: Dictionary = {}) -> ShaderMaterial:
	if _cache.has(key):
		return _cache[key] as ShaderMaterial
	var def: Dictionary = {
		"folder": folder, "tint": tint, "roughness": roughness, "metallic": 0.0,
		"uv_scale": uv_scale, "normal": normal, "rough_tex_mix": 0.55,
		"edge_strength": 0.0, "grime_amount": 0.16, "variation": 0.05,
		"detail": 0.20, "detail_normal": 0.12, "macro": 0.06, "macro_scale": 0.8,
		"streak": 0.0, "low_damp": 0.0, "rust": 0.0, "orm_ao": 0.35,
		"instance_variation": 0.0,
	}
	def.merge(extra, true)
	var mat := PbrShaderMaterial.make("CH_" + key, def)
	if mat == null:
		var std := StandardMaterial3D.new()
		std.albedo_color = tint
		std.roughness = roughness
		std.metallic = float(def.get("metallic", 0.0))
		_cache[key] = std
		return null
	mat.resource_name = "CH_" + key
	mat.set_shader_parameter("triplanar_world_space", false)
	_cache[key] = mat
	return mat


static func underwear_top() -> Material:
	var mat := _pbr_make("underwear_top", "fabric030", UNDERWEAR_TOP_COLOR, 0.90, 0.65, 3.4, {
		"grime_amount": 0.10, "detail": 0.24, "macro": 0.04,
	})
	if mat != null:
		return mat
	var std := StandardMaterial3D.new()
	std.albedo_color = UNDERWEAR_TOP_COLOR
	std.roughness = 0.9
	_cache["underwear_top"] = std
	return std


static func underwear_bottom() -> Material:
	var mat := _pbr_make("underwear_bottom", "fabric030", UNDERWEAR_BOTTOM_COLOR, 0.88, 0.72, 3.8, {
		"grime_amount": 0.12, "detail": 0.26, "macro": 0.05,
	})
	if mat != null:
		return mat
	var std := StandardMaterial3D.new()
	std.albedo_color = UNDERWEAR_BOTTOM_COLOR
	std.roughness = 0.88
	_cache["underwear_bottom"] = std
	return std


## Material de roba de reserva (si un GLB no portés textura).
static func garment(color: Color) -> Material:
	var key := "garment_%s" % color.to_html(false)
	if _cache.has(key):
		return _cache[key] as Material
	var mat := _pbr_make(key, "fabric019", color, 0.88, 0.80, 2.6, {
		"grime_amount": 0.10, "detail": 0.24, "detail_normal": 0.20, "macro": 0.06,
		"rough_tex_mix": 0.72,
	})
	if mat != null:
		return mat
	var std := StandardMaterial3D.new()
	std.albedo_color = color
	std.roughness = 0.86
	_cache[key] = std
	return std


static func trim(color: Color) -> Material:
	var col := color.darkened(0.42).lerp(Color(0.10, 0.09, 0.075), 0.35)
	return garment(col)


static func material_for_name(mat_name: String, garment_color: Color = Color.WHITE) -> Material:
	match mat_name:
		"CH_UnderwearTop":
			return underwear_top()
		"CH_UnderwearBottom":
			return underwear_bottom()
		"CH_Garment":
			return garment(garment_color)
		"CH_Trim":
			return trim(garment_color)
	return null


static func clear_cache() -> void:
	_cache.clear()
