class_name RanchMaterialLibrary
extends RefCounted
## Materials PBR propis del kit de la **casa ranchera** (`assets/models/ranch_austere/`
## i la vaca): teula, guix, terra llaurat, palla, cultius, aigua del abeurador i
## xapa galvanitzada del molí. Reutilitza `PbrShaderMaterial` (shader
## `hero_pbr.gdshader` i textures CC0 d'AmbientCG) i cau a `HeroMaterialLibrary`
## per a tots els materials compartits (fustes, rovell, formigó, ferro...).

const DEFS := {
	"MAT_RanchPlaster": {
		"layer": "bricks023", "layer_amount": 0.22, "layer_tint": Color(0.56, 0.31, 0.21), "layer_scale": 0.62,
		"folder": "paintedplaster017", "tint": Color(0.86, 0.78, 0.62), "roughness": 0.82,
		"metallic": 0.0, "uv_scale": 0.5, "normal": 0.85, "rough_tex_mix": 0.72,
		"edge_color": Color(0.94, 0.88, 0.75), "edge_roughness": 0.76, "edge_metallic": 0.0,
		"grime_color": Color(0.12, 0.09, 0.06), "grime_amount": 0.86,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_RanchRoofTile": {
		"folder": "tiles043", "tint": Color(0.42, 0.18, 0.09), "roughness": 0.9,
		"metallic": 0.0, "uv_scale": 0.82, "normal": 1.5, "rough_tex_mix": 0.86,
		"edge_color": Color(0.62, 0.34, 0.20), "edge_roughness": 0.82, "edge_metallic": 0.0,
		"grime_color": Color(0.045, 0.03, 0.02), "grime_amount": 0.86,
		"variation": 0.24, "clearcoat": 0.0,
	},
	"MAT_RanchSoil": {
		"folder": "ground054", "tint": Color(0.18, 0.12, 0.07), "roughness": 0.96,
		"metallic": 0.0, "uv_scale": 0.9, "normal": 1.6, "rough_tex_mix": 0.9,
		"edge_color": Color(0.31, 0.21, 0.12), "edge_roughness": 0.92, "edge_metallic": 0.0,
		"grime_color": Color(0.025, 0.017, 0.01), "grime_amount": 0.72,
		"variation": 0.28, "clearcoat": 0.0,
	},
	"MAT_RanchHay": {
		"folder": "fabric030", "tint": Color(0.62, 0.49, 0.21), "roughness": 0.96,
		"metallic": 0.0, "uv_scale": 2.6, "normal": 1.6, "rough_tex_mix": 0.88,
		"edge_color": Color(0.76, 0.64, 0.34), "edge_roughness": 0.94, "edge_metallic": 0.0,
		"grime_color": Color(0.11, 0.08, 0.03), "grime_amount": 0.6,
		"variation": 0.24, "clearcoat": 0.0,
	},
	"MAT_RanchCropLeaf": {
		"folder": "fabric030", "tint": Color(0.13, 0.34, 0.10), "roughness": 0.64,
		"metallic": 0.0, "uv_scale": 2.4, "normal": 1.45, "rough_tex_mix": 0.55,
		"edge_color": Color(0.30, 0.48, 0.16), "edge_roughness": 0.58, "edge_metallic": 0.0,
		"grime_color": Color(0.025, 0.04, 0.018), "grime_amount": 0.42,
		"detail": 0.44, "detail_normal": 0.52, "macro": 0.24,
		"variation": 0.24, "clearcoat": 0.12, "clearcoat_roughness": 0.28,
	},
	"MAT_RanchCropLeafLight": {
		"folder": "fabric019", "tint": Color(0.38, 0.54, 0.22), "roughness": 0.72,
		"metallic": 0.0, "uv_scale": 2.6, "normal": 1.3, "rough_tex_mix": 0.5,
		"edge_color": Color(0.56, 0.68, 0.32), "edge_roughness": 0.66, "edge_metallic": 0.0,
		"grime_color": Color(0.045, 0.055, 0.022), "grime_amount": 0.36,
		"detail": 0.42, "detail_normal": 0.48, "macro": 0.22,
		"variation": 0.22, "clearcoat": 0.08, "clearcoat_roughness": 0.3,
	},
	"MAT_RanchCropFruit": {
		"folder": "leather027", "tint": Color(0.68, 0.12, 0.065), "roughness": 0.3,
		"metallic": 0.0, "uv_scale": 2.6, "normal": 0.75, "rough_tex_mix": 0.42,
		"edge_color": Color(0.84, 0.34, 0.18), "edge_roughness": 0.24, "edge_metallic": 0.0,
		"grime_color": Color(0.05, 0.018, 0.01), "grime_amount": 0.25,
		"detail": 0.2, "detail_normal": 0.25, "macro": 0.12,
		"variation": 0.14, "clearcoat": 0.38, "clearcoat_roughness": 0.14,
	},
	"MAT_RanchCropCorn": {
		"folder": "fabric030", "tint": Color(0.76, 0.58, 0.15), "roughness": 0.58,
		"metallic": 0.0, "uv_scale": 2.4, "normal": 1.35, "rough_tex_mix": 0.55,
		"edge_color": Color(0.88, 0.74, 0.32), "edge_roughness": 0.52, "edge_metallic": 0.0,
		"grime_color": Color(0.07, 0.05, 0.018), "grime_amount": 0.3,
		"detail": 0.4, "detail_normal": 0.48, "macro": 0.2,
		"variation": 0.2, "clearcoat": 0.16, "clearcoat_roughness": 0.24,
	},
	"MAT_RanchCropWheat": {
		"folder": "fabric030", "tint": Color(0.64, 0.51, 0.22), "roughness": 0.9,
		"metallic": 0.0, "uv_scale": 2.4, "normal": 1.4, "rough_tex_mix": 0.82,
		"edge_color": Color(0.80, 0.68, 0.38), "edge_roughness": 0.88, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.075, 0.03), "grime_amount": 0.46,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_RanchWater": {
		"folder": "concrete042a", "tint": Color(0.07, 0.14, 0.12), "roughness": 0.12,
		"metallic": 0.05, "uv_scale": 0.35, "normal": 0.35, "rough_tex_mix": 0.35,
		"edge_color": Color(0.25, 0.34, 0.30), "edge_roughness": 0.12, "edge_metallic": 0.0,
		"grime_color": Color(0.02, 0.04, 0.03), "grime_amount": 0.45,
		"variation": 0.1, "clearcoat": 0.85, "clearcoat_roughness": 0.05,
	},
	"MAT_RanchAwning": {
		"folder": "fabric030", "tint": Color(0.60, 0.51, 0.34), "roughness": 0.96,
		"metallic": 0.0, "uv_scale": 2.2, "normal": 1.3, "rough_tex_mix": 0.82,
		"edge_color": Color(0.76, 0.66, 0.48), "edge_roughness": 0.92, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.08, 0.045), "grime_amount": 0.7,
		"variation": 0.2, "clearcoat": 0.0,
	},
	"MAT_RanchPump": {
		"folder": "metal053c", "tint": Color(0.30, 0.29, 0.25), "roughness": 0.65,
		"metallic": 0.58, "uv_scale": 0.9, "normal": 1.1, "rough_tex_mix": 0.82,
		"use_metal_tex": true,
		"edge_color": Color(0.58, 0.51, 0.38), "edge_roughness": 0.48, "edge_metallic": 0.7,
		"grime_color": Color(0.09, 0.055, 0.03), "grime_amount": 0.78,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_RanchSheetFaded": {
		"folder": "metal053c", "tint": Color(0.36, 0.42, 0.40), "roughness": 0.64,
		"metallic": 0.55, "uv_scale": 1.12, "normal": 1.15, "rough_tex_mix": 0.8,
		"use_metal_tex": true,
		"edge_color": Color(0.64, 0.42, 0.24), "edge_roughness": 0.52, "edge_metallic": 0.62,
		"grime_color": Color(0.42, 0.20, 0.09), "grime_amount": 0.86,
		"detail": 0.32, "detail_normal": 0.42, "macro": 0.22,
		"variation": 0.24, "clearcoat": 0.0,
	},
	"MAT_RanchTarp": {
		"folder": "fabric019", "tint": Color(0.18, 0.34, 0.35), "roughness": 0.82,
		"metallic": 0.0, "uv_scale": 2.8, "normal": 1.25, "rough_tex_mix": 0.62,
		"edge_color": Color(0.42, 0.54, 0.50), "edge_roughness": 0.72, "edge_metallic": 0.0,
		"grime_color": Color(0.11, 0.09, 0.05), "grime_amount": 0.62,
		"detail": 0.38, "detail_normal": 0.46, "macro": 0.22,
		"variation": 0.24, "clearcoat": 0.04, "clearcoat_roughness": 0.35,
	},
	# --- Fruites i verdures de la parada i els cultius -------------------------
	"MAT_ProduceTomato": {
		"folder": "leather027", "tint": Color(0.70, 0.11, 0.06), "roughness": 0.26,
		"metallic": 0.0, "uv_scale": 4.0, "normal": 0.7, "rough_tex_mix": 0.38,
		"edge_color": Color(0.86, 0.32, 0.16), "edge_roughness": 0.2, "edge_metallic": 0.0,
		"grime_color": Color(0.045, 0.015, 0.01), "grime_amount": 0.2,
		"detail": 0.18, "detail_normal": 0.22, "macro": 0.1,
		"variation": 0.12, "clearcoat": 0.42, "clearcoat_roughness": 0.12,
	},
	"MAT_ProduceApple": {
		"folder": "leather027", "tint": Color(0.72, 0.16, 0.08), "roughness": 0.28,
		"metallic": 0.0, "uv_scale": 4.0, "normal": 0.65, "rough_tex_mix": 0.36,
		"edge_color": Color(0.88, 0.42, 0.18), "edge_roughness": 0.22, "edge_metallic": 0.0,
		"grime_color": Color(0.05, 0.02, 0.012), "grime_amount": 0.2,
		"detail": 0.16, "detail_normal": 0.2, "macro": 0.1,
		"variation": 0.12, "clearcoat": 0.46, "clearcoat_roughness": 0.1,
	},
	"MAT_ProduceMelon": {
		"folder": "fabric019", "tint": Color(0.58, 0.62, 0.26), "roughness": 0.62,
		"metallic": 0.0, "uv_scale": 3.4, "normal": 1.15, "rough_tex_mix": 0.5,
		"edge_color": Color(0.78, 0.78, 0.42), "edge_roughness": 0.5, "edge_metallic": 0.0,
		"grime_color": Color(0.08, 0.07, 0.03), "grime_amount": 0.24,
		"detail": 0.34, "detail_normal": 0.4, "macro": 0.18,
		"variation": 0.22, "clearcoat": 0.14, "clearcoat_roughness": 0.26,
	},
	"MAT_ProduceMelonStripe": {
		"folder": "fabric030", "tint": Color(0.10, 0.29, 0.08), "roughness": 0.66,
		"metallic": 0.0, "uv_scale": 3.4, "normal": 1.3, "rough_tex_mix": 0.55,
		"edge_color": Color(0.28, 0.48, 0.16), "edge_roughness": 0.58, "edge_metallic": 0.0,
		"grime_color": Color(0.025, 0.045, 0.018), "grime_amount": 0.28,
		"detail": 0.36, "detail_normal": 0.42, "macro": 0.18,
		"variation": 0.2, "clearcoat": 0.08, "clearcoat_roughness": 0.3,
	},
	"MAT_ProduceCarrot": {
		"folder": "leather037", "tint": Color(0.80, 0.33, 0.065), "roughness": 0.56,
		"metallic": 0.0, "uv_scale": 4.2, "normal": 1.35, "rough_tex_mix": 0.62,
		"edge_color": Color(0.90, 0.48, 0.16), "edge_roughness": 0.48, "edge_metallic": 0.0,
		"grime_color": Color(0.07, 0.03, 0.012), "grime_amount": 0.34,
		"detail": 0.36, "detail_normal": 0.42, "macro": 0.16,
		"variation": 0.18, "clearcoat": 0.05, "clearcoat_roughness": 0.3,
	},
	"MAT_ProducePepper": {
		"folder": "leather027", "tint": Color(0.10, 0.42, 0.09), "roughness": 0.26,
		"metallic": 0.0, "uv_scale": 4.0, "normal": 0.7, "rough_tex_mix": 0.38,
		"edge_color": Color(0.28, 0.58, 0.18), "edge_roughness": 0.22, "edge_metallic": 0.0,
		"grime_color": Color(0.02, 0.04, 0.015), "grime_amount": 0.18,
		"detail": 0.18, "detail_normal": 0.22, "macro": 0.1,
		"variation": 0.12, "clearcoat": 0.46, "clearcoat_roughness": 0.1,
	},
	"MAT_ProduceCabbage": {
		"folder": "fabric019", "tint": Color(0.55, 0.68, 0.36), "roughness": 0.8,
		"metallic": 0.0, "uv_scale": 3.2, "normal": 1.25, "rough_tex_mix": 0.58,
		"edge_color": Color(0.70, 0.78, 0.48), "edge_roughness": 0.72, "edge_metallic": 0.0,
		"grime_color": Color(0.05, 0.06, 0.028), "grime_amount": 0.3,
		"detail": 0.4, "detail_normal": 0.45, "macro": 0.2,
		"variation": 0.2, "clearcoat": 0.06, "clearcoat_roughness": 0.32,
	},
	"MAT_ProduceLettuce": {
		"folder": "fabric030", "tint": Color(0.30, 0.54, 0.16), "roughness": 0.7,
		"metallic": 0.0, "uv_scale": 3.4, "normal": 1.3, "rough_tex_mix": 0.52,
		"edge_color": Color(0.50, 0.68, 0.26), "edge_roughness": 0.62, "edge_metallic": 0.0,
		"grime_color": Color(0.035, 0.05, 0.02), "grime_amount": 0.28,
		"detail": 0.38, "detail_normal": 0.44, "macro": 0.2,
		"variation": 0.2, "clearcoat": 0.1, "clearcoat_roughness": 0.28,
	},
	"MAT_ProduceCorn": {
		"folder": "fabric030", "tint": Color(0.84, 0.64, 0.12), "roughness": 0.46,
		"metallic": 0.0, "uv_scale": 4.4, "normal": 1.25, "rough_tex_mix": 0.5,
		"edge_color": Color(0.94, 0.80, 0.34), "edge_roughness": 0.4, "edge_metallic": 0.0,
		"grime_color": Color(0.09, 0.06, 0.02), "grime_amount": 0.24,
		"detail": 0.32, "detail_normal": 0.4, "macro": 0.16,
		"variation": 0.16, "clearcoat": 0.22, "clearcoat_roughness": 0.2,
	},
	"MAT_ProduceCornHusk": {
		"folder": "fabric030", "tint": Color(0.46, 0.52, 0.22), "roughness": 0.78,
		"metallic": 0.0, "uv_scale": 3.2, "normal": 1.15, "rough_tex_mix": 0.58,
		"edge_color": Color(0.64, 0.68, 0.34), "edge_roughness": 0.72, "edge_metallic": 0.0,
		"grime_color": Color(0.07, 0.06, 0.025), "grime_amount": 0.32,
		"detail": 0.36, "detail_normal": 0.42, "macro": 0.18,
		"variation": 0.2, "clearcoat": 0.05, "clearcoat_roughness": 0.3,
	},
	"MAT_ProduceCheese": {
		"folder": "fabric030", "tint": Color(0.76, 0.59, 0.28), "roughness": 0.6,
		"metallic": 0.0, "uv_scale": 3.8, "normal": 1.2, "rough_tex_mix": 0.58,
		"edge_color": Color(0.86, 0.72, 0.42), "edge_roughness": 0.52, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.075, 0.03), "grime_amount": 0.32,
		"detail": 0.32, "detail_normal": 0.38, "macro": 0.16,
		"variation": 0.16, "clearcoat": 0.12, "clearcoat_roughness": 0.3,
	},
}

static var _cache: Dictionary = {}


static func get_material(mat_name: String) -> Material:
	if _cache.has(mat_name):
		return _cache[mat_name]
	var made: Material = null
	if DEFS.has(mat_name):
		made = PbrShaderMaterial.make(mat_name, DEFS[mat_name])
	else:
		made = HeroMaterialLibrary.get_material(mat_name)
	if made != null:
		SurfaceLift.apply_named(made, mat_name)
		_cache[mat_name] = made
	return made
