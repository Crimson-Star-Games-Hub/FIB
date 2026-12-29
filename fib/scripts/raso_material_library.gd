class_name RasoMaterialLibrary
extends RefCounted
## Materials PBR del kit Brutalista/Racionalista d'El Raso, la gasolinera i el
## Motel (`assets/models/raso_brutalist/`). Reutilitza el shader `hero_pbr`
## i les textures CC0 d'AmbientCG a través de `HeroMaterialLibrary`; els
## materials que ja existeixen al catàleg hero (formigó, acer, rust, fusta...)
## es resolen directament amb `HeroMaterialLibrary.get_material()`.

const SHADER_PATH := "res://shaders/hero_pbr.gdshader"

## Nous materials PBR del kit (mateix format que `HeroMaterialLibrary.DEFS`).
const DEFS := {
	"MAT_BoardConcrete": {
		"folder": "concrete034", "tint": Color(0.56, 0.53, 0.47), "roughness": 0.88,
		"metallic": 0.0, "uv_scale": 0.48, "normal": 1.5, "rough_tex_mix": 0.82,
		"edge_color": Color(0.72, 0.68, 0.60), "edge_roughness": 0.78, "edge_metallic": 0.0,
		"grime_color": Color(0.06, 0.05, 0.04), "grime_amount": 0.8,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_BrickRaw": {
		"layer": "plaster003", "layer_amount": 0.42, "layer_tint": Color(0.86, 0.78, 0.64), "layer_scale": 0.45,
		"folder": "bricks023", "tint": Color(0.42, 0.21, 0.14), "roughness": 0.9,
		"metallic": 0.0, "uv_scale": 0.62, "normal": 1.7, "rough_tex_mix": 0.85,
		"edge_color": Color(0.55, 0.32, 0.21), "edge_roughness": 0.82, "edge_metallic": 0.0,
		"grime_color": Color(0.05, 0.035, 0.025), "grime_amount": 0.72,
		"variation": 0.2, "clearcoat": 0.0,
	},
	"MAT_PaintOchre": {
		"folder": "paintedplaster017", "tint": Color(0.64, 0.45, 0.17), "roughness": 0.56,
		"metallic": 0.04, "uv_scale": 0.55, "normal": 0.55, "rough_tex_mix": 0.5,
		"edge_color": Color(0.78, 0.60, 0.30), "edge_roughness": 0.4, "edge_metallic": 0.1,
		"grime_color": Color(0.08, 0.05, 0.025), "grime_amount": 0.55,
		"variation": 0.16, "clearcoat": 0.06, "clearcoat_roughness": 0.3,
	},
	"MAT_PaintTeal": {
		"folder": "paintedplaster017", "tint": Color(0.13, 0.35, 0.37), "roughness": 0.52,
		"metallic": 0.04, "uv_scale": 0.55, "normal": 0.55, "rough_tex_mix": 0.5,
		"edge_color": Color(0.48, 0.58, 0.55), "edge_roughness": 0.38, "edge_metallic": 0.1,
		"grime_color": Color(0.04, 0.055, 0.04), "grime_amount": 0.55,
		"variation": 0.16, "clearcoat": 0.08, "clearcoat_roughness": 0.3,
	},
	"MAT_PaintRedFaded": {
		"folder": "paintedplaster016", "tint": Color(0.50, 0.14, 0.11), "roughness": 0.56,
		"metallic": 0.03, "uv_scale": 0.55, "normal": 0.55, "rough_tex_mix": 0.5,
		"edge_color": Color(0.62, 0.34, 0.28), "edge_roughness": 0.42, "edge_metallic": 0.08,
		"grime_color": Color(0.07, 0.04, 0.03), "grime_amount": 0.55,
		"variation": 0.18, "clearcoat": 0.05, "clearcoat_roughness": 0.3,
	},
	"MAT_SignWhite": {
		"folder": "paintedplaster017", "tint": Color(0.80, 0.78, 0.70), "roughness": 0.48,
		"metallic": 0.0, "uv_scale": 0.6, "normal": 0.3, "rough_tex_mix": 0.35,
		"edge_color": Color(0.55, 0.50, 0.42), "edge_roughness": 0.6, "edge_metallic": 0.0,
		"grime_color": Color(0.12, 0.10, 0.07), "grime_amount": 0.5,
		"variation": 0.12, "clearcoat": 0.0,
	},
	"MAT_AsphaltRoof": {
		"folder": "asphalt026c", "tint": Color(0.16, 0.16, 0.16), "roughness": 0.92,
		"metallic": 0.0, "uv_scale": 0.55, "normal": 1.35, "rough_tex_mix": 0.85,
		"edge_color": Color(0.30, 0.30, 0.30), "edge_roughness": 0.88, "edge_metallic": 0.0,
		"grime_color": Color(0.02, 0.02, 0.02), "grime_amount": 0.6,
		"variation": 0.2, "clearcoat": 0.0,
	},
	"MAT_PoolTile": {
		"folder": "tiles043", "tint": Color(0.14, 0.36, 0.40), "roughness": 0.38,
		"metallic": 0.0, "uv_scale": 1.1, "normal": 0.65, "rough_tex_mix": 0.5,
		"edge_color": Color(0.50, 0.55, 0.52), "edge_roughness": 0.45, "edge_metallic": 0.0,
		"grime_color": Color(0.04, 0.06, 0.05), "grime_amount": 0.65,
		"variation": 0.18, "clearcoat": 0.2, "clearcoat_roughness": 0.2,
	},
	"MAT_CarBlue": {
		"folder": "metal053c", "tint": Color(0.14, 0.26, 0.32), "roughness": 0.36,
		"metallic": 0.55, "uv_scale": 0.8, "normal": 0.5, "rough_tex_mix": 0.6,
		"use_metal_tex": true,
		"edge_color": Color(0.50, 0.55, 0.60), "edge_roughness": 0.18, "edge_metallic": 0.9,
		"grime_color": Color(0.06, 0.04, 0.03), "grime_amount": 0.6,
		"variation": 0.15, "clearcoat": 0.45, "clearcoat_roughness": 0.12,
	},
	"MAT_CarRust": {
		"folder": "metal053c", "tint": Color(0.34, 0.18, 0.10), "roughness": 0.86,
		"metallic": 0.25, "uv_scale": 0.9, "normal": 1.2, "rough_tex_mix": 0.85,
		"use_metal_tex": true,
		"edge_color": Color(0.52, 0.30, 0.16), "edge_roughness": 0.7, "edge_metallic": 0.4,
		"grime_color": Color(0.08, 0.04, 0.02), "grime_amount": 0.8,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_Charcoal": {
		"folder": "concrete036", "tint": Color(0.055, 0.055, 0.06), "roughness": 0.86,
		"metallic": 0.0, "uv_scale": 0.5, "normal": 0.9, "rough_tex_mix": 0.75,
		"edge_color": Color(0.16, 0.16, 0.16), "edge_roughness": 0.8, "edge_metallic": 0.0,
		"grime_color": Color(0.01, 0.01, 0.01), "grime_amount": 0.5,
		"variation": 0.2, "clearcoat": 0.0,
	},
	"MAT_CanvasTarp": {
		"folder": "fabric030", "tint": Color(0.44, 0.33, 0.20), "roughness": 0.94,
		"metallic": 0.0, "uv_scale": 1.5, "normal": 0.9, "rough_tex_mix": 0.8,
		"edge_color": Color(0.52, 0.42, 0.28), "edge_roughness": 0.92, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.07, 0.04), "grime_amount": 0.75,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_MotelBlanket": {
		"folder": "carpet015", "tint": Color(0.47, 0.22, 0.11), "roughness": 0.95,
		"metallic": 0.0, "uv_scale": 1.5, "normal": 1.0, "rough_tex_mix": 0.8,
		"edge_color": Color(0.56, 0.32, 0.18), "edge_roughness": 0.92, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.05, 0.03), "grime_amount": 0.6,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_MotelVinyl": {
		"folder": "leather027", "tint": Color(0.29, 0.11, 0.085), "roughness": 0.52,
		"metallic": 0.0, "uv_scale": 1.1, "normal": 1.0, "rough_tex_mix": 0.78,
		"edge_color": Color(0.40, 0.20, 0.14), "edge_roughness": 0.42, "edge_metallic": 0.0,
		"grime_color": Color(0.04, 0.02, 0.015), "grime_amount": 0.5,
		"variation": 0.16, "clearcoat": 0.0,
	},
	"MAT_MotelCarpet": {
		"folder": "carpet015", "tint": Color(0.17, 0.17, 0.16), "roughness": 0.97,
		"metallic": 0.0, "uv_scale": 1.7, "normal": 1.0, "rough_tex_mix": 0.82,
		"edge_color": Color(0.24, 0.23, 0.20), "edge_roughness": 0.95, "edge_metallic": 0.0,
		"grime_color": Color(0.04, 0.035, 0.03), "grime_amount": 0.65,
		"variation": 0.2, "clearcoat": 0.0,
	},
	"MAT_MotelCurtain": {
		"folder": "fabric019", "tint": Color(0.30, 0.40, 0.37), "roughness": 0.96,
		"metallic": 0.0, "uv_scale": 1.8, "normal": 0.9, "rough_tex_mix": 0.8,
		"edge_color": Color(0.42, 0.52, 0.48), "edge_roughness": 0.94, "edge_metallic": 0.0,
		"grime_color": Color(0.06, 0.07, 0.05), "grime_amount": 0.65,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_DampStain": {
		"folder": "concrete036", "tint": Color(0.10, 0.13, 0.095), "roughness": 0.74,
		"metallic": 0.0, "uv_scale": 0.9, "normal": 1.0, "rough_tex_mix": 0.55,
		"edge_color": Color(0.30, 0.28, 0.20), "edge_roughness": 0.65, "edge_metallic": 0.0,
		"grime_color": Color(0.02, 0.025, 0.02), "grime_amount": 0.85,
		"variation": 0.28, "clearcoat": 0.08, "clearcoat_roughness": 0.4,
	},
	"MAT_FreshConcrete": {
		"folder": "concrete042a", "tint": Color(0.68, 0.66, 0.60), "roughness": 0.84,
		"metallic": 0.0, "uv_scale": 0.55, "normal": 1.1, "rough_tex_mix": 0.7,
		"edge_color": Color(0.80, 0.78, 0.72), "edge_roughness": 0.78, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.09, 0.07), "grime_amount": 0.45,
		"variation": 0.16, "clearcoat": 0.0,
	},
	# Tela de la bandera de l'Ajuntament: esquinçada i bruta, no pas pristina.
	"MAT_TownFlagRed": {
		"folder": "fabric019", "tint": Color(0.63, 0.115, 0.085), "roughness": 0.94,
		"metallic": 0.0, "uv_scale": 1.35, "normal": 1.15, "rough_tex_mix": 0.9,
		"edge_strength": 0.98, "edge_color": Color(0.64, 0.51, 0.37),
		"edge_roughness": 0.95, "edge_metallic": 0.0,
		"grime_color": Color(0.045, 0.038, 0.03), "grime_amount": 1.0,
		"variation": 0.36, "clearcoat": 0.0, "streak": 0.32, "low_damp": 0.06,
		"detail_scale": 5.0, "detail": 0.45, "detail_normal": 0.5, "macro": 0.32,
	},
	"MAT_TownFlagYellow": {
		"folder": "fabric019", "tint": Color(0.77, 0.55, 0.19), "roughness": 0.94,
		"metallic": 0.0, "uv_scale": 1.35, "normal": 1.15, "rough_tex_mix": 0.9,
		"edge_strength": 0.98, "edge_color": Color(0.70, 0.58, 0.40),
		"edge_roughness": 0.95, "edge_metallic": 0.0,
		"grime_color": Color(0.05, 0.04, 0.027), "grime_amount": 1.0,
		"variation": 0.34, "clearcoat": 0.0, "streak": 0.32, "low_damp": 0.06,
		"detail_scale": 5.0, "detail": 0.45, "detail_normal": 0.5, "macro": 0.32,
	},
	# Rètol Googie del Motel (RB_MotelSign): marró, groc mostassa i crema.
	"MAT_MotelSignMaroon": {
		"folder": "paintedplaster016", "tint": Color(0.36, 0.065, 0.075), "roughness": 0.58,
		"metallic": 0.06, "uv_scale": 0.62, "normal": 0.55, "rough_tex_mix": 0.55,
		"edge_color": Color(0.78, 0.56, 0.46), "edge_roughness": 0.42, "edge_metallic": 0.08,
		"grime_color": Color(0.05, 0.025, 0.02), "grime_amount": 0.58,
		"variation": 0.18, "clearcoat": 0.14, "clearcoat_roughness": 0.26,
	},
	"MAT_MotelSignYellow": {
		"folder": "paintedplaster017", "tint": Color(0.86, 0.64, 0.12), "roughness": 0.54,
		"metallic": 0.05, "uv_scale": 0.6, "normal": 0.55, "rough_tex_mix": 0.52,
		"edge_color": Color(0.92, 0.82, 0.54), "edge_roughness": 0.4, "edge_metallic": 0.08,
		"grime_color": Color(0.08, 0.055, 0.025), "grime_amount": 0.5,
		"variation": 0.17, "clearcoat": 0.12, "clearcoat_roughness": 0.24,
	},
	# Plàstic de bosses d'escombraries (RB_TrashBag): polietilè negre satinat
	# amb arrugues fines, brillantor suau i vores de plec gastades més grises.
	"MAT_TrashBagBlack": {
		"folder": "rubber004", "tint": Color(0.055, 0.06, 0.085), "roughness": 0.82,
		"metallic": 0.0, "uv_scale": 0.9, "normal": 0.9, "rough_tex_mix": 0.80,
		"edge_strength": 0.14, "edge_color": Color(0.05, 0.052, 0.06),
		"edge_roughness": 0.55, "edge_metallic": 0.0,
		"grime_color": Color(0.02, 0.018, 0.016), "grime_amount": 0.22,
		"variation": 0.18, "clearcoat": 0.05, "clearcoat_roughness": 0.32,
		"streak": 0.08, "low_damp": 0.1, "detail": 0.5, "detail_normal": 0.6,
		"detail_scale": 6.0, "macro": 0.18,
	},
	"MAT_TrashBagDusty": {
		"folder": "rubber004", "tint": Color(0.15, 0.15, 0.155), "roughness": 0.84,
		"metallic": 0.0, "uv_scale": 0.9, "normal": 0.85, "rough_tex_mix": 0.82,
		"edge_strength": 0.13, "edge_color": Color(0.065, 0.062, 0.058),
		"edge_roughness": 0.58, "edge_metallic": 0.0,
		"grime_color": Color(0.035, 0.03, 0.025), "grime_amount": 0.3,
		"variation": 0.20, "clearcoat": 0.03, "clearcoat_roughness": 0.36,
		"streak": 0.12, "low_damp": 0.16, "detail": 0.5, "detail_normal": 0.6,
		"detail_scale": 6.0, "macro": 0.2,
	},
	"MAT_TrashBagGreen": {
		"folder": "rubber004", "tint": Color(0.045, 0.085, 0.06), "roughness": 0.82,
		"metallic": 0.0, "uv_scale": 0.9, "normal": 0.9, "rough_tex_mix": 0.80,
		"edge_strength": 0.14, "edge_color": Color(0.045, 0.06, 0.05),
		"edge_roughness": 0.55, "edge_metallic": 0.0,
		"grime_color": Color(0.02, 0.022, 0.018), "grime_amount": 0.24,
		"variation": 0.18, "clearcoat": 0.05, "clearcoat_roughness": 0.32,
		"streak": 0.08, "low_damp": 0.1, "detail": 0.5, "detail_normal": 0.6,
		"detail_scale": 6.0, "macro": 0.18,
	},
	"MAT_MotelSignCream": {
		"folder": "paintedplaster017", "tint": Color(0.90, 0.85, 0.70), "roughness": 0.42,
		"metallic": 0.02, "uv_scale": 0.62, "normal": 0.35, "rough_tex_mix": 0.35,
		"edge_color": Color(0.66, 0.60, 0.48), "edge_roughness": 0.55, "edge_metallic": 0.02,
		"grime_color": Color(0.10, 0.08, 0.055), "grime_amount": 0.42,
		"variation": 0.13, "clearcoat": 0.2, "clearcoat_roughness": 0.2,
	},
}

## Materials especials (emissors) que no fan servir el shader triplanar.
const SPECIALS := ["MAT_NeonRed", "MAT_NeonCyan", "MAT_LampWarm"]

static var _shader: Shader
static var _cache: Dictionary = {}


static func get_material(mat_name: String) -> Material:
	if _cache.has(mat_name):
		return _cache[mat_name]
	var made: Material = null
	if SPECIALS.has(mat_name):
		made = _make_special(mat_name)
	elif DEFS.has(mat_name):
		made = _make_pbr(mat_name, DEFS[mat_name] as Dictionary)
	else:
		made = HeroMaterialLibrary.get_material(mat_name)
	if made != null:
		_cache[mat_name] = made
	return made


static func _make_special(mat_name: String) -> Material:
	var m := StandardMaterial3D.new()
	m.resource_name = mat_name
	match mat_name:
		"MAT_NeonRed":
			m.albedo_color = Color(0.35, 0.05, 0.03)
			m.roughness = 0.35
			m.emission_enabled = true
			m.emission = Color(1.0, 0.16, 0.09)
			m.emission_energy_multiplier = 2.8
		"MAT_NeonCyan":
			m.albedo_color = Color(0.05, 0.34, 0.34)
			m.roughness = 0.35
			m.emission_enabled = true
			m.emission = Color(0.22, 0.86, 0.82)
			m.emission_energy_multiplier = 2.0
		"MAT_LampWarm":
			m.albedo_color = Color(0.88, 0.66, 0.38)
			m.roughness = 0.35
			m.emission_enabled = true
			m.emission = Color(1.0, 0.62, 0.30)
			m.emission_energy_multiplier = 1.8
	return m


static func _make_pbr(mat_name: String, _def_ignored: Variant = null) -> Material:
	if not DEFS.has(mat_name):
		return null
	return PbrShaderMaterial.make(mat_name, DEFS[mat_name])
