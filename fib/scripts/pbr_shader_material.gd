class_name PbrShaderMaterial
extends RefCounted
## Constructor únic dels `ShaderMaterial` amb `shaders/hero_pbr.gdshader` per a
## totes les biblioteques de materials del joc (Hero, Brutalist, Raso,
## Catacumbes i Factory).
##
## Carrega albedo, normal i ORM (R=AO, G=rugositat, B=metall) de la carpeta del
## set dins `assets/materials/ambientcg/` i hi aplica els paràmetres del
## diccionari `def`: els clàssics (tint, uv_scale, roughness, metallic,
## edge_*, grime_*, variation, clearcoat...) i els de la Fase B (streak,
## low_damp, rust, detail, detail_normal, macro, orm_ao...). Si el set no té
## ORM, cau al camí llegat roughness/metalness.

const SHADER_PATH := "res://shaders/hero_pbr.gdshader"
## Variant barata per a la qualitat Baix (mateix cos, menys mostres).
const SIMPLE_SHADER_PATH := "res://shaders/hero_pbr_simple.gdshader"
const CALIBRATION := preload("res://scripts/texture_calibration.gd")
const TEX_ROOT := "res://assets/materials/ambientcg/"

## Materials tous (tela, cuir, paper...) on les escorrenties i el rovell no
## tindrien sentit; reben valors de desgast més baixos per defecte.
const SOFT_KEYWORDS: Array[String] = [
	"fabric", "linen", "leather", "curtain", "mattress", "carpet", "paper",
	"cardboard", "blood", "bone", "sand", "gravel", "leaf", "grass",
	"needles", "rope", "tarp", "canvas", "dye", "cloth", "wax", "slime",
	"mold", "moss", "mattress",
]

static var _shader: Shader
static var _simple := false
## Materials vius, per canviar-los de shader quan canvia la qualitat.
static var _made: Array[WeakRef] = []
static var _tex_cache: Dictionary = {}


## Carrega una textura del set. `slot` pot ser `color`, `normal`, `orm` o els
## llegats `roughness`, `metalness`, `ao` (que només existeixen als 7 sets
## antics).
static func load_tex(folder: String, slot: String) -> Texture2D:
	var path := TEX_ROOT + folder + "/" + folder + "_" + slot + ".jpg"
	if _tex_cache.has(path):
		return _tex_cache[path]
	if not ResourceLoader.exists(path):
		return null
	var tex := load(path) as Texture2D
	if tex != null:
		_tex_cache[path] = tex
	return tex


## Passa tots els materials (fets i per fer) a la variant completa o a la barata.
static func set_simple(value: bool) -> void:
	if value == _simple:
		return
	_simple = value
	_shader = load(SIMPLE_SHADER_PATH if _simple else SHADER_PATH) as Shader
	var alive: Array[WeakRef] = []
	for ref in _made:
		var mat := ref.get_ref() as ShaderMaterial
		if mat != null:
			mat.shader = _shader
			alive.append(ref)
	_made = alive


static func _is_soft(mat_name: String) -> bool:
	var lower := mat_name.to_lower()
	for kw in SOFT_KEYWORDS:
		if lower.contains(kw):
			return true
	return false


## Segona capa guix-maó. `layer` és el set de la capa; `layer_amount`, la part
## de paret que cobreix. Un set de maó queda enfonsat sota el guix.
static func _apply_layer(mat: ShaderMaterial, layer: String, def: Dictionary) -> void:
	if layer.is_empty():
		return
	mat.set_shader_parameter("layer_albedo", load_tex(layer, "color"))
	mat.set_shader_parameter("layer_normal", load_tex(layer, "normal"))
	mat.set_shader_parameter("layer_tint", def.get("layer_tint", Color.WHITE))
	mat.set_shader_parameter("layer_scale", float(def.get("layer_scale", 0.5)))
	mat.set_shader_parameter("layer_amount", float(def.get("layer_amount", 0.25)))
	mat.set_shader_parameter("layer_raise", -1.0 if layer.begins_with("bricks") else 1.0)


## Còpia d'un material fet aquí amb altres paràmetres; també canvia de qualitat.
static func variant(source: ShaderMaterial, params: Dictionary) -> ShaderMaterial:
	var mat := source.duplicate() as ShaderMaterial
	for key: String in params:
		mat.set_shader_parameter(key, params[key])
	_made.append(weakref(mat))
	return mat


## Crea el material PBR per a `mat_name` segons la definició `def`.
## Retorna null si falten l'albedo, la normal o l'ORM/rugositat.
static func make(mat_name: String, def: Dictionary) -> ShaderMaterial:
	if def.is_empty():
		return null
	if _shader == null:
		_shader = load(SIMPLE_SHADER_PATH if _simple else SHADER_PATH) as Shader
	if _shader == null:
		return null
	var folder := String(def.get("folder", "plaster001"))
	var albedo := load_tex(folder, "color")
	var normal := load_tex(folder, "normal")
	var orm := load_tex(folder, "orm")
	var rough: Texture2D = null
	if orm == null:
		rough = load_tex(folder, "roughness")
	if albedo == null or normal == null or (orm == null and rough == null):
		push_warning("PbrShaderMaterial: falten textures per a %s (%s)" % [mat_name, folder])
		return null

	var mat := ShaderMaterial.new()
	mat.resource_name = mat_name
	mat.shader = _shader
	_made.append(weakref(mat))
	WoodGrain.mark(mat, folder)
	mat.set_shader_parameter("albedo_tex", albedo)
	mat.set_shader_parameter("normal_tex", normal)
	mat.set_shader_parameter("tint",
		CALIBRATION.tint_for(folder, def.get("tint", Color.WHITE)))
	mat.set_shader_parameter("uv_scale", float(def.get("uv_scale", 0.5)))
	mat.set_shader_parameter("rough_base", float(def.get("roughness", 0.6)))
	mat.set_shader_parameter("rough_tex_mix", float(def.get("rough_tex_mix", 0.75)))
	mat.set_shader_parameter("rough_gain", CALIBRATION.roughness_gain(folder,
		float(def.get("roughness", 0.6))) if CALIBRATION.MEAN_COLOR.has(folder) else 1.0)
	var painted := CALIBRATION.is_painted_metal(mat_name, float(def.get("metallic", 0.0)))
	mat.set_shader_parameter("painted", painted)
	if CALIBRATION.PEELING.has(folder):
		mat.set_shader_parameter("peeling", CALIBRATION.RUST_ON_PAINT if painted
			else CALIBRATION.RUST_ON_IRON)
	mat.set_shader_parameter("metallic_base", float(def.get("metallic", 0.0)))
	mat.set_shader_parameter("normal_strength", float(def.get("normal", 1.0)) * CALIBRATION.normal_gain(folder))
	mat.set_shader_parameter("edge_strength", float(def.get("edge_strength", 0.85)))
	mat.set_shader_parameter("edge_color", def.get("edge_color", Color(0.8, 0.65, 0.35)))
	mat.set_shader_parameter("edge_metallic", float(def.get("edge_metallic", 0.0)))
	mat.set_shader_parameter("edge_roughness", float(def.get("edge_roughness", 0.25)))
	mat.set_shader_parameter("grime_color", def.get("grime_color", Color(0.05, 0.045, 0.035)))
	mat.set_shader_parameter("grime_amount", float(def.get("grime_amount", 0.55)))
	mat.set_shader_parameter("variation_amount", float(def.get("variation", 0.16)))
	mat.set_shader_parameter("clearcoat_strength", float(def.get("clearcoat", 0.0)))
	mat.set_shader_parameter("clearcoat_roughness_v", float(def.get("clearcoat_roughness", 0.15)))

	if orm != null:
		mat.set_shader_parameter("orm_tex", orm)
		mat.set_shader_parameter("use_orm", true)
		# Compatibilitat: el paràmetre antic `rough_tex` no queda buit.
		mat.set_shader_parameter("rough_tex", orm)
		mat.set_shader_parameter("use_metal_tex", false)
	else:
		mat.set_shader_parameter("rough_tex", rough)
		mat.set_shader_parameter("use_orm", false)
		var use_metal := bool(def.get("use_metal_tex", false))
		mat.set_shader_parameter("use_metal_tex", use_metal)
		if use_metal:
			var metal := load_tex(folder, "metalness")
			if metal != null:
				mat.set_shader_parameter("metal_tex", metal)

	# Paràmetres de la Fase B (desgast físic, detall i macro-variació).
	var soft := _is_soft(mat_name)
	var metallic := float(def.get("metallic", 0.0))
	var streak_default := 0.22 if soft else 0.5
	var damp_default := 0.08 if soft else 0.3
	var rust_default := 0.0 if soft else (0.5 if metallic > 0.3 else 0.0)
	mat.set_shader_parameter("streak_strength", float(def.get("streak", streak_default)))
	mat.set_shader_parameter("streak_color", def.get("streak_color", Color(0.055, 0.05, 0.04)))
	mat.set_shader_parameter("low_damp", float(def.get("low_damp", damp_default)))
	mat.set_shader_parameter("low_damp_height", float(def.get("low_damp_height", 0.85)))
	mat.set_shader_parameter("rust_strength", float(def.get("rust", rust_default)))
	mat.set_shader_parameter("rust_color", def.get("rust_color", Color(0.24, 0.10, 0.04)))
	mat.set_shader_parameter("detail_scale", float(def.get("detail_scale", 4.3)))
	mat.set_shader_parameter("detail_mix", float(def.get("detail", 0.32)))
	mat.set_shader_parameter("detail_normal", float(def.get("detail_normal", 0.38)))
	mat.set_shader_parameter("macro_variation", float(def.get("macro", 0.16)))
	mat.set_shader_parameter("macro_scale", float(def.get("macro_scale", 0.23)))
	mat.set_shader_parameter("streak_noise", bool(def.get("streak_noise", false)))
	_apply_layer(mat, String(def.get("layer", "")), def)
	mat.set_shader_parameter("orm_ao", float(def.get("orm_ao", 0.8)))
	mat.set_shader_parameter("instance_variation", float(def.get("instance_variation", 1.0)))
	SurfaceLift.apply_named(mat, mat_name)
	return mat
