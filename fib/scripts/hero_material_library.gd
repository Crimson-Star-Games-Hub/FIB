class_name HeroMaterialLibrary
extends RefCounted
## Materials PBR dels assets hero Art Deco d'Iberia. Combina les textures CC0
## d'AmbientCG que ja viuen al projecte amb el shader `hero_pbr.gdshader`, que
## afegeix desgast d'arestes, brutícia baixa i variació de to llegits del color
## de vèrtex dels GLB. Els vidres i les llums són StandardMaterial3D.

const SHADER_PATH := "res://shaders/hero_pbr.gdshader"
const TEX_ROOT := "res://assets/materials/ambientcg/"

## folder: carpeta de textura; tint/roughness/metallic/normal/uv: paràmetres
## del material; edge_*: desgast a les arestes; grime_*: brutícia acumulada.
const DEFS := {
	"MAT_MarbleDark": {
		"folder": "marble016", "tint": Color(0.27, 0.28, 0.33), "roughness": 0.32,
		"metallic": 0.0, "uv_scale": 0.26, "normal": 0.85, "rough_tex_mix": 0.65,
		"edge_color": Color(0.52, 0.54, 0.58), "edge_roughness": 0.16, "edge_metallic": 0.0,
		"grime_color": Color(0.035, 0.03, 0.025), "grime_amount": 0.62,
		"variation": 0.16, "clearcoat": 0.14, "clearcoat_roughness": 0.18,
	},
	"MAT_MarbleCream": {
		"folder": "marble012", "tint": Color(0.72, 0.66, 0.56), "roughness": 0.34,
		"metallic": 0.0, "uv_scale": 0.3, "normal": 0.65, "rough_tex_mix": 0.7,
		"edge_color": Color(0.8, 0.74, 0.62), "edge_roughness": 0.24, "edge_metallic": 0.0,
		"grime_color": Color(0.16, 0.12, 0.075), "grime_amount": 0.55,
		"variation": 0.13, "clearcoat": 0.2, "clearcoat_roughness": 0.18,
	},
	"MAT_Brass": {
		"folder": "brass048a", "tint": Color(1.0, 0.70, 0.29), "roughness": 0.27,
		"metallic": 1.0, "uv_scale": 1.15, "normal": 0.75, "rough_tex_mix": 0.8,
		"use_metal_tex": true,
		"edge_color": Color(1.0, 0.84, 0.46), "edge_roughness": 0.13, "edge_metallic": 1.0,
		"grime_color": Color(0.055, 0.075, 0.05), "grime_amount": 0.52,
		"variation": 0.14, "clearcoat": 0.0,
	},
	"MAT_BrassAged": {
		"folder": "brass048a", "tint": Color(0.60, 0.42, 0.18), "roughness": 0.46,
		"metallic": 0.96, "uv_scale": 1.1, "normal": 0.9, "rough_tex_mix": 0.85,
		"use_metal_tex": true,
		"edge_color": Color(0.86, 0.65, 0.31), "edge_roughness": 0.22, "edge_metallic": 1.0,
		"grime_color": Color(0.075, 0.115, 0.08), "grime_amount": 0.72,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_CopperPatina": {
		"folder": "brass048a", "tint": Color(0.30, 0.52, 0.42), "roughness": 0.62,
		"metallic": 0.62, "uv_scale": 1.0, "normal": 1.0, "rough_tex_mix": 0.85,
		"use_metal_tex": true,
		"edge_color": Color(0.62, 0.44, 0.24), "edge_roughness": 0.3, "edge_metallic": 0.9,
		"grime_color": Color(0.06, 0.11, 0.09), "grime_amount": 0.7,
		"variation": 0.2, "clearcoat": 0.0,
	},
	"MAT_Stone": {
		"folder": "concrete034", "tint": Color(0.66, 0.61, 0.53), "roughness": 0.86,
		"metallic": 0.0, "uv_scale": 0.33, "normal": 1.35, "rough_tex_mix": 0.8,
		"edge_color": Color(0.58, 0.54, 0.47), "edge_roughness": 0.72, "edge_metallic": 0.0,
		"grime_color": Color(0.09, 0.075, 0.055), "grime_amount": 0.78,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_StoneDark": {
		"folder": "concrete036", "tint": Color(0.28, 0.26, 0.23), "roughness": 0.9,
		"metallic": 0.0, "uv_scale": 0.36, "normal": 1.45, "rough_tex_mix": 0.82,
		"edge_color": Color(0.30, 0.28, 0.24), "edge_roughness": 0.78, "edge_metallic": 0.0,
		"grime_color": Color(0.03, 0.03, 0.026), "grime_amount": 0.62,
		"variation": 0.2, "clearcoat": 0.0,
	},
	"MAT_Wood": {
		"folder": "wood051", "tint": Color(0.40, 0.23, 0.12), "roughness": 0.46,
		"metallic": 0.0, "uv_scale": 0.8, "normal": 0.9, "rough_tex_mix": 0.78,
		"edge_color": Color(0.34, 0.21, 0.11), "edge_roughness": 0.34, "edge_metallic": 0.0,
		"grime_color": Color(0.035, 0.025, 0.018), "grime_amount": 0.5,
		"variation": 0.2, "clearcoat": 0.12, "clearcoat_roughness": 0.22,
	},
	"MAT_WoodWarm": {
		"folder": "wood066", "tint": Color(0.64, 0.40, 0.21), "roughness": 0.56,
		"metallic": 0.0, "uv_scale": 0.85, "normal": 0.95, "rough_tex_mix": 0.8,
		"edge_color": Color(0.56, 0.36, 0.18), "edge_roughness": 0.4, "edge_metallic": 0.0,
		"grime_color": Color(0.06, 0.04, 0.025), "grime_amount": 0.48,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_Leather": {
		"folder": "leather037", "tint": Color(0.50, 0.14, 0.085), "roughness": 0.48,
		"metallic": 0.0, "uv_scale": 1.1, "normal": 1.0, "rough_tex_mix": 0.75,
		"edge_color": Color(0.48, 0.21, 0.13), "edge_roughness": 0.38, "edge_metallic": 0.0,
		"grime_color": Color(0.04, 0.02, 0.015), "grime_amount": 0.35,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_LeatherGreen": {
		"folder": "leather037", "tint": Color(0.17, 0.37, 0.24), "roughness": 0.5,
		"metallic": 0.0, "uv_scale": 1.1, "normal": 1.0, "rough_tex_mix": 0.75,
		"edge_color": Color(0.18, 0.32, 0.20), "edge_roughness": 0.4, "edge_metallic": 0.0,
		"grime_color": Color(0.018, 0.035, 0.025), "grime_amount": 0.35,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_FabricEmerald": {
		"folder": "fabric019", "tint": Color(0.15, 0.36, 0.24), "roughness": 0.93,
		"metallic": 0.0, "uv_scale": 1.45, "normal": 1.0, "rough_tex_mix": 0.8,
		"edge_color": Color(0.20, 0.31, 0.22), "edge_roughness": 0.86, "edge_metallic": 0.0,
		"grime_color": Color(0.02, 0.03, 0.022), "grime_amount": 0.46,
		"variation": 0.16, "clearcoat": 0.0,
	},
	"MAT_FabricBurgundy": {
		"folder": "fabric019", "tint": Color(0.50, 0.13, 0.15), "roughness": 0.93,
		"metallic": 0.0, "uv_scale": 1.45, "normal": 1.0, "rough_tex_mix": 0.8,
		"edge_color": Color(0.42, 0.15, 0.14), "edge_roughness": 0.86, "edge_metallic": 0.0,
		"grime_color": Color(0.045, 0.018, 0.015), "grime_amount": 0.46,
		"variation": 0.16, "clearcoat": 0.0,
	},
	"MAT_Linen": {
		"folder": "fabric019", "tint": Color(0.76, 0.69, 0.56), "roughness": 0.95,
		"metallic": 0.0, "uv_scale": 1.5, "normal": 0.9, "rough_tex_mix": 0.8,
		"edge_color": Color(0.82, 0.74, 0.60), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.19, 0.14, 0.085), "grime_amount": 0.55,
		"variation": 0.15, "clearcoat": 0.0,
	},
	"MAT_Steel": {
		"folder": "metal009", "tint": Color(0.34, 0.37, 0.41), "roughness": 0.33,
		"metallic": 1.0, "uv_scale": 1.0, "normal": 0.7, "rough_tex_mix": 0.8,
		"use_metal_tex": true,
		"edge_color": Color(0.62, 0.65, 0.68), "edge_roughness": 0.18, "edge_metallic": 1.0,
		"grime_color": Color(0.04, 0.04, 0.035), "grime_amount": 0.5,
		"variation": 0.14, "clearcoat": 0.0,
	},
	"MAT_Iron": {
		"folder": "metal053c", "tint": Color(0.11, 0.115, 0.13), "roughness": 0.56,
		"metallic": 0.86, "uv_scale": 1.15, "normal": 0.95, "rough_tex_mix": 0.8,
		"use_metal_tex": true,
		"edge_color": Color(0.30, 0.31, 0.33), "edge_roughness": 0.3, "edge_metallic": 0.95,
		"grime_color": Color(0.09, 0.055, 0.03), "grime_amount": 0.6,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_PaintedMetal": {
		"folder": "metal046a", "tint": Color(0.085, 0.11, 0.10), "roughness": 0.4,
		"metallic": 0.5, "uv_scale": 1.1, "normal": 0.85, "rough_tex_mix": 0.78,
		"use_metal_tex": true,
		"edge_color": Color(0.56, 0.41, 0.19), "edge_roughness": 0.3, "edge_metallic": 0.92,
		"grime_color": Color(0.03, 0.026, 0.02), "grime_amount": 0.5,
		"variation": 0.15, "clearcoat": 0.14, "clearcoat_roughness": 0.28,
	},
	"MAT_PaintedCream": {
		"folder": "paintedplaster017", "tint": Color(0.80, 0.74, 0.60), "roughness": 0.24,
		"metallic": 0.12, "uv_scale": 0.55, "normal": 0.35, "rough_tex_mix": 0.2,
		"edge_color": Color(0.32, 0.27, 0.20), "edge_roughness": 0.35, "edge_metallic": 0.5,
		"grime_color": Color(0.16, 0.115, 0.07), "grime_amount": 0.58,
		"variation": 0.14, "clearcoat": 0.32, "clearcoat_roughness": 0.16,
	},
	"MAT_Ceramic": {
		"folder": "marble012", "tint": Color(0.86, 0.80, 0.67), "roughness": 0.14,
		"metallic": 0.0, "uv_scale": 1.2, "normal": 0.16, "rough_tex_mix": 0.1,
		"edge_color": Color(0.50, 0.42, 0.30), "edge_roughness": 0.32, "edge_metallic": 0.0,
		"grime_color": Color(0.18, 0.13, 0.08), "grime_amount": 0.38,
		"variation": 0.12, "clearcoat": 0.45, "clearcoat_roughness": 0.08,
	},
	"MAT_Mirror": {
		"folder": "metal009", "tint": Color(0.78, 0.80, 0.82), "roughness": 0.06,
		"metallic": 1.0, "uv_scale": 0.5, "normal": 0.25, "rough_tex_mix": 0.4,
		"use_metal_tex": true,
		"edge_color": Color(0.7, 0.72, 0.74), "edge_roughness": 0.08, "edge_metallic": 1.0,
		"grime_color": Color(0.08, 0.07, 0.05), "grime_amount": 0.35,
		"variation": 0.08, "clearcoat": 0.0,
	},
	"MAT_ConcreteRaw": {
		"folder": "concrete034", "tint": Color(0.46, 0.46, 0.44), "roughness": 0.86,
		"metallic": 0.0, "uv_scale": 0.42, "normal": 1.35, "rough_tex_mix": 0.82,
		"edge_color": Color(0.64, 0.62, 0.56), "edge_roughness": 0.78, "edge_metallic": 0.0,
		"grime_color": Color(0.055, 0.048, 0.04), "grime_amount": 0.78,
		"variation": 0.2, "clearcoat": 0.0,
	},
	"MAT_ConcreteDark": {
		"folder": "concrete036", "tint": Color(0.25, 0.26, 0.25), "roughness": 0.9,
		"metallic": 0.0, "uv_scale": 0.5, "normal": 1.45, "rough_tex_mix": 0.84,
		"edge_color": Color(0.45, 0.44, 0.40), "edge_roughness": 0.82, "edge_metallic": 0.0,
		"grime_color": Color(0.03, 0.028, 0.025), "grime_amount": 0.7,
		"variation": 0.2, "clearcoat": 0.0,
	},
	"MAT_HospitalWhite": {
		"folder": "paintedplaster017", "tint": Color(0.78, 0.78, 0.70), "roughness": 0.52,
		"metallic": 0.0, "uv_scale": 0.45, "normal": 0.75, "rough_tex_mix": 0.55,
		"edge_color": Color(0.36, 0.33, 0.28), "edge_roughness": 0.85, "edge_metallic": 0.0,
		"grime_color": Color(0.17, 0.11, 0.06), "grime_amount": 0.72,
		"variation": 0.16, "clearcoat": 0.06, "clearcoat_roughness": 0.35,
	},
	"MAT_HospitalGreen": {
		"folder": "paintedplaster017", "tint": Color(0.27, 0.47, 0.36), "roughness": 0.48,
		"metallic": 0.0, "uv_scale": 0.5, "normal": 0.75, "rough_tex_mix": 0.55,
		"edge_color": Color(0.55, 0.53, 0.45), "edge_roughness": 0.85, "edge_metallic": 0.0,
		"grime_color": Color(0.05, 0.05, 0.035), "grime_amount": 0.65,
		"variation": 0.16, "clearcoat": 0.08, "clearcoat_roughness": 0.35,
	},
	"MAT_LaminateTeal": {
		"folder": "paintedplaster017", "tint": Color(0.16, 0.39, 0.37), "roughness": 0.30,
		"metallic": 0.0, "uv_scale": 0.9, "normal": 0.35, "rough_tex_mix": 0.25,
		"edge_color": Color(0.20, 0.17, 0.12), "edge_roughness": 0.55, "edge_metallic": 0.0,
		"grime_color": Color(0.06, 0.05, 0.035), "grime_amount": 0.55,
		"variation": 0.12, "clearcoat": 0.25, "clearcoat_roughness": 0.2,
	},
	"MAT_EnamelWhite": {
		"folder": "paintedplaster017", "tint": Color(0.80, 0.80, 0.73), "roughness": 0.24,
		"metallic": 0.0, "uv_scale": 0.8, "normal": 0.3, "rough_tex_mix": 0.18,
		"edge_color": Color(0.28, 0.17, 0.10), "edge_roughness": 0.62, "edge_metallic": 0.45,
		"grime_color": Color(0.14, 0.09, 0.05), "grime_amount": 0.68,
		"variation": 0.12, "clearcoat": 0.28, "clearcoat_roughness": 0.18,
	},
	"MAT_Chrome": {
		"folder": "metal009", "tint": Color(0.72, 0.75, 0.77), "roughness": 0.16,
		"metallic": 1.0, "uv_scale": 1.0, "normal": 0.35, "rough_tex_mix": 0.6,
		"use_metal_tex": true,
		"edge_color": Color(0.85, 0.86, 0.88), "edge_roughness": 0.08, "edge_metallic": 1.0,
		"grime_color": Color(0.08, 0.07, 0.05), "grime_amount": 0.42,
		"variation": 0.1, "clearcoat": 0.0,
	},
	"MAT_Rust": {
		"folder": "rust009", "tint": Color(0.38, 0.20, 0.11), "roughness": 0.78,
		"metallic": 0.35, "uv_scale": 1.0, "normal": 1.1, "rough_tex_mix": 0.85,
		"use_metal_tex": true,
		"edge_color": Color(0.55, 0.32, 0.18), "edge_roughness": 0.65, "edge_metallic": 0.5,
		"grime_color": Color(0.10, 0.05, 0.02), "grime_amount": 0.75,
		"variation": 0.2, "clearcoat": 0.0,
	},
	"MAT_Plywood": {
		"folder": "wood060", "tint": Color(0.55, 0.42, 0.26), "roughness": 0.8,
		"metallic": 0.0, "uv_scale": 0.75, "normal": 1.0, "rough_tex_mix": 0.8,
		"edge_color": Color(0.65, 0.52, 0.34), "edge_roughness": 0.85, "edge_metallic": 0.0,
		"grime_color": Color(0.06, 0.04, 0.025), "grime_amount": 0.6,
		"variation": 0.2, "clearcoat": 0.0,
	},
	# Valors de reserva per a les portes HERO de Blender; `Door` els
	# sobreescriu per instància amb `panel_material` i `handle_material`.
	"MAT_DoorPanel": {
		"folder": "wood051", "tint": Color(0.30, 0.19, 0.11), "roughness": 0.52,
		"metallic": 0.0, "uv_scale": 0.9, "normal": 0.9, "rough_tex_mix": 0.78,
		"edge_color": Color(0.46, 0.31, 0.18), "edge_roughness": 0.36, "edge_metallic": 0.0,
		"grime_color": Color(0.035, 0.022, 0.014), "grime_amount": 0.55,
		"variation": 0.2, "clearcoat": 0.1, "clearcoat_roughness": 0.22,
	},
	"MAT_DoorHardware": {
		"folder": "brass048a", "tint": Color(0.72, 0.52, 0.24), "roughness": 0.34,
		"metallic": 1.0, "uv_scale": 1.4, "normal": 0.8, "rough_tex_mix": 0.8,
		"use_metal_tex": true,
		"edge_color": Color(0.92, 0.72, 0.36), "edge_roughness": 0.18, "edge_metallic": 1.0,
		"grime_color": Color(0.06, 0.075, 0.05), "grime_amount": 0.6,
		"variation": 0.16, "clearcoat": 0.0,
	},
	"MAT_Mattress": {
		"folder": "fabric030", "tint": Color(0.60, 0.61, 0.52), "roughness": 0.95,
		"metallic": 0.0, "uv_scale": 1.5, "normal": 0.8, "rough_tex_mix": 0.8,
		"edge_color": Color(0.40, 0.38, 0.30), "edge_roughness": 0.95, "edge_metallic": 0.0,
		"grime_color": Color(0.16, 0.09, 0.05), "grime_amount": 0.85,
		"variation": 0.16, "clearcoat": 0.0,
	},
	"MAT_Curtain": {
		"folder": "fabric019", "tint": Color(0.32, 0.52, 0.45), "roughness": 0.96,
		"metallic": 0.0, "uv_scale": 1.8, "normal": 0.9, "rough_tex_mix": 0.8,
		"edge_color": Color(0.44, 0.58, 0.50), "edge_roughness": 0.95, "edge_metallic": 0.0,
		"grime_color": Color(0.06, 0.07, 0.045), "grime_amount": 0.6,
		"variation": 0.16, "clearcoat": 0.0,
	},
	"MAT_Paper": {
		"folder": "cardboard002", "tint": Color(0.82, 0.78, 0.64), "roughness": 0.9,
		"metallic": 0.0, "uv_scale": 0.7, "normal": 0.25, "rough_tex_mix": 0.3,
		"edge_color": Color(0.58, 0.52, 0.38), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.18, 0.14, 0.08), "grime_amount": 0.5,
		"variation": 0.14, "clearcoat": 0.0,
	},
	"MAT_FormicaCream": {
		"folder": "paintedplaster017", "tint": Color(0.76, 0.72, 0.60), "roughness": 0.34,
		"metallic": 0.0, "uv_scale": 0.9, "normal": 0.35, "rough_tex_mix": 0.28,
		"edge_color": Color(0.40, 0.34, 0.24), "edge_roughness": 0.55, "edge_metallic": 0.0,
		"grime_color": Color(0.11, 0.085, 0.05), "grime_amount": 0.55,
		"variation": 0.12, "clearcoat": 0.22, "clearcoat_roughness": 0.2,
	},
	"MAT_FormicaOchre": {
		"folder": "terrazzo005", "tint": Color(0.66, 0.45, 0.16), "roughness": 0.38,
		"metallic": 0.0, "uv_scale": 0.9, "normal": 0.35, "rough_tex_mix": 0.3,
		"edge_color": Color(0.46, 0.33, 0.14), "edge_roughness": 0.58, "edge_metallic": 0.0,
		"grime_color": Color(0.09, 0.065, 0.03), "grime_amount": 0.55,
		"variation": 0.14, "clearcoat": 0.18, "clearcoat_roughness": 0.22,
	},
	"MAT_LeafGreen": {
		"folder": "fabric030", "tint": Color(0.20, 0.38, 0.15), "roughness": 0.62,
		"metallic": 0.0, "uv_scale": 1.8, "normal": 0.85, "rough_tex_mix": 0.45,
		"edge_color": Color(0.34, 0.46, 0.20), "edge_roughness": 0.55, "edge_metallic": 0.0,
		"grime_color": Color(0.04, 0.06, 0.025), "grime_amount": 0.5,
		"variation": 0.18, "clearcoat": 0.12, "clearcoat_roughness": 0.25,
	},
	"MAT_BallOrange": {
		"folder": "leather027", "tint": Color(0.64, 0.27, 0.09), "roughness": 0.78,
		"metallic": 0.0, "uv_scale": 2.2, "normal": 1.1, "rough_tex_mix": 0.75,
		"edge_color": Color(0.42, 0.20, 0.08), "edge_roughness": 0.7, "edge_metallic": 0.0,
		"grime_color": Color(0.08, 0.04, 0.02), "grime_amount": 0.6,
		"variation": 0.16, "clearcoat": 0.0,
	},
	"MAT_Cardboard": {
		"folder": "cardboard002", "tint": Color(0.54, 0.39, 0.23), "roughness": 0.92,
		"metallic": 0.0, "uv_scale": 1.1, "normal": 0.75, "rough_tex_mix": 0.6,
		"edge_color": Color(0.66, 0.52, 0.34), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.07, 0.04), "grime_amount": 0.55,
		"variation": 0.14, "clearcoat": 0.0,
	},
	"MAT_Mold": {
		"folder": "plaster007", "tint": Color(0.14, 0.19, 0.12), "roughness": 0.96,
		"metallic": 0.0, "uv_scale": 1.4, "normal": 1.15, "rough_tex_mix": 0.65,
		"edge_color": Color(0.22, 0.25, 0.18), "edge_roughness": 0.95, "edge_metallic": 0.0,
		"grime_color": Color(0.025, 0.035, 0.022), "grime_amount": 0.85,
		"variation": 0.24, "clearcoat": 0.0,
	},
	"MAT_BrickRaw": {
		"layer": "plaster003", "layer_amount": 0.35, "layer_tint": Color(0.68, 0.62, 0.52), "layer_scale": 0.45,
		"folder": "bricks023", "tint": Color(0.56, 0.29, 0.19), "roughness": 0.9,
		"metallic": 0.0, "uv_scale": 0.7, "normal": 1.3, "rough_tex_mix": 0.82,
		"edge_color": Color(0.66, 0.46, 0.34), "edge_roughness": 0.88, "edge_metallic": 0.0,
		"grime_color": Color(0.07, 0.05, 0.035), "grime_amount": 0.72,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_Blood": {
		"folder": "concrete036", "tint": Color(0.32, 0.045, 0.035), "roughness": 0.38,
		"metallic": 0.0, "uv_scale": 1.4, "normal": 0.5, "rough_tex_mix": 0.15,
		"edge_color": Color(0.20, 0.03, 0.025), "edge_roughness": 0.5, "edge_metallic": 0.0,
		"grime_color": Color(0.08, 0.012, 0.01), "grime_amount": 0.4,
		"variation": 0.2, "clearcoat": 0.35, "clearcoat_roughness": 0.15,
	},
	# Paleta cívica Brutalista de l'Ajuntament de El Raso.
	"MAT_CivicTerrazzo": {
		"folder": "terrazzo005", "tint": Color(0.46, 0.42, 0.35), "roughness": 0.38,
		"metallic": 0.0, "uv_scale": 0.34, "normal": 0.85, "rough_tex_mix": 0.7,
		"edge_color": Color(0.62, 0.57, 0.49), "edge_roughness": 0.30, "edge_metallic": 0.0,
		"grime_color": Color(0.055, 0.048, 0.038), "grime_amount": 0.66,
		"variation": 0.18, "clearcoat": 0.18, "clearcoat_roughness": 0.18,
	},
	"MAT_CivicConcreteWarm": {
		"folder": "concrete034", "tint": Color(0.52, 0.49, 0.43), "roughness": 0.88,
		"metallic": 0.0, "uv_scale": 0.4, "normal": 1.35, "rough_tex_mix": 0.82,
		"edge_color": Color(0.64, 0.60, 0.52), "edge_roughness": 0.82, "edge_metallic": 0.0,
		"grime_color": Color(0.06, 0.05, 0.04), "grime_amount": 0.75,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_CivicOchre": {
		"folder": "paintedplaster017", "tint": Color(0.56, 0.40, 0.16), "roughness": 0.62,
		"metallic": 0.0, "uv_scale": 0.5, "normal": 0.85, "rough_tex_mix": 0.58,
		"edge_color": Color(0.58, 0.52, 0.40), "edge_roughness": 0.72, "edge_metallic": 0.0,
		"grime_color": Color(0.06, 0.045, 0.025), "grime_amount": 0.62,
		"variation": 0.16, "clearcoat": 0.08, "clearcoat_roughness": 0.28,
	},
	"MAT_CivicOlive": {
		"folder": "paintedplaster016", "tint": Color(0.20, 0.30, 0.20), "roughness": 0.58,
		"metallic": 0.0, "uv_scale": 0.5, "normal": 0.8, "rough_tex_mix": 0.55,
		"edge_color": Color(0.46, 0.46, 0.38), "edge_roughness": 0.78, "edge_metallic": 0.0,
		"grime_color": Color(0.04, 0.05, 0.03), "grime_amount": 0.6,
		"variation": 0.18, "clearcoat": 0.1, "clearcoat_roughness": 0.3,
	},
	"MAT_CivicCream": {
		"folder": "paintedplaster017", "tint": Color(0.80, 0.75, 0.62), "roughness": 0.32,
		"metallic": 0.04, "uv_scale": 0.55, "normal": 0.45, "rough_tex_mix": 0.3,
		"edge_color": Color(0.36, 0.30, 0.22), "edge_roughness": 0.38, "edge_metallic": 0.35,
		"grime_color": Color(0.16, 0.12, 0.07), "grime_amount": 0.6,
		"variation": 0.14, "clearcoat": 0.22, "clearcoat_roughness": 0.18,
	},
	"MAT_CivicWood": {
		"folder": "wood051", "tint": Color(0.36, 0.24, 0.14), "roughness": 0.5,
		"metallic": 0.0, "uv_scale": 0.8, "normal": 0.95, "rough_tex_mix": 0.78,
		"edge_color": Color(0.48, 0.34, 0.20), "edge_roughness": 0.42, "edge_metallic": 0.0,
		"grime_color": Color(0.035, 0.025, 0.018), "grime_amount": 0.52,
		"variation": 0.2, "clearcoat": 0.1, "clearcoat_roughness": 0.24,
	},
	"MAT_CivicLeather": {
		"folder": "leather027", "tint": Color(0.34, 0.15, 0.085), "roughness": 0.5,
		"metallic": 0.0, "uv_scale": 1.1, "normal": 1.0, "rough_tex_mix": 0.78,
		"edge_color": Color(0.42, 0.22, 0.13), "edge_roughness": 0.42, "edge_metallic": 0.0,
		"grime_color": Color(0.03, 0.018, 0.012), "grime_amount": 0.38,
		"variation": 0.18, "clearcoat": 0.08, "clearcoat_roughness": 0.3,
	},
	"MAT_CivicFabric": {
		"folder": "fabric019", "tint": Color(0.36, 0.34, 0.28), "roughness": 0.94,
		"metallic": 0.0, "uv_scale": 1.5, "normal": 1.0, "rough_tex_mix": 0.8,
		"edge_color": Color(0.44, 0.40, 0.32), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.07, 0.06, 0.045), "grime_amount": 0.55,
		"variation": 0.16, "clearcoat": 0.0,
	},
	"MAT_CivicRed": {
		"folder": "fabric019", "tint": Color(0.50, 0.095, 0.075), "roughness": 0.86,
		"metallic": 0.0, "uv_scale": 1.4, "normal": 0.9, "rough_tex_mix": 0.78,
		"edge_color": Color(0.54, 0.22, 0.15), "edge_roughness": 0.82, "edge_metallic": 0.0,
		"grime_color": Color(0.06, 0.025, 0.02), "grime_amount": 0.5,
		"variation": 0.16, "clearcoat": 0.0,
	},
	"MAT_CivicYellow": {
		"folder": "fabric019", "tint": Color(0.72, 0.55, 0.16), "roughness": 0.86,
		"metallic": 0.0, "uv_scale": 1.4, "normal": 0.9, "rough_tex_mix": 0.78,
		"edge_color": Color(0.78, 0.62, 0.28), "edge_roughness": 0.82, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.07, 0.03), "grime_amount": 0.5,
		"variation": 0.15, "clearcoat": 0.0,
	},
	"MAT_CivicLeaf": {
		"folder": "fabric030", "tint": Color(0.16, 0.34, 0.16), "roughness": 0.72,
		"metallic": 0.0, "uv_scale": 0.8, "normal": 0.7, "rough_tex_mix": 0.5,
		"edge_color": Color(0.24, 0.34, 0.16), "edge_roughness": 0.7, "edge_metallic": 0.0,
		"grime_color": Color(0.03, 0.04, 0.02), "grime_amount": 0.45,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_ChurchConcrete": {
		"folder": "concrete034", "tint": Color(0.42, 0.41, 0.38), "roughness": 0.88,
		"metallic": 0.0, "uv_scale": 0.42, "normal": 1.40, "rough_tex_mix": 0.82,
		"edge_color": Color(0.62, 0.60, 0.54), "edge_roughness": 0.78, "edge_metallic": 0.0,
		"grime_color": Color(0.045, 0.04, 0.032), "grime_amount": 0.82,
		"variation": 0.20, "clearcoat": 0.0,
	},
	"MAT_ChurchConcreteDark": {
		"folder": "concrete036", "tint": Color(0.23, 0.24, 0.23), "roughness": 0.92,
		"metallic": 0.0, "uv_scale": 0.50, "normal": 1.50, "rough_tex_mix": 0.84,
		"edge_color": Color(0.45, 0.44, 0.40), "edge_roughness": 0.82, "edge_metallic": 0.0,
		"grime_color": Color(0.025, 0.024, 0.022), "grime_amount": 0.72,
		"variation": 0.20, "clearcoat": 0.0,
	},
	"MAT_ChurchOak": {
		"folder": "wood051", "tint": Color(0.27, 0.145, 0.078), "roughness": 0.42,
		"metallic": 0.0, "uv_scale": 0.85, "normal": 1.0, "rough_tex_mix": 0.80,
		"edge_color": Color(0.33, 0.19, 0.10), "edge_roughness": 0.34, "edge_metallic": 0.0,
		"grime_color": Color(0.025, 0.018, 0.012), "grime_amount": 0.50,
		"variation": 0.20, "clearcoat": 0.14, "clearcoat_roughness": 0.22,
	},
	"MAT_ChurchOakWorn": {
		"folder": "wood060", "tint": Color(0.42, 0.26, 0.14), "roughness": 0.60,
		"metallic": 0.0, "uv_scale": 0.85, "normal": 1.05, "rough_tex_mix": 0.82,
		"edge_color": Color(0.47, 0.30, 0.16), "edge_roughness": 0.50, "edge_metallic": 0.0,
		"grime_color": Color(0.04, 0.028, 0.018), "grime_amount": 0.48,
		"variation": 0.22, "clearcoat": 0.08, "clearcoat_roughness": 0.28,
	},
	"MAT_ChurchBronze": {
		"folder": "brass048a", "tint": Color(0.62, 0.40, 0.16), "roughness": 0.40,
		"metallic": 0.94, "uv_scale": 1.10, "normal": 0.90, "rough_tex_mix": 0.85,
		"use_metal_tex": true,
		"edge_color": Color(0.88, 0.66, 0.30), "edge_roughness": 0.22, "edge_metallic": 0.98,
		"grime_color": Color(0.06, 0.10, 0.075), "grime_amount": 0.68,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_ChurchStone": {
		"folder": "concrete034", "tint": Color(0.66, 0.61, 0.52), "roughness": 0.72,
		"metallic": 0.0, "uv_scale": 0.36, "normal": 1.20, "rough_tex_mix": 0.78,
		"edge_color": Color(0.74, 0.69, 0.59), "edge_roughness": 0.60, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.085, 0.06), "grime_amount": 0.72,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_ChurchTerrazzo": {
		"folder": "tiles043", "tint": Color(0.52, 0.48, 0.41), "roughness": 0.32,
		"metallic": 0.0, "uv_scale": 0.22, "normal": 0.65, "rough_tex_mix": 0.60,
		"edge_color": Color(0.65, 0.60, 0.52), "edge_roughness": 0.20, "edge_metallic": 0.0,
		"grime_color": Color(0.12, 0.10, 0.07), "grime_amount": 0.55,
		"variation": 0.16, "clearcoat": 0.20, "clearcoat_roughness": 0.16,
	},
	"MAT_ChurchPlaster": {
		"layer": "bricks023", "layer_amount": 0.1, "layer_tint": Color(0.56, 0.31, 0.21), "layer_scale": 0.62,
		"folder": "plaster003", "tint": Color(0.55, 0.51, 0.42), "roughness": 0.90,
		"metallic": 0.0, "uv_scale": 0.45, "normal": 1.10, "rough_tex_mix": 0.80,
		"edge_color": Color(0.48, 0.44, 0.36), "edge_roughness": 0.85, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.085, 0.06), "grime_amount": 0.80,
		"variation": 0.20, "clearcoat": 0.0,
	},
	"MAT_ChurchFabricRed": {
		"folder": "fabric019", "tint": Color(0.34, 0.065, 0.065), "roughness": 0.94,
		"metallic": 0.0, "uv_scale": 1.6, "normal": 0.90, "rough_tex_mix": 0.80,
		"edge_color": Color(0.42, 0.11, 0.10), "edge_roughness": 0.90, "edge_metallic": 0.0,
		"grime_color": Color(0.06, 0.02, 0.015), "grime_amount": 0.55,
		"variation": 0.16, "clearcoat": 0.0,
	},
	"MAT_ChurchFabricPurple": {
		"folder": "fabric019", "tint": Color(0.20, 0.075, 0.28), "roughness": 0.94,
		"metallic": 0.0, "uv_scale": 1.6, "normal": 0.90, "rough_tex_mix": 0.80,
		"edge_color": Color(0.28, 0.12, 0.35), "edge_roughness": 0.90, "edge_metallic": 0.0,
		"grime_color": Color(0.045, 0.02, 0.05), "grime_amount": 0.55,
		"variation": 0.16, "clearcoat": 0.0,
	},
	"MAT_ChurchLinen": {
		"folder": "fabric019", "tint": Color(0.80, 0.74, 0.61), "roughness": 0.95,
		"metallic": 0.0, "uv_scale": 1.6, "normal": 0.85, "rough_tex_mix": 0.80,
		"edge_color": Color(0.86, 0.80, 0.67), "edge_roughness": 0.90, "edge_metallic": 0.0,
		"grime_color": Color(0.22, 0.17, 0.10), "grime_amount": 0.62,
		"variation": 0.15, "clearcoat": 0.0,
	},
	"MAT_ChurchWax": {
		"folder": "plaster003", "tint": Color(0.86, 0.79, 0.60), "roughness": 0.58,
		"metallic": 0.0, "uv_scale": 1.3, "normal": 0.30, "rough_tex_mix": 0.30,
		"edge_color": Color(0.70, 0.60, 0.42), "edge_roughness": 0.50, "edge_metallic": 0.0,
		"grime_color": Color(0.18, 0.13, 0.08), "grime_amount": 0.35,
		"variation": 0.10, "clearcoat": 0.25, "clearcoat_roughness": 0.25,
	},
	# Paleta costanera Brutalista de la Platja del Naufragi.
	"MAT_CoastConcrete": {
		"folder": "concrete034", "tint": Color(0.52, 0.485, 0.42), "roughness": 0.92,
		"metallic": 0.0, "uv_scale": 0.42, "normal": 1.40, "rough_tex_mix": 0.84,
		"edge_color": Color(0.52, 0.50, 0.45), "edge_roughness": 0.84, "edge_metallic": 0.0,
		"grime_color": Color(0.045, 0.06, 0.05), "grime_amount": 0.88,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_CoastConcreteDark": {
		"folder": "concrete036", "tint": Color(0.16, 0.175, 0.165), "roughness": 0.95,
		"metallic": 0.0, "uv_scale": 0.50, "normal": 1.52, "rough_tex_mix": 0.86,
		"edge_color": Color(0.36, 0.37, 0.33), "edge_roughness": 0.86, "edge_metallic": 0.0,
		"grime_color": Color(0.025, 0.035, 0.028), "grime_amount": 0.78,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_CoastSand": {
		"folder": "ground080", "tint": Color(0.64, 0.54, 0.38), "roughness": 0.96,
		"metallic": 0.0, "uv_scale": 0.62, "normal": 1.25, "rough_tex_mix": 0.78,
		"edge_color": Color(0.74, 0.64, 0.47), "edge_roughness": 0.95, "edge_metallic": 0.0,
		"grime_color": Color(0.12, 0.10, 0.07), "grime_amount": 0.58,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_Seaweed": {
		"folder": "fabric030", "tint": Color(0.46, 0.36, 0.25), "roughness": 0.86,
		"metallic": 0.0, "uv_scale": 1.7, "normal": 1.0, "rough_tex_mix": 0.75,
		"edge_color": Color(0.18, 0.16, 0.08), "edge_roughness": 0.74, "edge_metallic": 0.0,
		"grime_color": Color(0.025, 0.03, 0.018), "grime_amount": 0.45,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_ShipHull": {
		"layer": "plaster001", "layer_amount": 0.76, "layer_tint": Color(0.115, 0.135, 0.155), "layer_scale": 0.28, "layer_roughness": 0.58,
		"folder": "rust009", "tint": Color(0.46, 0.30, 0.215), "roughness": 0.88, "metallic": 0.12, "uv_scale": 0.45, "normal": 1.0,
		"edge_strength": 0.45, "edge_color": Color(0.24, 0.12, 0.065), "edge_roughness": 0.86, "streak_noise": true, "streak": 0.65,
		"streak_color": Color(0.20, 0.095, 0.045), "grime_color": Color(0.10, 0.055, 0.03), "grime_amount": 0.7, "variation": 0.2, "low_damp": 0.0,
	},
	"MAT_ShipRed": {
		"layer": "plaster001", "layer_amount": 0.74, "layer_tint": Color(0.40, 0.125, 0.085), "layer_scale": 0.3, "layer_roughness": 0.72,
		"folder": "rust009", "tint": Color(0.46, 0.30, 0.215), "roughness": 0.88, "metallic": 0.12, "uv_scale": 0.45, "normal": 1.0,
		"edge_strength": 0.45, "edge_color": Color(0.24, 0.12, 0.065), "edge_roughness": 0.86, "streak_noise": true, "streak": 0.65,
		"streak_color": Color(0.20, 0.095, 0.045), "grime_color": Color(0.10, 0.055, 0.03), "grime_amount": 0.7, "variation": 0.2, "low_damp": 0.2,
	},
	"MAT_ShipDeck": {
		"layer": "plaster001", "layer_amount": 0.6, "layer_tint": Color(0.27, 0.31, 0.27), "layer_scale": 0.4, "layer_roughness": 0.75,
		"folder": "rust009", "tint": Color(0.46, 0.30, 0.215), "roughness": 0.88, "metallic": 0.12, "uv_scale": 0.45, "normal": 1.0,
		"edge_strength": 0.45, "edge_color": Color(0.24, 0.12, 0.065), "edge_roughness": 0.86, "streak_noise": true, "streak": 0.65,
		"streak_color": Color(0.20, 0.095, 0.045), "grime_color": Color(0.10, 0.055, 0.03), "grime_amount": 0.7, "variation": 0.2, "low_damp": 0.0,
	},
	"MAT_ShipWhite": {
		"layer": "plaster001", "layer_amount": 0.88, "layer_tint": Color(0.92, 0.89, 0.80), "layer_scale": 0.4, "layer_roughness": 0.5,
		"folder": "rust009", "tint": Color(0.46, 0.30, 0.215), "roughness": 0.88, "metallic": 0.12, "uv_scale": 0.45, "normal": 1.0,
		"edge_strength": 0.45, "edge_color": Color(0.24, 0.12, 0.065), "edge_roughness": 0.86, "streak_noise": true, "streak": 0.65,
		"streak_color": Color(0.20, 0.095, 0.045), "grime_color": Color(0.10, 0.055, 0.03), "grime_amount": 0.7, "variation": 0.2, "low_damp": 0.0,
	},
	"MAT_ShipVoid": {
		"folder": "concrete036", "tint": Color(0.015, 0.016, 0.017), "roughness": 0.95,
		"metallic": 0.0, "uv_scale": 0.4, "normal": 0.5, "rough_tex_mix": 0.3,
		"edge_color": Color(0.02, 0.02, 0.022), "edge_roughness": 0.95, "edge_metallic": 0.0,
		"grime_color": Color(0.01, 0.01, 0.012), "grime_amount": 0.2,
		"variation": 0.08, "clearcoat": 0.0,
	},
	"MAT_ContainerFrame": {
		"folder": "metal053c", "tint": Color(0.13, 0.145, 0.16), "roughness": 0.56,
		"metallic": 0.60, "uv_scale": 0.75, "normal": 0.95, "rough_tex_mix": 0.82,
		"use_metal_tex": true,
		"edge_color": Color(0.40, 0.22, 0.13), "edge_roughness": 0.74, "edge_metallic": 0.3,
		"grime_color": Color(0.07, 0.04, 0.025), "grime_amount": 0.72,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_ContainerBlue": {
		"layer": "plaster001", "layer_amount": 0.83, "layer_tint": Color(0.13, 0.27, 0.42), "layer_scale": 0.5, "layer_roughness": 0.58,
		"folder": "rust009", "tint": Color(0.46, 0.30, 0.215), "roughness": 0.88, "metallic": 0.12, "uv_scale": 0.45, "normal": 1.0,
		"edge_strength": 0.45, "edge_color": Color(0.24, 0.12, 0.065), "edge_roughness": 0.86, "streak_noise": true, "streak": 0.65,
		"streak_color": Color(0.20, 0.095, 0.045), "grime_color": Color(0.10, 0.055, 0.03), "grime_amount": 0.7, "variation": 0.2, "low_damp": 0.3,
	},
	"MAT_ContainerOrange": {
		"layer": "plaster001", "layer_amount": 0.83, "layer_tint": Color(0.72, 0.31, 0.12), "layer_scale": 0.5, "layer_roughness": 0.58,
		"folder": "rust009", "tint": Color(0.46, 0.30, 0.215), "roughness": 0.88, "metallic": 0.12, "uv_scale": 0.45, "normal": 1.0,
		"edge_strength": 0.45, "edge_color": Color(0.24, 0.12, 0.065), "edge_roughness": 0.86, "streak_noise": true, "streak": 0.65,
		"streak_color": Color(0.20, 0.095, 0.045), "grime_color": Color(0.10, 0.055, 0.03), "grime_amount": 0.7, "variation": 0.2, "low_damp": 0.3,
	},
	"MAT_ContainerGreen": {
		"layer": "plaster001", "layer_amount": 0.83, "layer_tint": Color(0.16, 0.32, 0.22), "layer_scale": 0.5, "layer_roughness": 0.58,
		"folder": "rust009", "tint": Color(0.46, 0.30, 0.215), "roughness": 0.88, "metallic": 0.12, "uv_scale": 0.45, "normal": 1.0,
		"edge_strength": 0.45, "edge_color": Color(0.24, 0.12, 0.065), "edge_roughness": 0.86, "streak_noise": true, "streak": 0.65,
		"streak_color": Color(0.20, 0.095, 0.045), "grime_color": Color(0.10, 0.055, 0.03), "grime_amount": 0.7, "variation": 0.2, "low_damp": 0.3,
	},
	"MAT_ContainerWhite": {
		"layer": "plaster001", "layer_amount": 0.85, "layer_tint": Color(0.82, 0.79, 0.70), "layer_scale": 0.5, "layer_roughness": 0.55,
		"folder": "rust009", "tint": Color(0.46, 0.30, 0.215), "roughness": 0.88, "metallic": 0.12, "uv_scale": 0.45, "normal": 1.0,
		"edge_strength": 0.45, "edge_color": Color(0.24, 0.12, 0.065), "edge_roughness": 0.86, "streak_noise": true, "streak": 0.65,
		"streak_color": Color(0.20, 0.095, 0.045), "grime_color": Color(0.10, 0.055, 0.03), "grime_amount": 0.7, "variation": 0.2, "low_damp": 0.3,
	},
	"MAT_BoatOrange": {
		"folder": "wood066", "tint": Color(0.66, 0.25, 0.09), "roughness": 0.66,
		"metallic": 0.12, "uv_scale": 0.60, "normal": 0.70, "rough_tex_mix": 0.52,
		"edge_color": Color(0.34, 0.20, 0.12), "edge_roughness": 0.78, "edge_metallic": 0.2,
		"grime_color": Color(0.08, 0.045, 0.025), "grime_amount": 0.80,
		"variation": 0.18, "clearcoat": 0.10, "clearcoat_roughness": 0.35,
	},
	"MAT_MooringRope": {
		"folder": "fabric030", "tint": Color(0.48, 0.39, 0.26), "roughness": 0.95,
		"metallic": 0.0, "uv_scale": 1.8, "normal": 1.15, "rough_tex_mix": 0.82,
		"edge_color": Color(0.56, 0.46, 0.31), "edge_roughness": 0.92, "edge_metallic": 0.0,
		"grime_color": Color(0.11, 0.085, 0.05), "grime_amount": 0.68,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_Tarp": {
		"folder": "fabric019", "tint": Color(0.60, 0.545, 0.43), "roughness": 0.96,
		"metallic": 0.0, "uv_scale": 1.6, "normal": 1.15, "rough_tex_mix": 0.84,
		"edge_color": Color(0.58, 0.50, 0.36), "edge_roughness": 0.95, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.09, 0.055), "grime_amount": 0.68,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_DriftWood": {
		"folder": "wood066", "tint": Color(0.56, 0.54, 0.57), "roughness": 0.88,
		"metallic": 0.0, "uv_scale": 0.85, "normal": 1.15, "rough_tex_mix": 0.82,
		"edge_color": Color(0.58, 0.52, 0.41), "edge_roughness": 0.86, "edge_metallic": 0.0,
		"grime_color": Color(0.09, 0.08, 0.055), "grime_amount": 0.62,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_DriftWoodDark": {
		"folder": "wood066", "tint": Color(0.33, 0.29, 0.285), "roughness": 0.80,
		"metallic": 0.0, "uv_scale": 0.85, "normal": 1.20, "rough_tex_mix": 0.84,
		"edge_color": Color(0.36, 0.30, 0.22), "edge_roughness": 0.78, "edge_metallic": 0.0,
		"grime_color": Color(0.035, 0.028, 0.02), "grime_amount": 0.66,
		"variation": 0.20, "clearcoat": 0.0,
	},
	"MAT_PineBark": {
		"folder": "wood060", "tint": Color(0.21, 0.15, 0.10), "roughness": 0.90,
		"metallic": 0.0, "uv_scale": 1.0, "normal": 1.45, "rough_tex_mix": 0.86,
		"edge_color": Color(0.34, 0.25, 0.16), "edge_roughness": 0.86, "edge_metallic": 0.0,
		"grime_color": Color(0.04, 0.032, 0.022), "grime_amount": 0.66,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_PineNeedles": {
		"folder": "fabric030", "tint": Color(0.10, 0.19, 0.075), "roughness": 0.80,
		"metallic": 0.0, "uv_scale": 1.7, "normal": 0.95, "rough_tex_mix": 0.72,
		"edge_color": Color(0.22, 0.30, 0.11), "edge_roughness": 0.74, "edge_metallic": 0.0,
		"grime_color": Color(0.025, 0.04, 0.018), "grime_amount": 0.55,
		"variation": 0.24, "clearcoat": 0.0,
	},
	"MAT_DuneGrass": {
		"folder": "fabric030", "tint": Color(0.70, 0.62, 0.40), "roughness": 0.92,
		"metallic": 0.0, "uv_scale": 1.6, "normal": 1.0, "rough_tex_mix": 0.78,
		"edge_color": Color(0.65, 0.57, 0.34), "edge_roughness": 0.88, "edge_metallic": 0.0,
		"grime_color": Color(0.11, 0.095, 0.05), "grime_amount": 0.52,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_ConcreteWet": {
		"folder": "concrete042a", "tint": Color(0.30, 0.33, 0.30), "roughness": 0.38,
		"metallic": 0.0, "uv_scale": 0.55, "normal": 1.25, "rough_tex_mix": 0.5,
		"edge_color": Color(0.50, 0.52, 0.47), "edge_roughness": 0.5, "edge_metallic": 0.0,
		"grime_color": Color(0.03, 0.05, 0.035), "grime_amount": 0.9,
		"variation": 0.24, "clearcoat": 0.28, "clearcoat_roughness": 0.12,
	},
	"MAT_ConcreteSpalled": {
		"folder": "concrete034", "tint": Color(0.66, 0.63, 0.57), "roughness": 0.95,
		"metallic": 0.0, "uv_scale": 0.6, "normal": 1.6, "rough_tex_mix": 0.85,
		"edge_color": Color(0.78, 0.74, 0.66), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.06, 0.05, 0.04), "grime_amount": 0.6,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_ScreenFabric": {
		"folder": "fabric019", "tint": Color(0.38, 0.52, 0.50), "roughness": 0.95,
		"metallic": 0.0, "uv_scale": 1.6, "normal": 0.8, "rough_tex_mix": 0.78,
		"edge_color": Color(0.48, 0.60, 0.58), "edge_roughness": 0.95, "edge_metallic": 0.0,
		"grime_color": Color(0.06, 0.065, 0.05), "grime_amount": 0.65,
		"variation": 0.15, "clearcoat": 0.0,
	},
	"MAT_YellowPaint": {
		"folder": "paintedplaster017", "tint": Color(0.78, 0.60, 0.16), "roughness": 0.55,
		"metallic": 0.0, "uv_scale": 0.8, "normal": 0.7, "rough_tex_mix": 0.62,
		"edge_color": Color(0.25, 0.20, 0.12), "edge_roughness": 0.8, "edge_metallic": 0.0,
		"grime_color": Color(0.05, 0.045, 0.03), "grime_amount": 0.75,
		"variation": 0.20, "clearcoat": 0.04, "clearcoat_roughness": 0.3,
	},
	"MAT_StainedSteel": {
		"folder": "metal053c", "tint": Color(0.32, 0.34, 0.33), "roughness": 0.55,
		"metallic": 0.8, "uv_scale": 1.0, "normal": 0.9, "rough_tex_mix": 0.75,
		"use_metal_tex": true,
		"edge_color": Color(0.55, 0.56, 0.52), "edge_roughness": 0.35, "edge_metallic": 0.9,
		"grime_color": Color(0.07, 0.045, 0.025), "grime_amount": 0.7,
		"variation": 0.18, "clearcoat": 0.0,
	},
	# Paleta del Camp dels Vàndalos (fusta, ferralla, roba i droga).
	"MAT_ScrapCorrugated": {
		"layer": "plaster001", "layer_amount": 0.60, "layer_tint": Color(0.40, 0.40, 0.385), "layer_scale": 0.55, "layer_roughness": 0.52,
		"folder": "rust009", "tint": Color(0.44, 0.30, 0.215), "roughness": 0.86, "metallic": 0.15, "uv_scale": 1.0, "normal": 1.5,
		"edge_strength": 0.4, "edge_color": Color(0.25, 0.135, 0.075), "edge_roughness": 0.86, "streak_noise": true, "streak": 0.7,
		"streak_color": Color(0.20, 0.10, 0.05), "grime_color": Color(0.09, 0.055, 0.035), "grime_amount": 0.75, "variation": 0.25, "low_damp": 0.3,
	},
	"MAT_CampIron": {
		"folder": "metal053c", "tint": Color(0.13, 0.105, 0.088), "roughness": 0.72,
		"metallic": 0.45, "uv_scale": 1.75, "normal": 1.65, "rough_tex_mix": 0.9,
		"use_metal_tex": true,
		"edge_color": Color(0.36, 0.31, 0.25), "edge_roughness": 0.5, "edge_metallic": 0.55,
		"grime_color": Color(0.022, 0.016, 0.012), "grime_amount": 0.95,
		"rust": 0.9, "rust_color": Color(0.22, 0.075, 0.028),
		"variation": 0.32, "clearcoat": 0.0,
		"detail": 0.48, "detail_normal": 0.66, "macro": 0.34,
	},
	"MAT_CampBark": {
		"edge_strength": 0.3,
		"folder": "wood051", "tint": Color(0.265, 0.220, 0.165), "roughness": 0.96,
		"metallic": 0.0, "uv_scale": 1.1, "normal": 2.35, "rough_tex_mix": 0.92,
		"edge_color": Color(0.31, 0.265, 0.205), "edge_roughness": 0.90, "edge_metallic": 0.0,
		"grime_color": Color(0.018, 0.015, 0.012), "grime_amount": 0.85,
		"detail": 0.55, "detail_normal": 0.72, "macro": 0.38, "macro_scale": 0.37,
		"variation": 0.36, "clearcoat": 0.0,
		"streak": 0.72, "streak_color": Color(0.022, 0.020, 0.016),
		"low_damp": 0.46, "low_damp_height": 1.05,
	},
	"MAT_CampHorn": {
		"edge_strength": 0.4,
		"folder": "plaster007", "tint": Color(0.28, 0.23, 0.17), "roughness": 0.54,
		"metallic": 0.0, "uv_scale": 1.9, "normal": 1.45, "rough_tex_mix": 0.84,
		"edge_color": Color(0.58, 0.50, 0.37), "edge_roughness": 0.42, "edge_metallic": 0.0,
		"grime_color": Color(0.035, 0.025, 0.016), "grime_amount": 0.95,
		"detail": 0.46, "detail_normal": 0.58, "macro": 0.34,
		"variation": 0.36, "clearcoat": 0.04, "clearcoat_roughness": 0.4,
		"streak": 0.62, "streak_color": Color(0.035, 0.027, 0.018),
		"low_damp": 0.16,
	},
	# Fustes i teles pròpies del camp: teixit i gra visible de prop, humitat
	# baixa i brutícia a les vores. Els vells MAT_VandalRed/MAT_Tarp* queden
	# per compatibilitat, però el kit nou fa servir aquests.
	"MAT_CampWood": {
		"edge_strength": 0.35,
		"folder": "wood066", "tint": Color(0.345, 0.285, 0.212), "roughness": 0.92,
		"metallic": 0.0, "uv_scale": 0.90, "normal": 1.95, "rough_tex_mix": 0.90,
		"edge_color": Color(0.40, 0.335, 0.255), "edge_roughness": 0.84, "edge_metallic": 0.0,
		"grime_color": Color(0.04, 0.03, 0.02), "grime_amount": 0.75,
		"detail": 0.46, "detail_normal": 0.60, "macro": 0.32, "macro_scale": 0.31,
		"variation": 0.28, "clearcoat": 0.0,
		"streak": 0.62, "streak_color": Color(0.038, 0.032, 0.024),
		"low_damp": 0.42, "low_damp_height": 1.05,
	},
	"MAT_CampWoodDark": {
		"edge_strength": 0.35,
		"folder": "wood051", "tint": Color(0.215, 0.170, 0.122), "roughness": 0.94,
		"metallic": 0.0, "uv_scale": 1.0, "normal": 2.05, "rough_tex_mix": 0.90,
		"edge_color": Color(0.29, 0.235, 0.17), "edge_roughness": 0.86, "edge_metallic": 0.0,
		"grime_color": Color(0.022, 0.017, 0.012), "grime_amount": 0.8,
		"detail": 0.48, "detail_normal": 0.62, "macro": 0.34, "macro_scale": 0.33,
		"variation": 0.30, "clearcoat": 0.0,
		"streak": 0.66, "streak_color": Color(0.025, 0.021, 0.016),
		"low_damp": 0.45, "low_damp_height": 1.05,
	},
	"MAT_CampTarp": {
		"folder": "fabric030", "tint": Color(0.42, 0.37, 0.26), "roughness": 0.96,
		"metallic": 0.0, "uv_scale": 2.6, "normal": 1.35, "rough_tex_mix": 0.88,
		"edge_color": Color(0.58, 0.52, 0.37), "edge_roughness": 0.93, "edge_metallic": 0.0,
		"grime_color": Color(0.075, 0.06, 0.038), "grime_amount": 0.84,
		"detail": 0.42, "detail_normal": 0.5, "macro": 0.25,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_CampTarpPatch": {
		"folder": "fabric019", "tint": Color(0.23, 0.28, 0.185), "roughness": 0.96,
		"metallic": 0.0, "uv_scale": 2.5, "normal": 1.3, "rough_tex_mix": 0.88,
		"edge_color": Color(0.39, 0.43, 0.29), "edge_roughness": 0.93, "edge_metallic": 0.0,
		"grime_color": Color(0.05, 0.05, 0.03), "grime_amount": 0.86,
		"detail": 0.42, "detail_normal": 0.5, "macro": 0.25,
		"variation": 0.24, "clearcoat": 0.0,
	},
	"MAT_CampTarpDark": {
		"folder": "fabric030", "tint": Color(0.21, 0.185, 0.13), "roughness": 0.96,
		"metallic": 0.0, "uv_scale": 2.8, "normal": 1.35, "rough_tex_mix": 0.88,
		"edge_color": Color(0.39, 0.34, 0.24), "edge_roughness": 0.93, "edge_metallic": 0.0,
		"grime_color": Color(0.04, 0.032, 0.022), "grime_amount": 0.88,
		"detail": 0.42, "detail_normal": 0.5, "macro": 0.26,
		"variation": 0.24, "clearcoat": 0.0,
	},
	"MAT_CampClothRed": {
		"folder": "fabric030", "tint": Color(0.27, 0.046, 0.034), "roughness": 0.94,
		"metallic": 0.0, "uv_scale": 2.9, "normal": 1.55, "rough_tex_mix": 0.88,
		"edge_color": Color(0.31, 0.10, 0.07), "edge_roughness": 0.92, "edge_metallic": 0.0,
		"grime_color": Color(0.035, 0.016, 0.011), "grime_amount": 0.88,
		"detail": 0.44, "detail_normal": 0.55, "macro": 0.26,
		"variation": 0.28, "clearcoat": 0.0,
		"streak": 0.34, "streak_color": Color(0.04, 0.022, 0.016),
	},
	"MAT_CampClothDark": {
		"folder": "fabric019", "tint": Color(0.20, 0.065, 0.05), "roughness": 0.94,
		"metallic": 0.0, "uv_scale": 3.0, "normal": 1.55, "rough_tex_mix": 0.88,
		"edge_color": Color(0.35, 0.14, 0.10), "edge_roughness": 0.92, "edge_metallic": 0.0,
		"grime_color": Color(0.026, 0.015, 0.011), "grime_amount": 0.90,
		"detail": 0.44, "detail_normal": 0.55, "macro": 0.26,
		"variation": 0.26, "clearcoat": 0.0,
		"streak": 0.34, "streak_color": Color(0.03, 0.016, 0.012),
	},
	"MAT_VandalPaint": {
		"folder": "paintedplaster016", "tint": Color(0.43, 0.055, 0.038), "roughness": 0.62,
		"metallic": 0.15, "uv_scale": 1.1, "normal": 0.75, "rough_tex_mix": 0.7,
		"edge_color": Color(0.62, 0.28, 0.14), "edge_roughness": 0.55, "edge_metallic": 0.2,
		"grime_color": Color(0.06, 0.025, 0.015), "grime_amount": 0.78,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_VandalRed": {
		"folder": "fabric030", "tint": Color(0.25, 0.048, 0.036), "roughness": 0.88,
		"metallic": 0.0, "uv_scale": 2.6, "normal": 1.3, "rough_tex_mix": 0.82,
		"edge_color": Color(0.29, 0.085, 0.06), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.045, 0.018, 0.013), "grime_amount": 0.74,
		"variation": 0.2, "clearcoat": 0.0,
	},
	"MAT_VandalBone": {
		"edge_strength": 0.35,
		"folder": "plaster007", "tint": Color(0.66, 0.595, 0.455), "roughness": 0.74,
		"metallic": 0.0, "uv_scale": 2.15, "normal": 1.65, "rough_tex_mix": 0.86,
		"edge_color": Color(0.72, 0.66, 0.52), "edge_roughness": 0.68, "edge_metallic": 0.0,
		"grime_color": Color(0.055, 0.038, 0.020), "grime_amount": 0.72,
		"detail": 0.55, "detail_normal": 0.68, "macro": 0.36, "macro_scale": 0.42,
		"variation": 0.34, "clearcoat": 0.0,
		"streak": 0.58, "streak_color": Color(0.075, 0.052, 0.028),
		"low_damp": 0.24,
	},
	"MAT_VandalTeeth": {
		"folder": "plaster003", "tint": Color(0.72, 0.64, 0.48), "roughness": 0.48,
		"metallic": 0.0, "uv_scale": 4.6, "normal": 0.55, "rough_tex_mix": 0.55,
		"edge_color": Color(0.86, 0.79, 0.61), "edge_roughness": 0.38, "edge_metallic": 0.0,
		"grime_color": Color(0.14, 0.085, 0.035), "grime_amount": 0.78,
		"detail": 0.28, "detail_normal": 0.32, "macro": 0.20,
		"variation": 0.30, "clearcoat": 0.06, "clearcoat_roughness": 0.35,
		"streak": 0.30, "streak_color": Color(0.12, 0.075, 0.03),
		"low_damp": 0.10,
	},
	"MAT_RubberTire": {
		"folder": "rubber004", "tint": Color(0.035, 0.035, 0.038), "roughness": 0.95,
		"metallic": 0.0, "uv_scale": 0.75, "normal": 1.0, "rough_tex_mix": 0.8,
		"edge_color": Color(0.10, 0.10, 0.10), "edge_roughness": 0.92, "edge_metallic": 0.0,
		"grime_color": Color(0.085, 0.06, 0.035), "grime_amount": 0.8,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_VandalPlastic": {
		"folder": "paintedplaster017", "tint": Color(0.70, 0.68, 0.60), "roughness": 0.42,
		"metallic": 0.0, "uv_scale": 1.25, "normal": 0.3, "rough_tex_mix": 0.45,
		"edge_color": Color(0.78, 0.76, 0.68), "edge_roughness": 0.38, "edge_metallic": 0.0,
		"grime_color": Color(0.16, 0.14, 0.09), "grime_amount": 0.58,
		"variation": 0.1, "clearcoat": 0.08, "clearcoat_roughness": 0.3,
	},
	"MAT_FuelBlue": {
		"folder": "metal046a", "tint": Color(0.12, 0.24, 0.38), "roughness": 0.50,
		"metallic": 0.48, "uv_scale": 0.85, "normal": 0.7, "rough_tex_mix": 0.72,
		"use_metal_tex": true,
		"edge_color": Color(0.42, 0.46, 0.48), "edge_roughness": 0.36, "edge_metallic": 0.7,
		"grime_color": Color(0.06, 0.04, 0.025), "grime_amount": 0.8,
		"variation": 0.2, "clearcoat": 0.0,
	},
	"MAT_CampDark": {
		"folder": "concrete036", "tint": Color(0.045, 0.041, 0.036), "roughness": 0.9,
		"metallic": 0.0, "uv_scale": 0.4, "normal": 0.8, "rough_tex_mix": 0.7,
		"edge_color": Color(0.14, 0.13, 0.11), "edge_roughness": 0.86, "edge_metallic": 0.0,
		"grime_color": Color(0.02, 0.018, 0.015), "grime_amount": 0.5,
		"variation": 0.25, "clearcoat": 0.0,
	},
	"MAT_TarpPatch": {
		"folder": "fabric030", "tint": Color(0.20, 0.22, 0.15), "roughness": 0.96,
		"metallic": 0.0, "uv_scale": 1.5, "normal": 1.15, "rough_tex_mix": 0.84,
		"edge_color": Color(0.30, 0.31, 0.22), "edge_roughness": 0.95, "edge_metallic": 0.0,
		"grime_color": Color(0.05, 0.045, 0.03), "grime_amount": 0.78,
		"variation": 0.2, "clearcoat": 0.0,
	},
	"MAT_TarpRed": {
		"folder": "fabric030", "tint": Color(0.30, 0.085, 0.055), "roughness": 0.95,
		"metallic": 0.0, "uv_scale": 1.5, "normal": 1.15, "rough_tex_mix": 0.84,
		"edge_color": Color(0.42, 0.16, 0.10), "edge_roughness": 0.92, "edge_metallic": 0.0,
		"grime_color": Color(0.055, 0.028, 0.02), "grime_amount": 0.8,
		"variation": 0.22, "clearcoat": 0.0,
	},
}

static var _shader: Shader
static var _cache: Dictionary = {}
static var _tex_cache: Dictionary = {}


static func _load_tex(folder: String, slot: String) -> Texture2D:
	var path := TEX_ROOT + folder + "/" + folder + "_" + slot + ".jpg"
	var cached: Texture2D = _tex_cache.get(path)
	if cached != null:
		return cached
	if not ResourceLoader.exists(path):
		return null
	var tex := load(path) as Texture2D
	if tex != null:
		_tex_cache[path] = tex
	return tex


static func get_material(mat_name: String) -> Material:
	if _cache.has(mat_name):
		return _cache[mat_name]
	var made := _make_material(mat_name)
	if made != null:
		SurfaceLift.apply_named(made, mat_name)
		_cache[mat_name] = made
	return made


static func _make_material(mat_name: String) -> Material:
	if FurnitureMaterialLibrary.has_material(mat_name):
		return FurnitureMaterialLibrary.make(mat_name)
	if CoastMaterialLibrary.has_material(mat_name):
		return CoastMaterialLibrary.make(mat_name)
	if CampMaterialLibrary.has_material(mat_name):
		return CampMaterialLibrary.make(mat_name)
	match mat_name:
		"MAT_Glow":
			var glow := StandardMaterial3D.new()
			glow.resource_name = mat_name
			glow.albedo_color = Color(1.0, 0.70, 0.32)
			glow.roughness = 0.35
			glow.emission_enabled = true
			glow.emission = Color(1.0, 0.68, 0.30)
			glow.emission_energy_multiplier = 2.6
			return glow
		"MAT_GlassFrosted":
			var frosted := StandardMaterial3D.new()
			frosted.resource_name = mat_name
			frosted.albedo_color = Color(0.78, 0.68, 0.50)
			frosted.roughness = 0.38
			frosted.emission_enabled = true
			frosted.emission = Color(1.0, 0.68, 0.32)
			frosted.emission_energy_multiplier = 0.75
			frosted.rim_enabled = true
			frosted.rim = 0.35
			frosted.clearcoat_enabled = true
			frosted.clearcoat = 0.3
			return frosted
		"MAT_GlassWindow":
			var win := GlassMaterial.window(Color(0.12, 0.15, 0.16))
			win.resource_name = mat_name
			return win
		"MAT_ScreenGreen":
			var scr := StandardMaterial3D.new()
			scr.resource_name = mat_name
			scr.albedo_color = Color(0.04, 0.16, 0.12)
			scr.roughness = 0.2
			scr.emission_enabled = true
			scr.emission = Color(0.20, 0.78, 0.52)
			scr.emission_energy_multiplier = 1.8
			return scr
		"MAT_RedLight":
			var red := StandardMaterial3D.new()
			red.resource_name = mat_name
			red.albedo_color = Color(0.35, 0.03, 0.02)
			red.roughness = 0.35
			red.emission_enabled = true
			red.emission = Color(1.0, 0.12, 0.06)
			red.emission_energy_multiplier = 3.0
			return red
		"MAT_ColdLight":
			var cold := StandardMaterial3D.new()
			cold.resource_name = mat_name
			cold.albedo_color = Color(0.65, 0.75, 0.72)
			cold.roughness = 0.3
			cold.emission_enabled = true
			cold.emission = Color(0.74, 0.88, 0.84)
			cold.emission_energy_multiplier = 2.2
			return cold
		"MAT_WarmLight":
			var warm := StandardMaterial3D.new()
			warm.resource_name = mat_name
			warm.albedo_color = Color(0.95, 0.72, 0.40)
			warm.roughness = 0.28
			warm.emission_enabled = true
			warm.emission = Color(1.0, 0.72, 0.38)
			warm.emission_energy_multiplier = 2.4
			return warm
		"MAT_ScreenAmber":
			var amber := StandardMaterial3D.new()
			amber.resource_name = mat_name
			amber.albedo_color = Color(0.14, 0.09, 0.03)
			amber.roughness = 0.22
			amber.emission_enabled = true
			amber.emission = Color(1.0, 0.58, 0.16)
			amber.emission_energy_multiplier = 1.6
			return amber
		"MAT_ChurchFlame":
			var flame := StandardMaterial3D.new()
			flame.resource_name = mat_name
			flame.albedo_color = Color(1.0, 0.62, 0.22)
			flame.roughness = 0.35
			flame.emission_enabled = true
			flame.emission = Color(1.0, 0.60, 0.20)
			flame.emission_energy_multiplier = 3.2
			return flame
		"MAT_ChurchLampWarm":
			var lamp := StandardMaterial3D.new()
			lamp.resource_name = mat_name
			lamp.albedo_color = Color(0.82, 0.66, 0.42)
			lamp.roughness = 0.34
			lamp.emission_enabled = true
			lamp.emission = Color(1.0, 0.72, 0.38)
			lamp.emission_energy_multiplier = 1.9
			lamp.rim_enabled = true
			lamp.rim = 0.3
			lamp.clearcoat_enabled = true
			lamp.clearcoat = 0.25
			return lamp
		"MAT_ChurchGlassBlue":
			var gblue := StandardMaterial3D.new()
			gblue.resource_name = mat_name
			gblue.albedo_color = Color(0.06, 0.14, 0.38)
			gblue.roughness = 0.18
			gblue.metallic = 0.06
			gblue.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
			gblue.emission_enabled = true
			gblue.emission = Color(0.10, 0.24, 0.62)
			gblue.emission_energy_multiplier = 1.15
			gblue.clearcoat_enabled = true
			gblue.clearcoat = 0.35
			gblue.clearcoat_roughness = 0.12
			return gblue
		"MAT_ChurchGlassAmber":
			var gamb := StandardMaterial3D.new()
			gamb.resource_name = mat_name
			gamb.albedo_color = Color(0.42, 0.22, 0.05)
			gamb.roughness = 0.18
			gamb.metallic = 0.06
			gamb.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
			gamb.emission_enabled = true
			gamb.emission = Color(0.95, 0.58, 0.16)
			gamb.emission_energy_multiplier = 1.05
			gamb.clearcoat_enabled = true
			gamb.clearcoat = 0.35
			gamb.clearcoat_roughness = 0.12
			return gamb
		"MAT_ChurchGlassRed":
			var gred := StandardMaterial3D.new()
			gred.resource_name = mat_name
			gred.albedo_color = Color(0.38, 0.045, 0.035)
			gred.roughness = 0.18
			gred.metallic = 0.06
			gred.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
			gred.emission_enabled = true
			gred.emission = Color(0.90, 0.12, 0.08)
			gred.emission_energy_multiplier = 1.45
			gred.clearcoat_enabled = true
			gred.clearcoat = 0.35
			gred.clearcoat_roughness = 0.12
			return gred
		"MAT_ChurchWater":
			var water := StandardMaterial3D.new()
			water.resource_name = mat_name
			water.albedo_color = Color(0.025, 0.045, 0.045, 1.0)
			water.roughness = 0.05
			water.metallic = 0.25
			water.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
			water.clearcoat_enabled = true
			water.clearcoat = 0.7
			water.clearcoat_roughness = 0.04
			return water
		"MAT_BeaconLamp":
			var beacon := StandardMaterial3D.new()
			beacon.resource_name = mat_name
			beacon.albedo_color = Color(0.95, 0.75, 0.40)
			beacon.roughness = 0.30
			beacon.emission_enabled = true
			beacon.emission = Color(1.0, 0.74, 0.36)
			beacon.emission_energy_multiplier = 3.0
			return beacon
		"MAT_PorchLamp":
			var porch := StandardMaterial3D.new()
			porch.resource_name = mat_name
			porch.albedo_color = Color(0.95, 0.68, 0.36)
			porch.roughness = 0.32
			porch.emission_enabled = true
			porch.emission = Color(1.0, 0.68, 0.34)
			porch.emission_energy_multiplier = 2.2
			return porch
		"MAT_CampfireFlame":
			var flame := StandardMaterial3D.new()
			flame.resource_name = mat_name
			flame.albedo_color = Color(0.90, 0.26, 0.04)
			flame.roughness = 0.42
			flame.emission_enabled = true
			flame.emission = Color(1.0, 0.30, 0.05)
			flame.emission_energy_multiplier = 1.25
			return flame
		"MAT_Ember":
			var ember := StandardMaterial3D.new()
			ember.resource_name = mat_name
			ember.albedo_color = Color(0.85, 0.20, 0.04)
			ember.roughness = 0.40
			ember.emission_enabled = true
			ember.emission = Color(1.0, 0.24, 0.05)
			ember.emission_energy_multiplier = 1.6
			return ember
		"MAT_GlassDirty":
			var glass := GlassMaterial.make(Color(0.24, 0.31, 0.29, 0.42), 0.7)
			glass.resource_name = mat_name
			return glass
		"MAT_DrugGlass":
			# Vidre d'ampolla i xeringa del laboratori: translúcid i verdós.
			var drug_glass := StandardMaterial3D.new()
			drug_glass.resource_name = mat_name
			drug_glass.albedo_color = Color(0.30, 0.40, 0.26, 0.70)
			drug_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			drug_glass.roughness = 0.10
			drug_glass.metallic = 0.12
			drug_glass.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
			drug_glass.cull_mode = BaseMaterial3D.CULL_DISABLED
			drug_glass.emission_enabled = true
			drug_glass.emission = Color(0.22, 0.44, 0.18)
			drug_glass.emission_energy_multiplier = 0.14
			drug_glass.clearcoat_enabled = true
			drug_glass.clearcoat = 0.6
			drug_glass.clearcoat_roughness = 0.06
			return drug_glass
		"MAT_DrugResidue":
			# Residu i bombeta de la droga: verd tòxic que brilla en la penombra.
			var residue := StandardMaterial3D.new()
			residue.resource_name = mat_name
			residue.albedo_color = Color(0.30, 0.66, 0.24)
			residue.roughness = 0.28
			residue.emission_enabled = true
			residue.emission = Color(0.34, 0.86, 0.27)
			residue.emission_energy_multiplier = 1.55
			residue.rim_enabled = true
			residue.rim = 0.35
			return residue
	var def: Dictionary = DEFS.get(mat_name, {})
	if def.is_empty():
		return null
	return PbrShaderMaterial.make(mat_name, def)
