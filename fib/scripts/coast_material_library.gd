class_name CoastMaterialLibrary
extends RefCounted
## Materials de costa que no eren al catàleg general: obra emblanquinada,
## carreu, ferro del vaixell i herba verda de duna. Els serveix
## `HeroMaterialLibrary`; la resta de la platja (`MAT_Ship*`, `MAT_Container*`,
## `MAT_DriftWood`...) continua allà.

const DEFS := {
	# Calç que salta sobre el maó, amb regalims i humitat al peu.
	"MAT_CoastLime": {
		"layer": "plaster001", "layer_amount": 0.92, "layer_tint": Color(0.93, 0.89, 0.80), "layer_scale": 0.30, "layer_roughness": 0.92,
		"folder": "concrete034", "tint": Color(0.52, 0.45, 0.35), "roughness": 0.94, "uv_scale": 0.55, "normal": 1.2,
		"rough_tex_mix": 0.7, "edge_strength": 0.15, "edge_color": Color(0.60, 0.53, 0.42), "streak_noise": true, "streak": 0.45,
		"streak_color": Color(0.30, 0.25, 0.18), "grime_color": Color(0.17, 0.15, 0.11), "grime_amount": 0.5, "variation": 0.14,
		"low_damp": 0.5, "low_damp_height": 1.3,
	},
	"MAT_CoastStone": {
		"folder": "concrete034", "tint": Color(0.62, 0.53, 0.40), "roughness": 0.9, "uv_scale": 0.6, "normal": 1.3,
		"edge_strength": 0.35, "edge_color": Color(0.74, 0.66, 0.52), "edge_roughness": 0.92, "streak_noise": true, "streak": 0.3,
		"grime_color": Color(0.13, 0.115, 0.08), "grime_amount": 0.7, "variation": 0.28, "low_damp": 0.4,
	},
	"MAT_CoastAlgae": {
		"folder": "ground054", "tint": Color(0.17, 0.21, 0.10), "roughness": 0.42, "uv_scale": 1.6, "normal": 1.5,
		"edge_strength": 0.25, "edge_color": Color(0.24, 0.25, 0.16), "edge_roughness": 0.6, "streak": 0.0,
		"grime_color": Color(0.03, 0.045, 0.025), "grime_amount": 0.7, "variation": 0.3, "low_damp": 0.3,
	},
	"MAT_CoastCopper": {
		"folder": "metal009", "tint": Color(0.30, 0.46, 0.40), "roughness": 0.74, "metallic": 0.15, "uv_scale": 0.9, "normal": 0.6,
		"edge_strength": 0.4, "edge_color": Color(0.22, 0.17, 0.11), "edge_roughness": 0.6, "streak": 0.4,
		"streak_color": Color(0.16, 0.13, 0.09), "grime_color": Color(0.09, 0.10, 0.08), "grime_amount": 0.6, "variation": 0.25, "low_damp": 0.0,
	},
	"MAT_CoastJoinery": {
		"folder": "wood066", "tint": Color(0.10, 0.27, 0.36), "roughness": 0.72, "uv_scale": 0.9, "normal": 0.9,
		"edge_strength": 0.75, "edge_color": Color(0.48, 0.41, 0.31), "edge_roughness": 0.9, "streak": 0.35,
		"grime_color": Color(0.09, 0.08, 0.06), "grime_amount": 0.7, "variation": 0.25, "low_damp": 0.4,
	},
	"MAT_ShipRust": {
		"folder": "rust009", "tint": Color(0.50, 0.33, 0.24), "roughness": 0.9, "metallic": 0.15, "uv_scale": 0.55, "normal": 1.2,
		"edge_strength": 0.3, "edge_color": Color(0.34, 0.20, 0.12), "edge_roughness": 0.85, "streak": 0.3,
		"grime_color": Color(0.06, 0.035, 0.025), "grime_amount": 0.7, "variation": 0.3, "low_damp": 0.2,
	},
	"MAT_ShipBuff": {
		"layer": "plaster001", "layer_amount": 0.86, "layer_tint": Color(0.80, 0.58, 0.27), "layer_scale": 0.5, "layer_roughness": 0.55,
		"folder": "rust009", "tint": Color(0.46, 0.30, 0.21), "roughness": 0.86, "metallic": 0.1, "uv_scale": 0.6, "normal": 0.9,
		"edge_strength": 0.5, "edge_color": Color(0.26, 0.13, 0.07), "edge_roughness": 0.85, "streak_noise": true, "streak": 0.7,
		"streak_color": Color(0.22, 0.11, 0.055), "grime_color": Color(0.12, 0.07, 0.04), "grime_amount": 0.7, "variation": 0.16, "low_damp": 0.0,
	},
	"MAT_DuneGrassGreen": {
		"folder": "fabric030", "tint": Color(0.36, 0.43, 0.22), "roughness": 0.85, "uv_scale": 1.6, "normal": 0.8,
		"edge_strength": 0.4, "edge_color": Color(0.56, 0.54, 0.32), "edge_roughness": 0.85, "streak": 0.0,
		"grime_color": Color(0.08, 0.09, 0.05), "grime_amount": 0.5, "variation": 0.3, "low_damp": 0.0,
	},
}

## Teula, bigues i fusteria d'El Raso: el far i la casa de la confraria surten
## dels mateixos ajudants de façana (`pilot_facade.py`, `pilot_roof.py`).
const FROM_RASO: Array[String] = ["MAT_RoofTile", "MAT_PoleWood", "MAT_ShutterWood", "MAT_RuinBrick"]


static func has_material(mat_name: String) -> bool:
	return DEFS.has(mat_name) or FROM_RASO.has(mat_name)


static func make(mat_name: String) -> Material:
	if FROM_RASO.has(mat_name):
		return RasoMaterialLibrary.get_material(mat_name)
	return PbrShaderMaterial.make(mat_name, DEFS[mat_name])
