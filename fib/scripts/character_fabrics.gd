class_name CharacterFabrics
extends RefCounted
## Teixits, cuirs i metalls repetits de les peces fetes sense textura pròpia
## (`characters_source/gear` i `cloth/new_garments.py`): cada primitiva del GLB
## porta un material `FAB_<nom>` i aquí es canvia pel de debò. Tots surten de
## `assets/materials/ambientcg`, i les peces iguals comparteixen material.

const PREFIX := "FAB_"
const DIR := "res://assets/materials/ambientcg"
const CLOTH_SHADER := "res://shaders/character_cloth.gdshader"
const GEAR_SHADER := "res://shaders/character_gear.gdshader"
const GRIME_METERS := 0.75
const DEFAULT := "canvas"
## `tex` textura, `size` metres que fa una repetició, `level` la seva mitjana
## lineal, `color` el color propi `clean` quant se'n redueix el desgast i `dye` si el tint de l'objecte hi mana.
## Teles i cuirs (`soft`) fan servir el shader de roba; la resta, el d'equipament.
const TABLE := {
	"canvas": {"soft": true, "tex": "fabric030", "size": 0.16, "level": 0.113, "color": Color(0.36, 0.35, 0.27), "dye": true, "rough": 0.92, "sheen": 0.05},
	"cotton": {"soft": true, "tex": "fabric030", "size": 0.09, "level": 0.113, "color": Color(0.55, 0.50, 0.44), "dye": true, "rough": 0.90, "sheen": 0.10},
	"denim": {"soft": true, "tex": "fabric030", "size": 0.07, "level": 0.113, "color": Color(0.25, 0.31, 0.40), "dye": true, "rough": 0.90, "sheen": 0.08},
	"wool": {"soft": true, "tex": "fabric030", "size": 0.20, "level": 0.113, "color": Color(0.30, 0.27, 0.24), "dye": true, "rough": 0.96, "sheen": 0.22},
	"knit": {"soft": true, "tex": "fabric019", "size": 0.22, "level": 0.885, "color": Color(0.34, 0.28, 0.25), "dye": true, "rough": 0.96, "sheen": 0.22, "relief": 1.3},
	"felt": {"soft": true, "tex": "fabric019", "size": 0.06, "level": 0.885, "color": Color(0.20, 0.19, 0.18), "dye": true, "rough": 0.97, "sheen": 0.18, "relief": 0.25},
	"straw": {"soft": true, "tex": "fabric030", "size": 0.34, "level": 0.113, "color": Color(0.62, 0.50, 0.30), "dye": true, "rough": 0.85, "sheen": 0.0, "relief": 1.6},
	"webbing": {"soft": true, "tex": "fabric030", "size": 0.05, "level": 0.113, "color": Color(0.22, 0.215, 0.18), "rough": 0.90, "sheen": 0.04},
	"ribbon": {"soft": true, "tex": "fabric030", "size": 0.05, "level": 0.113, "color": Color(0.10, 0.09, 0.085), "rough": 0.70, "sheen": 0.05},
	"oilskin": {"soft": true, "tex": "leather037", "size": 0.30, "level": 0.05, "mono": true, "color": Color(0.35, 0.34, 0.25), "dye": true, "rough": 0.95, "sheen": 0.02, "relief": 0.4},
	"leather": {"soft": true, "tex": "leather037", "size": 0.14, "level": 0.063, "mono": true, "color": Color(0.33, 0.20, 0.13), "dye": true, "rough": 0.70, "sheen": 0.0, "coat": 0.05, "relief": 0.9},
	"leather_dark": {"soft": true, "tex": "leather037", "size": 0.12, "level": 0.063, "mono": true, "color": Color(0.125, 0.095, 0.08), "rough": 0.68, "sheen": 0.0, "coat": 0.05, "relief": 0.9},
	"steel": {"tex": "metal009", "size": 0.45, "color": Color(0.80, 0.78, 0.75), "chip": 0.35, "rough_add": 0.02},
	"rust": {"tex": "rust009", "size": 0.55, "color": Color(0.70, 0.66, 0.64), "chip": 0.75},
	"corrugated": {"tex": "metal053c", "size": 0.60, "color": Color(0.80, 0.80, 0.80), "chip": 0.4},
	"painted": {"tex": "metal046a", "size": 0.40, "color": Color(0.62, 0.64, 0.40), "metal": 0.0, "chip": 0.9, "rough_mul": 1.2, "rough_add": 0.30},
	"brass": {"tex": "brass048a", "size": 0.40, "color": Color(0.72, 0.60, 0.42), "chip": 0.55, "rough_add": 0.20, "bare": Color(0.98, 0.80, 0.46), "crust": Color(0.13, 0.115, 0.07)},
	"enamel": {"tex": "leather027", "size": 0.50, "color": Color(2.2, 2.1, 2.0), "chip": 0.7, "rough_mul": 0.5, "rough_add": 0.04, "bare": Color(0.92, 0.74, 0.42)},
	"polymer": {"tex": "rubber004", "size": 0.12, "color": Color(1.25, 1.25, 1.10), "dye": true, "chip": 0.5, "bare": Color(0.20, 0.20, 0.20), "bare_metal": 0.0, "crust": Color(0.20, 0.17, 0.13)},
	"hard_hat": {"tex": "plaster003", "size": 0.60, "color": Color(0.95, 0.58, 0.10), "dye": true, "metal": 0.0, "relief": 0.05, "rough_mul": 0.5, "chip": 0.6, "bare": Color(0.62, 0.52, 0.36), "bare_metal": 0.0, "crust": Color(0.19, 0.15, 0.10)},
	"rubber": {"tex": "rubber004", "size": 0.16, "color": Color(1.5, 1.4, 1.2), "chip": 0.55, "rough_add": 0.26, "bare": Color(0.17, 0.165, 0.16), "bare_metal": 0.0, "crust": Color(0.25, 0.21, 0.16)},
	"rubber_smooth": {"tex": "rubber004", "size": 0.10, "color": Color(1.7, 1.6, 1.35), "chip": 0.35, "rough_add": 0.02, "bare": Color(0.17, 0.165, 0.16), "bare_metal": 0.0, "crust": Color(0.20, 0.17, 0.13)},
	"glass": {"tex": "leather027", "size": 1.0, "color": Color(0.05, 0.07, 0.065), "chip": 0.0, "relief": 0.0, "plain": true, "rough_mul": 0.12, "rough_add": 0.02, "clean": 0.12},
}

static var _cache: Dictionary = {}


static func is_fabric(source: Material) -> bool:
	return source != null and source.resource_name.begins_with(PREFIX)


## Material de la primitiva `source`. Amb `tint` blanc, cada part és del seu color.
static func for_source(source: Material, tint: Color, wear: float) -> ShaderMaterial:
	return material(source.resource_name.trim_prefix(PREFIX), tint, wear)


static func material(fabric: String, tint: Color = Color.WHITE, wear: float = 0.55) -> ShaderMaterial:
	if not TABLE.has(fabric):
		push_warning("CharacterFabrics: no hi ha cap teixit «%s»" % fabric)
		fabric = DEFAULT
	var spec: Dictionary = TABLE[fabric]
	var dyed: bool = spec.get("dye", false) and not tint.is_equal_approx(Color.WHITE)
	var key := "%s|%s|%.2f" % [fabric, tint.to_html() if dyed else "", wear]
	if _cache.has(key):
		return _cache[key]
	var mat := ShaderMaterial.new()
	mat.resource_name = "CH_" + fabric
	mat.set_shader_parameter("albedo_tex", _map(spec, "color"))
	mat.set_shader_parameter("normal_tex", _map(spec, "normal"))
	mat.set_shader_parameter("grime_tex", MaterialFactory.grime_noise())
	mat.set_shader_parameter("texture_scale", 1.0 / float(spec["size"]))
	mat.set_shader_parameter("grime_scale", 1.0 / GRIME_METERS)
	mat.set_shader_parameter("normal_strength", float(spec.get("relief", 0.8)))
	mat.set_shader_parameter("wear", wear * float(spec.get("clean", 1.0)))
	if spec.get("soft", false):
		_soft(mat, spec, tint if dyed else spec["color"] as Color, wear)
	else:
		_hard(mat, spec, tint if dyed else Color.WHITE)
	_cache[key] = mat
	return mat


static func _map(spec: Dictionary, map: String) -> Texture2D:
	return load("%s/%s/%s_%s.jpg" % [DIR, spec["tex"], spec["tex"], map]) as Texture2D


static func _soft(mat: ShaderMaterial, spec: Dictionary, color: Color, wear: float) -> void:
	mat.shader = load(CLOTH_SHADER) as Shader
	mat.set_shader_parameter("tint", color)
	mat.set_shader_parameter("texture_level", float(spec["level"]))
	mat.set_shader_parameter("mono", spec.get("mono", false))
	# El teixit ja és a la textura: no se n'hi posa un altre a sobre.
	mat.set_shader_parameter("weave_strength", 0.0)
	mat.set_shader_parameter("baked", true)
	mat.set_shader_parameter("roughness", float(spec["rough"]))
	mat.set_shader_parameter("sheen", float(spec["sheen"]))
	mat.set_shader_parameter("coat", float(spec.get("coat", 0.0)))
	mat.set_shader_parameter("specular", 0.40 if spec.has("coat") else 0.22)
	mat.set_shader_parameter("dirt", wear)


static func _hard(mat: ShaderMaterial, spec: Dictionary, dye: Color) -> void:
	mat.shader = load(GEAR_SHADER) as Shader
	mat.set_shader_parameter("tint", (spec["color"] as Color) * dye)
	mat.set_shader_parameter("orm_tex", _map(spec, "orm"))
	mat.set_shader_parameter("metal", float(spec.get("metal", 1.0)))
	mat.set_shader_parameter("chip", float(spec["chip"]))
	mat.set_shader_parameter("rough_mul", float(spec.get("rough_mul", 1.0)))
	mat.set_shader_parameter("rough_add", float(spec.get("rough_add", 0.0)))
	mat.set_shader_parameter("bare_metal", float(spec.get("bare_metal", 1.0)))
	mat.set_shader_parameter("plain", spec.get("plain", false))
	if spec.has("bare"):
		mat.set_shader_parameter("bare_color", spec["bare"])
	if spec.has("crust"):
		mat.set_shader_parameter("crust_color", spec["crust"])
