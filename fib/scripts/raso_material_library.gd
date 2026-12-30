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
	# Cotxe de la zona pilot (la pintura és a CAR_PAINTS, amb shader propi).
	"MAT_CarChrome": {
		"folder": "metal009", "tint": Color(0.62, 0.60, 0.56), "roughness": 0.38,
		"metallic": 0.85, "uv_scale": 1.6, "normal": 0.8, "rough_tex_mix": 0.7,
		"use_metal_tex": true,
		"edge_color": Color(0.55, 0.52, 0.47), "edge_roughness": 0.3, "edge_metallic": 0.9,
		"grime_color": Color(0.16, 0.08, 0.04), "grime_amount": 0.85,
		"variation": 0.2, "clearcoat": 0.0,
	},
	"MAT_CarSteel": {
		"folder": "rust009", "tint": Color(0.80, 0.62, 0.50), "roughness": 0.85,
		"metallic": 0.2, "uv_scale": 1.8, "normal": 1.1, "rough_tex_mix": 0.7,
		"use_metal_tex": true,
		"edge_color": Color(0.40, 0.30, 0.24), "edge_roughness": 0.7, "edge_metallic": 0.4,
		"grime_color": Color(0.07, 0.045, 0.03), "grime_amount": 0.8,
		"variation": 0.2, "clearcoat": 0.0,
	},
	"MAT_CarSeat": {
		"folder": "leather027", "tint": Color(0.27, 0.17, 0.12), "roughness": 0.78,
		"metallic": 0.0, "uv_scale": 2.2, "normal": 1.1, "rough_tex_mix": 0.7,
		"edge_color": Color(0.40, 0.30, 0.21), "edge_roughness": 0.8, "edge_metallic": 0.0,
		"grime_color": Color(0.16, 0.13, 0.09), "grime_amount": 0.8,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_CarLens": {
		"folder": "paintedplaster017", "tint": Color(0.62, 0.62, 0.56), "roughness": 0.16,
		"metallic": 0.0, "uv_scale": 2.0, "normal": 0.15, "rough_tex_mix": 0.7,
		"edge_color": Color(0.5, 0.48, 0.42), "edge_roughness": 0.3, "edge_metallic": 0.0,
		"grime_color": Color(0.20, 0.17, 0.12), "grime_amount": 0.7,
		"variation": 0.15, "clearcoat": 0.0,
	},
	"MAT_CarAmber": {
		"folder": "paintedplaster017", "tint": Color(0.62, 0.27, 0.06), "roughness": 0.3,
		"metallic": 0.0, "uv_scale": 2.0, "normal": 0.15, "rough_tex_mix": 0.7,
		"edge_color": Color(0.6, 0.35, 0.15), "edge_roughness": 0.4, "edge_metallic": 0.0,
		"grime_color": Color(0.16, 0.11, 0.07), "grime_amount": 0.7,
		"variation": 0.15, "clearcoat": 0.0,
	},
	"MAT_CarTail": {
		"folder": "paintedplaster017", "tint": Color(0.42, 0.05, 0.04), "roughness": 0.3,
		"metallic": 0.0, "uv_scale": 2.0, "normal": 0.15, "rough_tex_mix": 0.7,
		"edge_color": Color(0.5, 0.15, 0.1), "edge_roughness": 0.4, "edge_metallic": 0.0,
		"grime_color": Color(0.14, 0.08, 0.05), "grime_amount": 0.7,
		"variation": 0.15, "clearcoat": 0.0,
	},
	"MAT_Rubber": {
		"folder": "rubber004", "tint": Color(0.075, 0.072, 0.068), "roughness": 0.95,
		"metallic": 0.0, "uv_scale": 1.6, "normal": 1.1, "rough_tex_mix": 0.7,
		"edge_color": Color(0.14, 0.13, 0.12), "edge_roughness": 0.92, "edge_metallic": 0.0,
		"grime_color": Color(0.20, 0.17, 0.12), "grime_amount": 0.75,
		"variation": 0.2, "clearcoat": 0.0,
	},
	# Mobiliari i façanes de la zona pilot.
	"MAT_LampPaint": {
		"folder": "metal053c", "tint": Color(0.34, 0.37, 0.34), "roughness": 0.62,
		"metallic": 0.3, "uv_scale": 1.2, "normal": 0.6, "rough_tex_mix": 0.7,
		"edge_color": Color(0.36, 0.22, 0.13), "edge_roughness": 0.75, "edge_metallic": 0.3,
		"grime_color": Color(0.12, 0.07, 0.04), "grime_amount": 0.75,
		"variation": 0.2, "clearcoat": 0.0,
	},
	"MAT_ShelterRoof": {
		"folder": "paintedplaster017", "tint": Color(0.55, 0.47, 0.30), "roughness": 0.6,
		"metallic": 0.0, "uv_scale": 0.8, "normal": 0.4, "rough_tex_mix": 0.7,
		"edge_color": Color(0.6, 0.55, 0.42), "edge_roughness": 0.6, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.08, 0.05), "grime_amount": 0.9,
		"variation": 0.25, "clearcoat": 0.0,
	},
	"MAT_ShelterPoster": {
		"folder": "paintedplaster016", "tint": Color(0.60, 0.58, 0.50), "roughness": 0.85,
		"metallic": 0.0, "uv_scale": 1.1, "normal": 0.5, "rough_tex_mix": 0.7,
		"edge_color": Color(0.62, 0.58, 0.48), "edge_roughness": 0.85, "edge_metallic": 0.0,
		"grime_color": Color(0.22, 0.17, 0.10), "grime_amount": 0.8,
		"variation": 0.28, "clearcoat": 0.0,
	},
	"MAT_ShutterWood": {
		"folder": "wood060", "tint": Color(0.42, 0.36, 0.27), "roughness": 0.82,
		"metallic": 0.0, "uv_scale": 1.4, "normal": 0.9, "rough_tex_mix": 0.7,
		"edge_color": Color(0.52, 0.45, 0.34), "edge_roughness": 0.85, "edge_metallic": 0.0,
		"grime_color": Color(0.09, 0.07, 0.05), "grime_amount": 0.8,
		"variation": 0.25, "clearcoat": 0.0,
	},
	"MAT_DownpipeZinc": {
		"folder": "metal046a", "tint": Color(0.40, 0.41, 0.40), "roughness": 0.6,
		"metallic": 0.45, "uv_scale": 1.2, "normal": 0.7, "rough_tex_mix": 0.7,
		"use_metal_tex": true,
		"edge_color": Color(0.45, 0.42, 0.38), "edge_roughness": 0.5, "edge_metallic": 0.5,
		"grime_color": Color(0.13, 0.08, 0.05), "grime_amount": 0.8,
		"variation": 0.2, "clearcoat": 0.0,
	},
	"MAT_BarkDead": {
		"folder": "wood060", "tint": Color(0.40, 0.36, 0.30), "roughness": 0.95,
		"metallic": 0.0, "uv_scale": 2.2, "normal": 1.6, "rough_tex_mix": 0.7,
		"edge_color": Color(0.50, 0.46, 0.39), "edge_roughness": 0.95, "edge_metallic": 0.0,
		"grime_color": Color(0.07, 0.06, 0.045), "grime_amount": 0.75,
		"variation": 0.25, "clearcoat": 0.0,
	},
	"MAT_FountainStone": {
		"folder": "concrete034", "tint": Color(0.50, 0.455, 0.37), "roughness": 0.86,
		"metallic": 0.0, "uv_scale": 0.7, "normal": 1.0, "rough_tex_mix": 0.7,
		"edge_color": Color(0.58, 0.53, 0.44), "edge_roughness": 0.86, "edge_metallic": 0.0,
		"grime_color": Color(0.12, 0.10, 0.06), "grime_amount": 1.0,
		"variation": 0.25, "clearcoat": 0.0,
	},
	"MAT_PoleWood": {
		"folder": "wood066", "tint": Color(0.24, 0.19, 0.14), "roughness": 0.92,
		"metallic": 0.0, "uv_scale": 1.3, "normal": 1.3, "rough_tex_mix": 0.7,
		"edge_color": Color(0.33, 0.27, 0.20), "edge_roughness": 0.92, "edge_metallic": 0.0,
		"grime_color": Color(0.03, 0.025, 0.02), "grime_amount": 0.7,
		"variation": 0.25, "clearcoat": 0.0,
	},
	# Parets d'El Raso: totxo amb l'arrebossat que encara s'aguanta.
	"MAT_TownWallCream": {
		"layer": "plaster001", "streak_noise": true, "layer_amount": 0.74, "layer_tint": Color(0.76, 0.69, 0.56), "layer_scale": 0.40,
		"folder": "bricks023", "tint": Color(0.60, 0.38, 0.29), "roughness": 0.92,
		"metallic": 0.0, "uv_scale": 0.70, "normal": 1.2, "rough_tex_mix": 0.8,
		"edge_color": Color(0.62, 0.42, 0.32), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.075, 0.05), "grime_amount": 0.7,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_TownWallOchre": {
		"layer": "plaster001", "streak_noise": true, "layer_amount": 0.70, "layer_tint": Color(0.72, 0.59, 0.43), "layer_scale": 0.40,
		"folder": "bricks023", "tint": Color(0.60, 0.38, 0.29), "roughness": 0.92,
		"metallic": 0.0, "uv_scale": 0.70, "normal": 1.2, "rough_tex_mix": 0.8,
		"edge_color": Color(0.62, 0.42, 0.32), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.075, 0.05), "grime_amount": 0.7,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_TownWallRose": {
		"layer": "plaster001", "streak_noise": true, "layer_amount": 0.72, "layer_tint": Color(0.69, 0.56, 0.49), "layer_scale": 0.40,
		"folder": "bricks023", "tint": Color(0.60, 0.38, 0.29), "roughness": 0.92,
		"metallic": 0.0, "uv_scale": 0.70, "normal": 1.2, "rough_tex_mix": 0.8,
		"edge_color": Color(0.62, 0.42, 0.32), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.075, 0.05), "grime_amount": 0.7,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_TownWallBrick": {
		"layer": "plaster001", "streak_noise": true, "layer_amount": 0.30, "layer_tint": Color(0.70, 0.64, 0.54), "layer_scale": 0.40,
		"folder": "bricks023", "tint": Color(0.60, 0.38, 0.29), "roughness": 0.92,
		"metallic": 0.0, "uv_scale": 0.70, "normal": 1.2, "rough_tex_mix": 0.8,
		"edge_color": Color(0.62, 0.42, 0.32), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.075, 0.05), "grime_amount": 0.7,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_TownWallWhite": {
		"layer": "plaster001", "streak_noise": true, "layer_amount": 0.83, "layer_tint": Color(0.82, 0.79, 0.71), "layer_scale": 0.40,
		"folder": "bricks023", "tint": Color(0.60, 0.42, 0.33), "roughness": 0.92,
		"metallic": 0.0, "uv_scale": 0.70, "normal": 1.2, "rough_tex_mix": 0.8,
		"edge_color": Color(0.64, 0.56, 0.46), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.08, 0.055), "grime_amount": 0.7,
		"variation": 0.2, "clearcoat": 0.0,
	},
	# Fusta pintada de portes, marcs i porticons: la pintura salta i surt la fusta.
	"MAT_JoineryGreen": {
		"layer": "paintedplaster017", "streak_noise": true, "layer_amount": 0.66, "layer_tint": Color(0.20, 0.33, 0.24), "layer_scale": 1.1,
		"folder": "wood060", "tint": Color(0.46, 0.36, 0.26), "roughness": 0.8,
		"metallic": 0.0, "uv_scale": 1.2, "normal": 1.1, "rough_tex_mix": 0.75,
		"edge_color": Color(0.44, 0.35, 0.26), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.06, 0.05, 0.035), "grime_amount": 0.85,
		"variation": 0.24, "clearcoat": 0.0,
	},
	"MAT_JoineryBlue": {
		"layer": "paintedplaster017", "streak_noise": true, "layer_amount": 0.66, "layer_tint": Color(0.20, 0.33, 0.42), "layer_scale": 1.1,
		"folder": "wood060", "tint": Color(0.46, 0.36, 0.26), "roughness": 0.8,
		"metallic": 0.0, "uv_scale": 1.2, "normal": 1.1, "rough_tex_mix": 0.75,
		"edge_color": Color(0.44, 0.35, 0.26), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.06, 0.05, 0.035), "grime_amount": 0.85,
		"variation": 0.24, "clearcoat": 0.0,
	},
	"MAT_JoineryBrown": {
		"layer": "paintedplaster017", "streak_noise": true, "layer_amount": 0.66, "layer_tint": Color(0.31, 0.18, 0.11), "layer_scale": 1.1,
		"folder": "wood060", "tint": Color(0.46, 0.36, 0.26), "roughness": 0.8,
		"metallic": 0.0, "uv_scale": 1.2, "normal": 1.1, "rough_tex_mix": 0.75,
		"edge_color": Color(0.44, 0.35, 0.26), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.06, 0.05, 0.035), "grime_amount": 0.85,
		"variation": 0.24, "clearcoat": 0.0,
	},
	"MAT_JoineryRed": {
		"layer": "paintedplaster017", "streak_noise": true, "layer_amount": 0.66, "layer_tint": Color(0.42, 0.15, 0.11), "layer_scale": 1.1,
		"folder": "wood060", "tint": Color(0.46, 0.36, 0.26), "roughness": 0.8,
		"metallic": 0.0, "uv_scale": 1.2, "normal": 1.1, "rough_tex_mix": 0.75,
		"edge_color": Color(0.44, 0.35, 0.26), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.06, 0.05, 0.035), "grime_amount": 0.85,
		"variation": 0.24, "clearcoat": 0.0,
	},
	"MAT_JoineryCream": {
		"layer": "paintedplaster017", "streak_noise": true, "layer_amount": 0.66, "layer_tint": Color(0.68, 0.62, 0.50), "layer_scale": 1.1,
		"folder": "wood060", "tint": Color(0.46, 0.36, 0.26), "roughness": 0.8,
		"metallic": 0.0, "uv_scale": 1.2, "normal": 1.1, "rough_tex_mix": 0.75,
		"edge_color": Color(0.44, 0.35, 0.26), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.06, 0.05, 0.035), "grime_amount": 0.85,
		"variation": 0.24, "clearcoat": 0.0,
	},
	"MAT_CivicBrick": {
		"streak_noise": true, "folder": "bricks023", "tint": Color(1.0, 0.76, 0.62), "roughness": 0.9,
		"edge_strength": 0.0,
		"metallic": 0.0, "uv_scale": 0.60, "normal": 0.5, "rough_tex_mix": 0.8,
		"edge_color": Color(0.66, 0.50, 0.40), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.20, 0.13, 0.10), "grime_amount": 0.45, "streak": 0.25,
		"variation": 0.26, "clearcoat": 0.0,
	},
	"MAT_SheetRusty": {
		"layer": "metal053c", "streak_noise": true, "layer_amount": 0.52, "layer_tint": Color(0.62, 0.68, 0.63), "layer_scale": 0.7,
		"folder": "rust009", "tint": Color(0.44, 0.35, 0.30), "roughness": 0.82,
		"metallic": 0.15, "uv_scale": 0.8, "normal": 0.8, "rough_tex_mix": 0.7,
		"edge_color": Color(0.40, 0.27, 0.19), "edge_roughness": 0.85, "edge_metallic": 0.2,
		"grime_color": Color(0.07, 0.045, 0.03), "grime_amount": 0.8,
		"variation": 0.28, "clearcoat": 0.0,
	},
	# Planxa pintada de contenidors i bidons: òxid a sota, pintura a sobre.
	"MAT_YardGreen": {
		"layer": "metal053c", "streak_noise": true, "layer_amount": 0.84, "layer_tint": Color(0.24, 0.36, 0.27), "layer_scale": 0.33, "edge_strength": 0.3,
		"folder": "rust009", "tint": Color(0.36, 0.28, 0.24), "roughness": 0.78,
		"metallic": 0.1, "uv_scale": 0.55, "normal": 0.6, "rough_tex_mix": 0.7,
		"edge_color": Color(0.36, 0.22, 0.14), "edge_roughness": 0.85, "edge_metallic": 0.2,
		"grime_color": Color(0.08, 0.055, 0.035), "grime_amount": 0.7,
		"variation": 0.24, "clearcoat": 0.0,
	},
	"MAT_YardBlue": {
		"layer": "metal053c", "streak_noise": true, "layer_amount": 0.84, "layer_tint": Color(0.22, 0.34, 0.44), "layer_scale": 0.33, "edge_strength": 0.3,
		"folder": "rust009", "tint": Color(0.36, 0.28, 0.24), "roughness": 0.78,
		"metallic": 0.1, "uv_scale": 0.55, "normal": 0.6, "rough_tex_mix": 0.7,
		"edge_color": Color(0.36, 0.22, 0.14), "edge_roughness": 0.85, "edge_metallic": 0.2,
		"grime_color": Color(0.08, 0.055, 0.035), "grime_amount": 0.7,
		"variation": 0.24, "clearcoat": 0.0,
	},
	"MAT_YardCream": {
		"layer": "metal053c", "streak_noise": true, "layer_amount": 0.82, "layer_tint": Color(0.74, 0.70, 0.58), "layer_scale": 0.33, "edge_strength": 0.3,
		"folder": "rust009", "tint": Color(0.36, 0.28, 0.24), "roughness": 0.78,
		"metallic": 0.1, "uv_scale": 0.55, "normal": 0.6, "rough_tex_mix": 0.7,
		"edge_color": Color(0.36, 0.22, 0.14), "edge_roughness": 0.85, "edge_metallic": 0.2,
		"grime_color": Color(0.08, 0.055, 0.035), "grime_amount": 0.7,
		"variation": 0.24, "clearcoat": 0.0,
	},
	"MAT_YardRed": {
		"layer": "metal053c", "streak_noise": true, "layer_amount": 0.80, "layer_tint": Color(0.50, 0.17, 0.12), "layer_scale": 0.33, "edge_strength": 0.3,
		"folder": "rust009", "tint": Color(0.36, 0.28, 0.24), "roughness": 0.78,
		"metallic": 0.1, "uv_scale": 0.55, "normal": 0.6, "rough_tex_mix": 0.7,
		"edge_color": Color(0.36, 0.22, 0.14), "edge_roughness": 0.85, "edge_metallic": 0.2,
		"grime_color": Color(0.08, 0.055, 0.035), "grime_amount": 0.7,
		"variation": 0.24, "clearcoat": 0.0,
	},
	# Gèneres del mercat i roba de sac.
	"MAT_FruitRed": {
		"folder": "plaster001", "tint": Color(0.62, 0.13, 0.07), "roughness": 0.42,
		"metallic": 0.0, "uv_scale": 3.0, "normal": 0.25, "rough_tex_mix": 0.4,
		"edge_strength": 0.0, "edge_color": Color(0.62, 0.13, 0.07), "edge_roughness": 0.42, "edge_metallic": 0.0,
		"grime_color": Color(0.09, 0.07, 0.03), "grime_amount": 0.35,
		"variation": 0.35, "clearcoat": 0.0,
	},
	"MAT_FruitGreen": {
		"folder": "plaster001", "tint": Color(0.38, 0.50, 0.21), "roughness": 0.62,
		"metallic": 0.0, "uv_scale": 3.0, "normal": 0.25, "rough_tex_mix": 0.4,
		"edge_strength": 0.0, "edge_color": Color(0.38, 0.50, 0.21), "edge_roughness": 0.62, "edge_metallic": 0.0,
		"grime_color": Color(0.09, 0.07, 0.03), "grime_amount": 0.35,
		"variation": 0.35, "clearcoat": 0.0,
	},
	"MAT_FruitOrange": {
		"folder": "plaster001", "tint": Color(0.78, 0.40, 0.10), "roughness": 0.55,
		"metallic": 0.0, "uv_scale": 3.0, "normal": 0.25, "rough_tex_mix": 0.4,
		"edge_strength": 0.0, "edge_color": Color(0.78, 0.40, 0.10), "edge_roughness": 0.55, "edge_metallic": 0.0,
		"grime_color": Color(0.09, 0.07, 0.03), "grime_amount": 0.35,
		"variation": 0.35, "clearcoat": 0.0,
	},
	"MAT_FruitEarth": {
		"folder": "plaster001", "tint": Color(0.50, 0.37, 0.23), "roughness": 0.88,
		"metallic": 0.0, "uv_scale": 3.0, "normal": 0.25, "rough_tex_mix": 0.4,
		"edge_strength": 0.0, "edge_color": Color(0.50, 0.37, 0.23), "edge_roughness": 0.88, "edge_metallic": 0.0,
		"grime_color": Color(0.09, 0.07, 0.03), "grime_amount": 0.35,
		"variation": 0.35, "clearcoat": 0.0,
	},
	"MAT_AwningCream": {
		"folder": "fabric030", "tint": Color(1.0, 0.93, 0.76), "roughness": 0.95,
		"metallic": 0.0, "uv_scale": 1.8, "normal": 0.8, "rough_tex_mix": 0.8, "edge_strength": 0.0,
		"edge_color": Color(0.8, 0.74, 0.6), "edge_roughness": 0.95, "edge_metallic": 0.0,
		"grime_color": Color(0.20, 0.15, 0.09), "grime_amount": 0.6, "variation": 0.25, "clearcoat": 0.0,
	},
	"MAT_AwningGreen": {
		"folder": "fabric030", "tint": Color(0.36, 0.60, 0.47), "roughness": 0.95,
		"metallic": 0.0, "uv_scale": 1.8, "normal": 0.8, "rough_tex_mix": 0.8, "edge_strength": 0.0,
		"edge_color": Color(0.4, 0.55, 0.45), "edge_roughness": 0.95, "edge_metallic": 0.0,
		"grime_color": Color(0.14, 0.12, 0.08), "grime_amount": 0.6, "variation": 0.25, "clearcoat": 0.0,
	},
	"MAT_SackCloth": {
		"folder": "fabric030", "tint": Color(1.0, 0.86, 0.62), "roughness": 0.96,
		"metallic": 0.0, "uv_scale": 2.2, "normal": 1.0, "rough_tex_mix": 0.8,
		"edge_color": Color(0.62, 0.53, 0.38), "edge_roughness": 0.95, "edge_metallic": 0.0,
		"grime_color": Color(0.14, 0.10, 0.06), "grime_amount": 0.7,
		"variation": 0.2, "clearcoat": 0.0,
	},
	"MAT_ChurchWall": {
		"layer": "plaster001", "streak_noise": true, "layer_amount": 0.86, "layer_tint": Color(0.80, 0.76, 0.67), "layer_scale": 0.4,
		"folder": "bricks023", "tint": Color(0.60, 0.38, 0.29), "roughness": 0.92,
		"metallic": 0.0, "uv_scale": 0.70, "normal": 1.2, "rough_tex_mix": 0.8,
		"edge_color": Color(0.62, 0.54, 0.44), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.085, 0.065), "grime_amount": 0.7,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_TowerBrick": {
		"layer": "plaster001", "streak_noise": true, "layer_amount": 0.16, "layer_tint": Color(0.74, 0.69, 0.59), "layer_scale": 0.40,
		"folder": "bricks023", "tint": Color(0.60, 0.44, 0.35), "roughness": 0.92,
		"metallic": 0.0, "uv_scale": 0.62, "normal": 0.9, "rough_tex_mix": 0.8,
		"edge_color": Color(0.62, 0.50, 0.40), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.08, 0.06), "grime_amount": 0.7,
		"variation": 0.2, "clearcoat": 0.0,
	},
	"MAT_MotelWall": {
		"layer": "plaster001", "streak_noise": true, "layer_amount": 0.82, "layer_tint": Color(0.80, 0.74, 0.62), "layer_scale": 0.4,
		"folder": "bricks023", "tint": Color(0.60, 0.38, 0.29), "roughness": 0.92,
		"metallic": 0.0, "uv_scale": 0.70, "normal": 1.2, "rough_tex_mix": 0.8,
		"edge_color": Color(0.62, 0.54, 0.44), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.085, 0.065), "grime_amount": 0.7,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_HospitalRender": {
		"layer": "plaster001", "streak_noise": true, "layer_amount": 0.90, "layer_tint": Color(0.70, 0.70, 0.65), "layer_scale": 0.4,
		"folder": "bricks023", "tint": Color(0.60, 0.38, 0.29), "roughness": 0.92,
		"metallic": 0.0, "uv_scale": 0.70, "normal": 1.2, "rough_tex_mix": 0.8,
		"edge_color": Color(0.62, 0.54, 0.44), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.085, 0.065), "grime_amount": 0.7,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_MotelAccent": {
		"streak_noise": true, "folder": "plaster001", "tint": Color(0.20, 0.40, 0.40), "roughness": 0.8,
		"metallic": 0.0, "uv_scale": 0.45, "normal": 0.9, "rough_tex_mix": 0.7,
		"edge_color": Color(0.62, 0.58, 0.48), "edge_roughness": 0.88, "edge_metallic": 0.0,
		"grime_color": Color(0.09, 0.08, 0.06), "grime_amount": 0.8,
		"variation": 0.22, "clearcoat": 0.0,
	},
	"MAT_HospitalTile": {
		"streak_noise": true, "folder": "tiles043", "tint": Color(0.46, 0.56, 0.52), "roughness": 0.45,
		"metallic": 0.0, "uv_scale": 0.8, "normal": 0.7, "rough_tex_mix": 0.6,
		"edge_color": Color(0.55, 0.54, 0.48), "edge_roughness": 0.7, "edge_metallic": 0.0,
		"grime_color": Color(0.08, 0.075, 0.06), "grime_amount": 0.75,
		"variation": 0.2, "clearcoat": 0.0,
	},
	"MAT_TrimConcrete": {
		"streak_noise": true, "folder": "concrete034", "tint": Color(0.50, 0.49, 0.45), "roughness": 0.88,
		"metallic": 0.0, "uv_scale": 0.42, "normal": 1.0, "rough_tex_mix": 0.8,
		"edge_color": Color(0.64, 0.62, 0.56), "edge_roughness": 0.8, "edge_metallic": 0.0,
		"grime_color": Color(0.08, 0.07, 0.055), "grime_amount": 0.8,
		"variation": 0.2, "clearcoat": 0.0,
	},
	"MAT_FrameWhite": {
		"streak_noise": true, "folder": "paintedplaster017", "tint": Color(0.72, 0.70, 0.62), "roughness": 0.6,
		"metallic": 0.0, "uv_scale": 0.9, "normal": 0.4, "rough_tex_mix": 0.4,
		"edge_color": Color(0.60, 0.57, 0.49), "edge_roughness": 0.8, "edge_metallic": 0.0,
		"grime_color": Color(0.12, 0.09, 0.06), "grime_amount": 0.7,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_PaintRed": {
		"streak_noise": true, "folder": "paintedplaster017", "tint": Color(0.46, 0.045, 0.035), "roughness": 0.5,
		"metallic": 0.0, "uv_scale": 0.8, "normal": 0.4, "rough_tex_mix": 0.4,
		"edge_color": Color(0.50, 0.32, 0.26), "edge_roughness": 0.8, "edge_metallic": 0.0,
		"grime_color": Color(0.10, 0.05, 0.04), "grime_amount": 0.6,
		"variation": 0.18, "clearcoat": 0.0,
	},
	"MAT_RoofTile": {
		"streak_noise": true, "folder": "plaster003", "tint": Color(0.43, 0.235, 0.15), "roughness": 0.9,
		"metallic": 0.0, "uv_scale": 0.8, "normal": 1.2, "rough_tex_mix": 0.7,
		"edge_color": Color(0.58, 0.38, 0.26), "edge_roughness": 0.9, "edge_metallic": 0.0,
		"grime_color": Color(0.09, 0.075, 0.05), "grime_amount": 0.8,
		"variation": 0.35, "clearcoat": 0.0,
	},
	"MAT_RuinBrick": {
		"folder": "bricks023", "tint": Color(0.62, 0.42, 0.33), "roughness": 0.94,
		"metallic": 0.0, "uv_scale": 0.7, "normal": 1.2, "rough_tex_mix": 0.7,
		"edge_color": Color(0.58, 0.38, 0.29), "edge_roughness": 0.94, "edge_metallic": 0.0,
		"grime_color": Color(0.14, 0.10, 0.07), "grime_amount": 0.6,
		"variation": 0.3, "clearcoat": 0.0,
	},
	"MAT_RuinPlaster": {
		"folder": "plaster003", "tint": Color(0.66, 0.59, 0.47), "roughness": 0.93,
		"metallic": 0.0, "uv_scale": 0.8, "normal": 1.0, "rough_tex_mix": 0.7,
		"edge_color": Color(0.62, 0.55, 0.43), "edge_roughness": 0.93, "edge_metallic": 0.0,
		"grime_color": Color(0.16, 0.12, 0.08), "grime_amount": 0.8,
		"variation": 0.25, "clearcoat": 0.0,
	},
	"MAT_Dust": {
		"folder": "gravel043", "tint": Color(0.50, 0.44, 0.35), "roughness": 0.96,
		"metallic": 0.0, "uv_scale": 0.9, "normal": 1.2, "rough_tex_mix": 0.7,
		"edge_color": Color(0.55, 0.49, 0.40), "edge_roughness": 0.96, "edge_metallic": 0.0,
		"grime_color": Color(0.20, 0.17, 0.12), "grime_amount": 0.4,
		"variation": 0.2, "clearcoat": 0.0,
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
## Colors de carrosseria: "pintura": color, i quant n'ha menjat l'òxid.
const CAR_PAINT_SHADER := "res://shaders/car_paint.gdshader"
const CAR_PAINTS := {
	"MAT_CarPaint": [Color(0.56, 0.53, 0.44), 0.40],
	"MAT_CarPaintGreen": [Color(0.17, 0.25, 0.20), 0.44],
	"MAT_CarPaintBlue": [Color(0.20, 0.30, 0.38), 0.42],
	"MAT_CarPaintOchre": [Color(0.52, 0.33, 0.11), 0.46],
	"MAT_CarPaintRed": [Color(0.36, 0.08, 0.06), 0.50],
}

## Vidrieres vistes de fora: fosques, brutes i sense llum pròpia.
const STAINED := {
	"MAT_StainedBlue": Color(0.05, 0.12, 0.28),
	"MAT_StainedAmber": Color(0.36, 0.20, 0.05),
}

## Noms genèrics dels models que cada edifici canvia pel seu color.
const ALIASES := {"MAT_HouseJoinery": "MAT_JoineryGreen", "MAT_DoorPaint": "MAT_JoineryBrown",
	"MAT_YardPaint": "MAT_YardGreen",
	# Closca de les cases: `CasaRasoFinishes` hi posa els acabats de cada veí
	"MAT_InnerWall": "MAT_TownWallCream", "MAT_InnerVault": "MAT_TownWallWhite", "MAT_InnerDado": "MAT_JoineryGreen",
	"MAT_InnerTrim": "MAT_JoineryBrown", "MAT_InnerFrame": "MAT_JoineryBrown", "MAT_InnerBeam": "MAT_PoleWood",
	"MAT_InnerKitchenTile": "MAT_HospitalTile", "MAT_InnerWindow": "MAT_GlassWindow",
	"MAT_InnerSoot": "MAT_Charcoal", "MAT_InnerHearthBrick": "MAT_RuinBrick"}

const SPECIALS := ["MAT_NeonRed", "MAT_NeonCyan", "MAT_LampWarm"]

static var _shader: Shader
static var _cache: Dictionary = {}


static func get_material(mat_name: String) -> Material:
	mat_name = String(ALIASES.get(mat_name, mat_name))
	if _cache.has(mat_name):
		return _cache[mat_name]
	var made: Material = null
	if SPECIALS.has(mat_name):
		made = _make_special(mat_name)
	elif CAR_PAINTS.has(mat_name):
		made = _make_car_paint(mat_name)
	elif STAINED.has(mat_name):
		made = GlassMaterial.window(STAINED[mat_name] as Color, 0.55)
		made.resource_name = mat_name
	elif mat_name == "MAT_CarGlass":
		made = GlassMaterial.make(Color(0.30, 0.31, 0.27, 0.62), 0.85)
		made.resource_name = mat_name
	elif DEFS.has(mat_name):
		made = _make_pbr(mat_name, DEFS[mat_name] as Dictionary)
	else:
		made = HeroMaterialLibrary.get_material(mat_name)
	if made != null:
		SurfaceLift.apply_named(made, mat_name)
		_cache[mat_name] = made
	return made


static func _make_car_paint(mat_name: String) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.resource_name = mat_name
	mat.shader = load(CAR_PAINT_SHADER) as Shader
	mat.set_shader_parameter("rust_albedo", PbrShaderMaterial.load_tex("rust009", "color"))
	mat.set_shader_parameter("rust_normal", PbrShaderMaterial.load_tex("rust009", "normal"))
	var spec: Array = CAR_PAINTS[mat_name]
	mat.set_shader_parameter("paint_color", spec[0])
	mat.set_shader_parameter("rust_amount", spec[1])
	return mat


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
