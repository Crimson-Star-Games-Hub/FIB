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
const HAIR_TONES: Array[Color] = [
	Color(1.00, 0.95, 0.88), Color(0.62, 0.56, 0.50), Color(0.42, 0.40, 0.38),
	Color(1.18, 1.06, 0.86), Color(0.95, 0.72, 0.52), Color(0.74, 0.73, 0.72),
]
const SKIN_DIR := "res://assets/models/characters/skins"
## Edat a partir de la qual la pell fa servir les variants envellides (`_old`).
const AGED_FROM := 2
## Claus de les textures de cicatriu (`skins/{male,female}/scar_<clau>.png`).
const SCAR_TEXTURE_KEYS: Array[String] = ["", "cheek", "brow", "chin"]
const SKIN_SHADER := "res://shaders/character_skin.gdshader"
const HAIR_SHADER := "res://shaders/character_hair.gdshader"
const HAIR_NORMAL_DIR := "res://assets/models/characters/skins/hair"
## Fitxer de textura original (a opt_textures) de cada rol de cabell/barba/celles.
const HAIR_TEXTURE_FILES := {
	"HairShort": "hair_short", "HairShortAlt": "hair_short_alt",
	"HairMilitary": "hair_military", "HairAfro": "hair_afro",
	"HairLong": "hair_long", "HairBob": "hair_bob",
	"HairBobSilver": "hair_bob_silver", "HairPonytail": "hair_ponytail",
	"HairBraid": "hair_braid", "HairSwept": "hair_swept",
	"HairCrest": "hair_crest", "HairUndercut": "hair_undercut",
	"HairUpdo": "hair_updo", "HairWavyBob": "hair_wavy_bob",
	"HairBangsBob": "hair_bangs_bob", "HairBraidBun": "hair_braid_bun",
	"HairHazel": "hair_hazel",
	"BeardScruffy": "beard_scruffy", "BeardFull": "beard_full", "Eyebrows": "eyebrows",
}
## Lluminositat mitjana de cada textura de cabell/barba/celles (per normalitzar
## el tint i poder fer cabells blancs fins i tot sobre textures fosques).
const HAIR_SOURCE_LUMA := {
	"HairShort": 0.14, "HairShortAlt": 0.24, "HairMilitary": 0.11,
	"HairAfro": 0.03, "HairLong": 0.14, "HairBob": 0.13,
	"HairBobSilver": 0.59, "HairPonytail": 0.22, "HairBraid": 0.09,
	"HairSwept": 0.46, "HairCrest": 0.17, "HairUndercut": 0.44,
	"HairUpdo": 0.46, "HairWavyBob": 0.11, "HairBangsBob": 0.53,
	"HairBraidBun": 0.73, "HairHazel": 0.45,
	"BeardScruffy": 0.37, "BeardFull": 0.49, "Eyebrows": 0.035,
}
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
## arrugues i taques d'edat). `scar`: 0 cap, 1 galta, 2 cella, 3 barbeta: les
## cicatrius es pinten amb un shader que barreja la textura de la pell amb la
## capa transparent de la cicatriu (la pell sense cicatriu continua sent
## `StandardMaterial3D`).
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
	if scar_idx > 0:
		var scar_mat := _scarred_skin_material(key, albedo, nrm, folder, scar_idx)
		if scar_mat != null:
			_cache[key] = scar_mat
			return scar_mat
	var mat := StandardMaterial3D.new()
	mat.resource_name = "CH_Skin_%s_%d%s" % [prefix, idx, suffix]
	mat.albedo_texture = albedo
	mat.albedo_color = Color.WHITE
	mat.roughness = 0.56
	mat.metallic = 0.0
	mat.metallic_specular = 0.42
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if nrm != null:
		mat.normal_enabled = true
		mat.normal_texture = nrm
		mat.normal_scale = 0.55
	# La pell fa servir el mapa de normals real; no activem SSS perquè els
	# SubViewport amb fons transparent (CharacterPreview) no el suporten.
	if mat.get("subsurf_scatter_enabled") != null:
		mat.set("subsurf_scatter_enabled", false)
	_cache[key] = mat
	return mat


static func _scarred_skin_material(key: String, albedo: Texture2D, nrm: Texture2D,
		folder: String, scar_idx: int) -> ShaderMaterial:
	if not ResourceLoader.exists(SKIN_SHADER):
		return null
	var scar_key := SCAR_TEXTURE_KEYS[scar_idx]
	var scar_tex := _load_tex("%s/%s/scar_%s.png" % [SKIN_DIR, folder, scar_key])
	if scar_tex == null:
		return null
	var shader := load(SKIN_SHADER) as Shader
	if shader == null:
		return null
	var mat := ShaderMaterial.new()
	mat.resource_name = "CH_SkinScar_%s_%s" % [folder, scar_key]
	mat.shader = shader
	mat.set_shader_parameter("albedo_tex", albedo)
	if nrm != null:
		mat.set_shader_parameter("normal_tex", nrm)
		mat.set_shader_parameter("normal_strength", 0.55)
	mat.set_shader_parameter("scar_tex", scar_tex)
	var scar_nrm := _load_tex("%s/%s/scar_%s_n.png" % [SKIN_DIR, folder, scar_key])
	if scar_nrm != null:
		mat.set_shader_parameter("scar_normal_tex", scar_nrm)
	mat.set_shader_parameter("roughness", 0.56)
	mat.set_shader_parameter("metallic_specular", 0.42)
	mat.set_shader_parameter("scar_tint", Color.WHITE)
	_cache[key] = mat
	return mat


## Tint de cabell (multiplicatiu sobre la textura del GLB).
static func hair_tint(tone: int) -> Color:
	return HAIR_TONES[_wrap(tone, HAIR_TONES.size())]


static func _load_source_tex(source: Material) -> Material:
	return source


## Deriva un material del GLB (textures incrustades) i l'adapta al seu paper.
## `age` i `scar` només afecten la pell; `beard_tone` permet pintar la barba
## d'un color diferent del cabell (per defecte, el mateix to).
static func base_material_for_role(role: String, source: Material, skin_tone: int, hair_tone: int,
		gender: StringName = &"home", age: int = 0, beard_tone: int = -1, scar: int = 0) -> Material:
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
	var key := "base|%s|%s|%d|%s" % [role, "f" if female else "m", tone_idx, str(source.get_instance_id())]
	if _cache.has(key):
		return _cache[key] as Material
	if source is StandardMaterial3D:
		var src := source as StandardMaterial3D
		var bm := src.duplicate() as StandardMaterial3D
		bm.resource_name = "CH_" + role
		bm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if role == "Eyes":
			bm.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
			bm.cull_mode = BaseMaterial3D.CULL_BACK
			bm.roughness = 0.06
			bm.metallic = 0.0
			bm.metallic_specular = 0.65
			bm.clearcoat_enabled = true
			bm.clearcoat = 0.65
			bm.clearcoat_roughness = 0.04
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
			bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			bm.alpha_scissor_threshold = 0.30 if is_eyebrow else 0.22
			bm.cull_mode = BaseMaterial3D.CULL_DISABLED
			bm.roughness = 0.82
			bm.metallic = 0.0
			bm.albedo_color = hair_tint(tone_idx) if is_eyebrow else Color(0.72, 0.72, 0.72)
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
	mat.set_shader_parameter("hair_tone", tone)
	mat.set_shader_parameter("source_luma", float(HAIR_SOURCE_LUMA.get(role, 0.20)))
	mat.set_shader_parameter("alpha_threshold", 0.30 if is_eyebrow else (0.16 if is_beard else 0.06))
	mat.set_shader_parameter("roughness", 0.82 if (is_beard or is_eyebrow) else 0.54)
	mat.set_shader_parameter("specular_amount", 0.18 if is_beard else (0.20 if is_eyebrow else 0.32))
	var texture_file := String(HAIR_TEXTURE_FILES.get(role, ""))
	if not texture_file.is_empty():
		var normal_path := "%s/%s_n.png" % [HAIR_NORMAL_DIR, texture_file]
		var normal_tex := _load_tex(normal_path)
		if normal_tex != null:
			mat.set_shader_parameter("normal_tex", normal_tex)
			mat.set_shader_parameter("use_normal", true)
			mat.set_shader_parameter("normal_strength", 1.25 if (is_beard or is_eyebrow) else 1.75)
	return mat


## Clona el material de roba del GLB i hi multiplica el tint de l'objecte.
## `finish`: &"cloth" (teixit mat) o &"leather" (cuir més brillant).
static func tint_garment(source: Material, color: Color, finish: StringName = &"cloth") -> Material:
	if source is StandardMaterial3D:
		var bm := (source as StandardMaterial3D).duplicate() as StandardMaterial3D
		bm.albedo_color = color
		bm.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
		bm.cull_mode = BaseMaterial3D.CULL_DISABLED
		bm.metallic = 0.0
		bm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if finish == &"leather":
			bm.roughness = 0.56
			bm.metallic_specular = 0.42
			bm.clearcoat_enabled = true
			bm.clearcoat = 0.18
			bm.clearcoat_roughness = 0.35
			bm.rim_enabled = true
			bm.rim = 0.24
			bm.rim_tint = 0.55
		else:
			bm.roughness = 0.84
			bm.metallic_specular = 0.22
			bm.clearcoat_enabled = false
			bm.rim_enabled = true
			bm.rim = 0.12
			bm.rim_tint = 0.45
		if bm.normal_texture != null:
			bm.normal_enabled = true
			bm.normal_scale = 1.00 if finish == &"leather" else 1.06
		return bm
	return garment(color)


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
