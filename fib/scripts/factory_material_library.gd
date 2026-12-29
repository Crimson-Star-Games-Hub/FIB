class_name FactoryMaterialLibrary
extends RefCounted
## Materials PBR dels kits Brutalista/Racionalista de les tres fàbriques
## bessones d'El Raso. Fa servir `hero_pbr.gdshader` i les textures CC0
## d'AmbientCG; tots els noms compartits (`MAT_Steel`, `MAT_ConcreteRaw`,
## `MAT_HazardYellow`, `MAT_WarmLight`, `MAT_ColdLight`, `MAT_ScreenGreen`...)
## es resolen amb `BrutalistMaterialLibrary` i `HeroMaterialLibrary`.

const SHADER_PATH := "res://shaders/hero_pbr.gdshader"
const TEX_ROOT := "res://assets/materials/ambientcg/"

## Materials PBR propis del kit industrial.
const DEFS := {
	"MAT_FactoryBrick": {
		"layer": "plaster003", "layer_amount": 0.18, "layer_tint": Color(0.60, 0.56, 0.48), "layer_scale": 0.45,
		"folder": "bricks023", "tint": Color(0.52, 0.30, 0.21), "roughness": 0.92,
		"metallic": 0.0, "uv_scale": 0.55, "normal": 1.4, "rough_tex_mix": 0.82,
		"edge_color": Color(0.62, 0.40, 0.29), "edge_roughness": 0.86, "edge_metallic": 0.0,
		"grime_color": Color(0.055, 0.045, 0.04), "grime_amount": 0.82,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_FactoryBrickDark": {
		"layer": "plaster003", "layer_amount": 0.14, "layer_tint": Color(0.42, 0.39, 0.34), "layer_scale": 0.45,
		"folder": "bricks023", "tint": Color(0.34, 0.18, 0.13), "roughness": 0.94,
		"metallic": 0.0, "uv_scale": 0.58, "normal": 1.5, "rough_tex_mix": 0.85,
		"edge_color": Color(0.46, 0.28, 0.20), "edge_roughness": 0.88, "edge_metallic": 0.0,
		"grime_color": Color(0.035, 0.03, 0.028), "grime_amount": 0.85,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_FactoryGreenSteel": {
		"folder": "metal046a", "tint": Color(0.20, 0.42, 0.28), "roughness": 0.48,
		"metallic": 0.45, "uv_scale": 1.0, "normal": 0.85, "rough_tex_mix": 0.72,
		"use_metal_tex": true,
		"edge_color": Color(0.58, 0.59, 0.50), "edge_roughness": 0.32, "edge_metallic": 0.85,
		"grime_color": Color(0.035, 0.032, 0.025), "grime_amount": 0.72,
		"variation": 0.18, "clearcoat": 0.08, "clearcoat_roughness": 0.3,
	},
	"MAT_FactoryRedSteel": {
		"folder": "metal046a", "tint": Color(0.55, 0.14, 0.09), "roughness": 0.48,
		"metallic": 0.42, "uv_scale": 1.0, "normal": 0.85, "rough_tex_mix": 0.72,
		"use_metal_tex": true,
		"edge_color": Color(0.68, 0.50, 0.42), "edge_roughness": 0.34, "edge_metallic": 0.8,
		"grime_color": Color(0.04, 0.028, 0.022), "grime_amount": 0.75,
		"variation": 0.18, "clearcoat": 0.08, "clearcoat_roughness": 0.3,
	},
	"MAT_FactoryBlueSteel": {
		"folder": "metal046a", "tint": Color(0.16, 0.28, 0.42), "roughness": 0.46,
		"metallic": 0.48, "uv_scale": 1.0, "normal": 0.85, "rough_tex_mix": 0.72,
		"use_metal_tex": true,
		"edge_color": Color(0.50, 0.56, 0.62), "edge_roughness": 0.32, "edge_metallic": 0.85,
		"grime_color": Color(0.03, 0.03, 0.03), "grime_amount": 0.72,
		"variation": 0.18, "clearcoat": 0.08, "clearcoat_roughness": 0.3,
	},
	"MAT_FactoryCreamSteel": {
		"folder": "paintedplaster016", "tint": Color(0.72, 0.68, 0.54), "roughness": 0.40,
		"metallic": 0.28, "uv_scale": 0.8, "normal": 0.5, "rough_tex_mix": 0.45,
		"edge_color": Color(0.32, 0.26, 0.18), "edge_roughness": 0.5, "edge_metallic": 0.55,
		"grime_color": Color(0.12, 0.09, 0.055), "grime_amount": 0.68,
		"variation": 0.16, "clearcoat": 0.16, "clearcoat_roughness": 0.25,
	},
	"MAT_FactoryBelt": {
		"folder": "rubber004", "tint": Color(0.07, 0.075, 0.075), "roughness": 0.84,
		"metallic": 0.0, "uv_scale": 1.2, "normal": 1.1, "rough_tex_mix": 0.7,
		"edge_color": Color(0.20, 0.21, 0.21), "edge_roughness": 0.78, "edge_metallic": 0.0,
		"grime_color": Color(0.015, 0.015, 0.015), "grime_amount": 0.45,
		"variation": 0.16, "clearcoat": 0.04,
	},
	"MAT_FactoryBrass": {
		"folder": "brass048a", "tint": Color(0.68, 0.50, 0.22), "roughness": 0.40,
		"metallic": 1.0, "uv_scale": 1.1, "normal": 0.7, "rough_tex_mix": 0.8,
		"use_metal_tex": true,
		"edge_color": Color(0.86, 0.66, 0.32), "edge_roughness": 0.22, "edge_metallic": 1.0,
		"grime_color": Color(0.08, 0.065, 0.03), "grime_amount": 0.68,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_FactoryDyeRed": {
		"folder": "fabric030", "tint": Color(0.48, 0.06, 0.08), "roughness": 0.10,
		"metallic": 0.0, "uv_scale": 0.8, "normal": 0.35, "rough_tex_mix": 0.25,
		"edge_color": Color(0.55, 0.10, 0.12), "edge_roughness": 0.1, "edge_metallic": 0.0,
		"grime_color": Color(0.08, 0.01, 0.015), "grime_amount": 0.3,
		"variation": 0.16, "clearcoat": 0.7, "clearcoat_roughness": 0.06,
	},
	"MAT_FactoryDyeBlue": {
		"folder": "fabric030", "tint": Color(0.07, 0.14, 0.38), "roughness": 0.10,
		"metallic": 0.0, "uv_scale": 0.8, "normal": 0.35, "rough_tex_mix": 0.25,
		"edge_color": Color(0.12, 0.20, 0.46), "edge_roughness": 0.1, "edge_metallic": 0.0,
		"grime_color": Color(0.015, 0.025, 0.07), "grime_amount": 0.3,
		"variation": 0.16, "clearcoat": 0.7, "clearcoat_roughness": 0.06,
	},
	"MAT_FactoryBrine": {
		"folder": "fabric030", "tint": Color(0.36, 0.45, 0.36), "roughness": 0.12,
		"metallic": 0.0, "uv_scale": 0.8, "normal": 0.4, "rough_tex_mix": 0.25,
		"edge_color": Color(0.46, 0.54, 0.44), "edge_roughness": 0.12, "edge_metallic": 0.0,
		"grime_color": Color(0.04, 0.06, 0.035), "grime_amount": 0.35,
		"variation": 0.18, "clearcoat": 0.75, "clearcoat_roughness": 0.05,
	},
	"MAT_FactoryOil": {
		"folder": "fabric030", "tint": Color(0.07, 0.06, 0.045), "roughness": 0.08,
		"metallic": 0.15, "uv_scale": 0.8, "normal": 0.45, "rough_tex_mix": 0.25,
		"edge_color": Color(0.12, 0.10, 0.075), "edge_roughness": 0.1, "edge_metallic": 0.0,
		"grime_color": Color(0.015, 0.012, 0.01), "grime_amount": 0.4,
		"variation": 0.2, "clearcoat": 0.8, "clearcoat_roughness": 0.05,
	},
	"MAT_FactoryClothRed": {
		"folder": "fabric019", "tint": Color(0.48, 0.11, 0.11), "roughness": 0.94,
		"metallic": 0.0, "uv_scale": 1.5, "normal": 0.9, "rough_tex_mix": 0.8,
		"edge_color": Color(0.56, 0.20, 0.18), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.055, 0.02, 0.018), "grime_amount": 0.55,
		"variation": 0.16, "clearcoat": 0.0,
	},
	"MAT_FactoryClothBlue": {
		"folder": "fabric019", "tint": Color(0.14, 0.24, 0.40), "roughness": 0.94,
		"metallic": 0.0, "uv_scale": 1.5, "normal": 0.9, "rough_tex_mix": 0.8,
		"edge_color": Color(0.26, 0.34, 0.48), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.025, 0.035, 0.06), "grime_amount": 0.55,
		"variation": 0.16, "clearcoat": 0.0,
	},
	"MAT_FactoryClothCream": {
		"folder": "fabric019", "tint": Color(0.76, 0.69, 0.55), "roughness": 0.95,
		"metallic": 0.0, "uv_scale": 1.5, "normal": 0.9, "rough_tex_mix": 0.8,
		"edge_color": Color(0.82, 0.75, 0.60), "edge_roughness": 0.92, "edge_metallic": 0.0,
		"grime_color": Color(0.18, 0.14, 0.09), "grime_amount": 0.58,
		"variation": 0.15, "clearcoat": 0.0,
	},
}

## Especials emissors propis (la resta són de BrutalistMaterialLibrary/Hero).
const SPECIALS := {
	"MAT_FactoryGlow": {"albedo": Color(0.70, 0.20, 0.04), "emission": Color(1.0, 0.36, 0.08),
		"energy": 2.8, "roughness": 0.35},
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
		made = BrutalistMaterialLibrary.get_material(mat_name)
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
