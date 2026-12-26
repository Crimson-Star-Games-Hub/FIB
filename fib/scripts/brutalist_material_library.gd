class_name BrutalistMaterialLibrary
extends RefCounted
## Materials PBR dels kits Brutalista/Racionalista del clavegueram i del búnker.
## Reutilitza el shader `hero_pbr.gdshader` (desgast d'arestes, brutícia i
## variació per color de vèrtex) i les textures CC0 d'AmbientCG que ja fa
## servir l'Hospital. Si un material no és aquí, delega a `HeroMaterialLibrary`
## perquè els noms compartits (`MAT_ConcreteRaw`, `MAT_Steel`, `MAT_Rust`,
## `MAT_ScreenGreen`, `MAT_GlassDirty`...) surtin del mateix catàleg.

const SHADER_PATH := "res://shaders/hero_pbr.gdshader"
const TEX_ROOT := "res://assets/materials/ambientcg/"

## Materials PBR propis del clavegueram i del búnker. Mateix format que
## `HeroMaterialLibrary.DEFS`.
const DEFS := {
	"MAT_WetConcrete": {
		"folder": "concrete042a", "tint": Color(0.28, 0.31, 0.28), "roughness": 0.44,
		"metallic": 0.0, "uv_scale": 0.46, "normal": 1.25, "rough_tex_mix": 0.55,
		"edge_color": Color(0.47, 0.49, 0.45), "edge_roughness": 0.58, "edge_metallic": 0.0,
		"grime_color": Color(0.035, 0.055, 0.04), "grime_amount": 0.9,
		"variation": 0.22, "clearcoat": 0.26, "clearcoat_roughness": 0.15,
	},
	"MAT_SewerGreen": {
		"folder": "concrete031", "tint": Color(0.22, 0.42, 0.36), "roughness": 0.52,
		"metallic": 0.0, "uv_scale": 0.5, "normal": 0.8, "rough_tex_mix": 0.6,
		"edge_color": Color(0.36, 0.37, 0.33), "edge_roughness": 0.72, "edge_metallic": 0.0,
		"grime_color": Color(0.035, 0.045, 0.03), "grime_amount": 0.75,
		"variation": 0.16, "clearcoat": 0.05, "clearcoat_roughness": 0.3,
	},
	"MAT_Slime": {
		"folder": "plaster007", "tint": Color(0.18, 0.30, 0.12), "roughness": 0.62,
		"metallic": 0.0, "uv_scale": 0.8, "normal": 1.1, "rough_tex_mix": 0.6,
		"edge_color": Color(0.30, 0.42, 0.16), "edge_roughness": 0.6, "edge_metallic": 0.0,
		"grime_color": Color(0.03, 0.05, 0.02), "grime_amount": 0.5,
		"variation": 0.25, "clearcoat": 0.55, "clearcoat_roughness": 0.12,
	},
	"MAT_HazardYellow": {
		"folder": "paintedplaster017", "tint": Color(0.82, 0.62, 0.16), "roughness": 0.58,
		"metallic": 0.0, "uv_scale": 0.7, "normal": 0.7, "rough_tex_mix": 0.62,
		"edge_color": Color(0.24, 0.19, 0.12), "edge_roughness": 0.82, "edge_metallic": 0.0,
		"grime_color": Color(0.045, 0.04, 0.03), "grime_amount": 0.78,
		"variation": 0.18, "clearcoat": 0.04, "clearcoat_roughness": 0.3,
	},
	"MAT_BlackPaint": {
		"folder": "metal046a", "tint": Color(0.07, 0.075, 0.075), "roughness": 0.68,
		"metallic": 0.0, "uv_scale": 0.75, "normal": 0.6, "rough_tex_mix": 0.55,
		"edge_color": Color(0.18, 0.18, 0.17), "edge_roughness": 0.72, "edge_metallic": 0.0,
		"grime_color": Color(0.02, 0.02, 0.02), "grime_amount": 0.5,
		"variation": 0.18, "clearcoat": 0.04,
	},
	"MAT_MilitaryGreen": {
		"folder": "metal046a", "tint": Color(0.27, 0.36, 0.22), "roughness": 0.5,
		"metallic": 0.35, "uv_scale": 1.0, "normal": 0.85, "rough_tex_mix": 0.7,
		"use_metal_tex": true,
		"edge_color": Color(0.55, 0.56, 0.48), "edge_roughness": 0.3, "edge_metallic": 0.85,
		"grime_color": Color(0.035, 0.03, 0.025), "grime_amount": 0.68,
		"variation": 0.18, "clearcoat": 0.08, "clearcoat_roughness": 0.28,
	},
	"MAT_Gunmetal": {
		"folder": "metal046a", "tint": Color(0.14, 0.16, 0.18), "roughness": 0.44,
		"metallic": 0.88, "uv_scale": 1.1, "normal": 0.9, "rough_tex_mix": 0.75,
		"use_metal_tex": true,
		"edge_color": Color(0.38, 0.40, 0.43), "edge_roughness": 0.26, "edge_metallic": 1.0,
		"grime_color": Color(0.06, 0.04, 0.025), "grime_amount": 0.62,
		"variation": 0.16, "clearcoat": 0.0,
	},
	"MAT_Rubber": {
		"folder": "rubber004", "tint": Color(0.05, 0.055, 0.055), "roughness": 0.88,
		"metallic": 0.0, "uv_scale": 1.3, "normal": 0.85, "rough_tex_mix": 0.7,
		"edge_color": Color(0.16, 0.17, 0.17), "edge_roughness": 0.8, "edge_metallic": 0.0,
		"grime_color": Color(0.015, 0.015, 0.015), "grime_amount": 0.35,
		"variation": 0.14, "clearcoat": 0.0,
	},
	"MAT_Canvas": {
		"folder": "fabric030", "tint": Color(0.48, 0.42, 0.28), "roughness": 0.95,
		"metallic": 0.0, "uv_scale": 1.7, "normal": 0.9, "rough_tex_mix": 0.8,
		"edge_color": Color(0.56, 0.50, 0.35), "edge_roughness": 0.95, "edge_metallic": 0.0,
		"grime_color": Color(0.09, 0.075, 0.045), "grime_amount": 0.7,
		"variation": 0.16, "clearcoat": 0.0,
	},
}

## Materials emissors i de pantalla (StandardMaterial3D): no porten textura
## triplanar perquè han de brillar nets. Els que s'activen per codi
## (`MAT_TerminalScreen`, `MAT_TerminalLamp`, `MAT_InhibitorBand`...) es
## dupliquen abans de modificar-los per no afectar altres instàncies.
const SPECIALS := {
	"MAT_AmberLight": {"albedo": Color(0.95, 0.60, 0.22), "emission": Color(1.0, 0.58, 0.20),
		"energy": 2.6, "roughness": 0.32},
	"MAT_GreenLight": {"albedo": Color(0.20, 0.80, 0.40), "emission": Color(0.30, 1.0, 0.46),
		"energy": 2.4, "roughness": 0.30},
	"MAT_ScreenAmber": {"albedo": Color(0.07, 0.045, 0.02), "emission": Color(1.0, 0.58, 0.16),
		"energy": 2.4, "roughness": 0.20},
	"MAT_TerminalScreen": {"albedo": Color(0.06, 0.04, 0.018), "emission": Color(1.0, 0.55, 0.15),
		"energy": 2.4, "roughness": 0.20},
	"MAT_TerminalLamp": {"albedo": Color(0.40, 0.04, 0.03), "emission": Color(1.0, 0.12, 0.06),
		"energy": 2.6, "roughness": 0.25},
	"MAT_InhibitorBand": {"albedo": Color(0.35, 0.04, 0.02), "emission": Color(1.0, 0.14, 0.06),
		"energy": 2.8, "roughness": 0.25},
	"MAT_InhibitorPanel": {"albedo": Color(0.30, 0.03, 0.02), "emission": Color(1.0, 0.12, 0.05),
		"energy": 2.2, "roughness": 0.28},
	"MAT_InhibitorCore": {"albedo": Color(0.45, 0.25, 0.06), "emission": Color(1.0, 0.58, 0.16),
		"energy": 2.6, "roughness": 0.22},
}

static var _shader: Shader
static var _cache: Dictionary = {}
static var _tex_cache: Dictionary = {}


static func all_material_names() -> Array:
	var names: Array = DEFS.keys()
	names.append_array(SPECIALS.keys())
	return names


static func _load_tex(folder: String, slot: String) -> Texture2D:
	var path := TEX_ROOT + folder + "/" + folder + "_" + slot + ".jpg"
	if _tex_cache.has(path):
		return _tex_cache[path]
	if not ResourceLoader.exists(path):
		return null
	var tex := load(path) as Texture2D
	if tex != null:
		_tex_cache[path] = tex
	return tex


static func get_material(mat_name: String) -> Material:
	if _cache.has(mat_name):
		return _cache[mat_name]
	var made: Material = _make_special(mat_name)
	if made == null:
		made = _make_pbr(mat_name)
	if made == null:
		made = HeroMaterialLibrary.get_material(mat_name)
	if made != null:
		if String(made.resource_name).is_empty():
			made.resource_name = mat_name
		_cache[mat_name] = made
	return made


static func _make_special(mat_name: String) -> Material:
	if not SPECIALS.has(mat_name):
		return null
	var spec: Dictionary = SPECIALS[mat_name]
	var m := StandardMaterial3D.new()
	m.resource_name = mat_name
	m.albedo_color = spec.get("albedo", Color.WHITE)
	m.roughness = float(spec.get("roughness", 0.3))
	m.emission_enabled = true
	m.emission = spec.get("emission", Color.WHITE)
	m.emission_energy_multiplier = float(spec.get("energy", 2.0))
	return m


static func _make_pbr(mat_name: String, _def_ignored: Variant = null) -> Material:
	if not DEFS.has(mat_name):
		return null
	return PbrShaderMaterial.make(mat_name, DEFS[mat_name])
