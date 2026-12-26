class_name CatacumbaMaterialLibrary
extends RefCounted
## Materials PBR de les Catacumbes de l'Església de El Raso. Els materials
## propis (os, cavitat fosca de calavera, formigó humit i molsa) fan servir
## `hero_pbr.gdshader` amb les textures CC0 d'AmbientCG; la resta de noms
## (`MAT_ConcreteRaw`, `MAT_ChurchBronze`, `MAT_ChurchFlame`, `MAT_Iron`,
## `MAT_BlackPaint`...) es resolen amb `BrutalistMaterialLibrary` i
## `HeroMaterialLibrary`, que comparteixen el mateix catàleg amb la resta de kits.

const SHADER_PATH := "res://shaders/hero_pbr.gdshader"
const TEX_ROOT := "res://assets/materials/ambientcg/"

const DEFS := {
	"MAT_CryptBone": {
		"folder": "plaster003", "tint": Color(0.66, 0.60, 0.46), "roughness": 0.76,
		"metallic": 0.0, "uv_scale": 0.9, "normal": 0.9, "rough_tex_mix": 0.7,
		"edge_color": Color(0.78, 0.72, 0.56), "edge_roughness": 0.85, "edge_metallic": 0.0,
		"grime_color": Color(0.18, 0.13, 0.07), "grime_amount": 0.78,
		"variation": 0.18, "clearcoat": 0.08, "clearcoat_roughness": 0.28,
	},
	"MAT_CryptCavity": {
		"folder": "plaster003", "tint": Color(0.11, 0.085, 0.062), "roughness": 0.95,
		"metallic": 0.0, "uv_scale": 0.9, "normal": 0.8, "rough_tex_mix": 0.75,
		"edge_color": Color(0.07, 0.055, 0.04), "edge_roughness": 0.97, "edge_metallic": 0.0,
		"grime_color": Color(0.008, 0.006, 0.004), "grime_amount": 0.95,
		"variation": 0.08, "clearcoat": 0.0, "clearcoat_roughness": 0.4,
	},
	"MAT_CryptWetConcrete": {
		"folder": "concrete042a", "tint": Color(0.20, 0.23, 0.21), "roughness": 0.42,
		"metallic": 0.0, "uv_scale": 0.5, "normal": 1.45, "rough_tex_mix": 0.55,
		"edge_color": Color(0.36, 0.38, 0.34), "edge_roughness": 0.62, "edge_metallic": 0.0,
		"grime_color": Color(0.025, 0.04, 0.03), "grime_amount": 0.9,
		"variation": 0.24, "clearcoat": 0.32, "clearcoat_roughness": 0.14,
	},
	"MAT_CryptMoss": {
		"folder": "ground054", "tint": Color(0.16, 0.26, 0.11), "roughness": 0.95,
		"metallic": 0.0, "uv_scale": 1.8, "normal": 1.2, "rough_tex_mix": 0.6,
		"edge_color": Color(0.28, 0.38, 0.16), "edge_roughness": 0.92, "edge_metallic": 0.0,
		"grime_color": Color(0.025, 0.045, 0.02), "grime_amount": 0.72,
		"variation": 0.26, "clearcoat": 0.12, "clearcoat_roughness": 0.35,
	},
}

static var _shader: Shader
static var _cache: Dictionary = {}
static var _tex_cache: Dictionary = {}


static func all_material_names() -> Array:
	return DEFS.keys()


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
	var made: Material = _make_pbr(mat_name)
	if made == null:
		made = BrutalistMaterialLibrary.get_material(mat_name)
	if made != null:
		if String(made.resource_name).is_empty():
			made.resource_name = mat_name
		_cache[mat_name] = made
	return made


static func _make_pbr(mat_name: String, _def_ignored: Variant = null) -> Material:
	if not DEFS.has(mat_name):
		return null
	return PbrShaderMaterial.make(mat_name, DEFS[mat_name])
