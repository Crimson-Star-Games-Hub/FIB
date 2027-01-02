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
## Relleu fi de cada família (`gear/gear_detail.py`) i els metres que fa.
const DETAIL_DIR := "res://assets/materials/gear/%s_detail.png"
const DETAIL_METERS := {"leather": 0.30, "metal": 0.40, "rubber": 0.20, "polymer": 0.25}
const STITCH_COLOR := Color(0.40, 0.30, 0.19)
const DEFAULT := "canvas"
## `tex` textura, `size` metres que fa una repetició, `level` la seva mitjana
## lineal, `color` el color propi `clean` quant se'n redueix el desgast i `dye` si el tint de l'objecte hi mana.
## Les teles (`soft`) fan servir el shader de roba; la resta, el d'equipament, amb
## `detail` el relleu fi, `bump` la seva força i `stitch` la distància de la costura a la vora.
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
	"leather": {"tex": "leather037", "size": 0.14, "level": 0.063, "mono": true, "metal": 0.0, "detail": "leather", "bare_metal": 0.0, "color": Color(0.34, 0.205, 0.12), "dye": true, "rough_mul": 0.55, "rough_add": 0.28, "chip": 0.55, "scuff": 0.7, "cavity": 0.65, "bump": 0.75, "stitch": 0.0075, "edge": 0.0026, "bare": Color(0.46, 0.31, 0.19), "bare_rough": 0.82, "crust": Color(0.10, 0.065, 0.045)},
	"leather_dark": {"tex": "leather037", "size": 0.14, "level": 0.063, "mono": true, "metal": 0.0, "detail": "leather", "bare_metal": 0.0, "color": Color(0.115, 0.088, 0.074), "rough_mul": 0.55, "rough_add": 0.26, "chip": 0.45, "scuff": 0.8, "cavity": 0.7, "bump": 0.9, "stitch": 0.0055, "edge": 0.0022, "bare": Color(0.27, 0.19, 0.135), "bare_rough": 0.80, "crust": Color(0.15, 0.12, 0.09)},
	"leather_navy": {"tex": "leather037", "size": 0.14, "level": 0.063, "mono": true, "metal": 0.0, "detail": "leather", "bare_metal": 0.0, "color": Color(0.070, 0.112, 0.205), "dye": true, "rough_mul": 0.45, "rough_add": 0.24, "chip": 0.40, "scuff": 0.6, "cavity": 0.38, "bump": 0.42, "stitch": 0.0070, "edge": 0.0024, "thread": Color(0.10, 0.12, 0.17), "bare": Color(0.20, 0.235, 0.29), "bare_rough": 0.70, "crust": Color(0.075, 0.07, 0.07), "crusty": 0.5},
	"cordura": {"tex": "fabric030", "size": 0.085, "level": 0.113, "metal": 0.0, "color": Color(0.27, 0.265, 0.19), "dye": true, "relief": 1.5, "rough_add": 0.10, "chip": 0.35, "scuff": 0.5, "stitch": 0.0060, "edge": 0.0020, "thread": Color(0.16, 0.155, 0.11), "bare": Color(0.44, 0.42, 0.33), "bare_metal": 0.0, "bare_rough": 0.95, "crust": Color(0.24, 0.20, 0.14), "crusty": 0.6},
	"padding": {"tex": "fabric030", "size": 0.10, "level": 0.113, "metal": 0.0, "color": Color(0.060, 0.060, 0.062), "relief": 1.3, "rough_add": 0.10, "chip": 0.25, "scuff": 0.4, "stitch": 0.0080, "edge": 0.0020, "thread": Color(0.13, 0.13, 0.13), "bare": Color(0.20, 0.20, 0.195), "bare_metal": 0.0, "bare_rough": 0.95, "crust": Color(0.17, 0.145, 0.115), "crusty": 0.6},
	"steel": {"tex": "metal009", "size": 0.45, "color": Color(0.52, 0.505, 0.48), "detail": "metal", "bump": 0.7, "scuff": 0.55, "chip": 0.55, "rough_add": 0.22, "edge": 0.0030, "bare": Color(0.62, 0.60, 0.57), "bare_rough": 0.36, "crust": Color(0.20, 0.105, 0.055)},
	"rust": {"tex": "rust009", "size": 0.38, "color": Color(0.62, 0.50, 0.44), "detail": "metal", "bump": 0.8, "scuff": 0.5, "cavity": 0.9, "chip": 0.45, "edge": 0.0026, "bare": Color(0.40, 0.37, 0.34), "bare_rough": 0.45, "crust": Color(0.12, 0.062, 0.036)},
	"corrugated": {"tex": "metal053c", "size": 0.45, "color": Color(0.58, 0.57, 0.55), "detail": "metal", "bump": 0.5, "chip": 0.4, "rough_add": 0.10},
	"painted": {"tex": "plaster003", "size": 0.50, "color": Color(0.215, 0.225, 0.135), "dye": true, "metal": 0.0, "relief": 0.2, "detail": "metal", "bump": 0.55, "scuff": 1.0, "chip": 0.95, "rough_mul": 0.4, "rough_add": 0.34, "edge": 0.0040, "bare": Color(0.30, 0.27, 0.245), "bare_rough": 0.45, "crust": Color(0.17, 0.095, 0.055)},
	"car_paint": {"tex": "plaster003", "size": 0.50, "color": Color(0.40, 0.165, 0.055), "metal": 0.0, "relief": 0.2, "detail": "metal", "bump": 0.7, "scuff": 1.0, "chip": 1.0, "rough_mul": 0.4, "rough_add": 0.22, "edge": 0.0055, "bare": Color(0.26, 0.20, 0.165), "bare_rough": 0.5, "crust": Color(0.15, 0.075, 0.042), "crusty": 1.3},
	"brass": {"tex": "brass048a", "size": 0.40, "color": Color(0.66, 0.50, 0.27), "detail": "metal", "bump": 0.16, "scuff": 0.35, "chip": 0.55, "rough_add": 0.26, "edge": 0.0028, "bare": Color(0.93, 0.73, 0.40), "bare_rough": 0.27, "crust": Color(0.20, 0.15, 0.075), "crusty": 0.7},
	"enamel": {"tex": "leather027", "size": 0.50, "color": Color(1.5, 1.45, 1.4), "metal": 0.0, "detail": "polymer", "bump": 0.2, "scuff": 0.5, "chip": 0.35, "rough_mul": 0.5, "rough_add": 0.08, "edge": 0.0030, "bare": Color(0.80, 0.62, 0.34)},
	"polymer": {"tex": "rubber004", "size": 0.12, "color": Color(0.62, 0.62, 0.60), "metal": 0.0, "relief": 0.10, "detail": "polymer", "bump": 0.16, "scuff": 1.0, "chip": 0.5, "rough_mul": 0.55, "rough_add": 0.14, "edge": 0.0032, "bare": Color(0.21, 0.21, 0.205), "bare_metal": 0.0, "bare_rough": 0.72, "crust": Color(0.20, 0.17, 0.13), "crusty": 0.55},
	"hard_hat": {"tex": "rubber004", "size": 0.45, "level": 0.027, "mono": true, "amount": 0.25, "cavity": 0.15, "color": Color(0.84, 0.56, 0.05), "dye": true, "metal": 0.0, "relief": 0.05, "detail": "polymer", "bump": 0.07, "scuff": 0.8, "rough_mul": 0.4, "rough_add": 0.14, "chip": 0.35, "edge": 0.0030, "bare": Color(0.80, 0.60, 0.30), "bare_metal": 0.0, "bare_rough": 0.75, "crust": Color(0.19, 0.14, 0.085), "crusty": 0.4},
	"rubber": {"tex": "rubber004", "size": 0.16, "color": Color(0.82, 0.79, 0.75), "metal": 0.0, "detail": "rubber", "bump": 1.0, "scuff": 0.9, "cavity": 0.9, "chip": 0.5, "rough_add": 0.10, "edge": 0.0022, "bare": Color(0.155, 0.15, 0.142), "bare_metal": 0.0, "bare_rough": 0.92, "crust": Color(0.25, 0.205, 0.15), "crusty": 0.75},
	"rubber_smooth": {"tex": "rubber004", "size": 0.10, "color": Color(0.85, 0.82, 0.76), "metal": 0.0, "detail": "rubber", "bump": 0.14, "relief": 0.4, "scuff": 0.6, "chip": 0.35, "rough_mul": 0.75, "rough_add": 0.16, "bare": Color(0.15, 0.145, 0.14), "bare_metal": 0.0, "bare_rough": 0.75, "crust": Color(0.20, 0.17, 0.13), "crusty": 0.6},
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
		# Cuirs i lones prenen el tint tal qual; als altres multiplica el color de la textura.
		var color := spec["color"] as Color
		_hard(mat, spec, color if not dyed else (tint if spec.has("level") else color * tint))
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


static func _hard(mat: ShaderMaterial, spec: Dictionary, color: Color) -> void:
	mat.shader = load(GEAR_SHADER) as Shader
	mat.set_shader_parameter("tint", color)
	mat.set_shader_parameter("orm_tex", _map(spec, "orm"))
	mat.set_shader_parameter("mono", spec.get("mono", spec.has("level")))
	mat.set_shader_parameter("texture_level", float(spec.get("level", 1.0)))
	mat.set_shader_parameter("texture_amount", float(spec.get("amount", 1.0)))
	var detail := String(spec.get("detail", "leather"))
	mat.set_shader_parameter("detail_tex", load(DETAIL_DIR % detail) as Texture2D)
	mat.set_shader_parameter("detail_scale", 1.0 / float(DETAIL_METERS[detail]))
	# Sense família pròpia (lones) només se n'aprofiten les fregades.
	mat.set_shader_parameter("detail_strength", float(spec.get("bump", 0.0)))
	mat.set_shader_parameter("cavity", float(spec.get("cavity", 0.55 if spec.has("detail") else 0.0)))
	mat.set_shader_parameter("scuff", float(spec.get("scuff", 0.5)))
	mat.set_shader_parameter("stitch_inset", float(spec.get("stitch", 0.0)))
	mat.set_shader_parameter("stitch_color", spec.get("thread", STITCH_COLOR))
	mat.set_shader_parameter("edge_width", float(spec.get("edge", 0.003)))
	mat.set_shader_parameter("metal", float(spec.get("metal", 1.0)))
	mat.set_shader_parameter("chip", float(spec["chip"]))
	mat.set_shader_parameter("rough_mul", float(spec.get("rough_mul", 1.0)))
	mat.set_shader_parameter("rough_add", float(spec.get("rough_add", 0.0)))
	mat.set_shader_parameter("bare_metal", float(spec.get("bare_metal", 1.0)))
	mat.set_shader_parameter("bare_rough", float(spec.get("bare_rough", 0.42)))
	mat.set_shader_parameter("crust_amount", float(spec.get("crusty", 1.0)))
	mat.set_shader_parameter("plain", spec.get("plain", false))
	if spec.has("bare"):
		mat.set_shader_parameter("bare_color", spec["bare"])
	if spec.has("crust"):
		mat.set_shader_parameter("crust_color", spec["crust"])
