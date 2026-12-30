class_name TownHallFinishes
extends RefCounted
## Acabats de l'interior de l'ajuntament: pintura vella, arrambadors de fusta i
## de rajola, terres hidràulics, guix i marbre. Les plantes són models
## (`RB_TownHall*`) i aquí se'ls donen els materials i els paviments.

const FLOOR_H := 3.8
const CREAM := Color(0.66, 0.60, 0.46)
const CREAM_DARK := Color(0.58, 0.51, 0.38)


static func shell_materials() -> Dictionary:
	return {
		"MAT_HallWall": wall(),
		"MAT_HallCeiling": plaster("MAT_HallCeiling", Color(0.72, 0.685, 0.60), 0.35),
		"MAT_HallTrim": plaster("MAT_HallTrim", Color(0.70, 0.65, 0.54), 0.6),
		"MAT_HallWood": HeroMaterialLibrary.get_material("MAT_FnWalnut"),
		"MAT_HallFrame": HeroMaterialLibrary.get_material("MAT_FnWalnut"),
		"MAT_HallTile": dado_tiles(),
		"MAT_HallMarble": marble("MAT_HallMarble", Color(0.80, 0.70, 0.50)),
		"MAT_InnerWindow": CasaRasoFinishes.window_material(),
	}


## Pintura de crema que s'obre i deixa veure el guix.
static func wall() -> ShaderMaterial:
	return PbrShaderMaterial.make("MAT_HallWall", {
		"layer": "plaster001", "layer_amount": 0.93, "layer_tint": Color(0.74, 0.675, 0.52), "layer_scale": 0.32,
		"folder": "plaster003", "tint": Color(0.66, 0.60, 0.50), "roughness": 0.86, "uv_scale": 0.5, "normal": 0.9,
		"edge_strength": 0.0, "streak_noise": true, "streak": 0.30, "grime_color": Color(0.16, 0.125, 0.08),
		"grime_amount": 0.40, "variation": 0.12, "low_damp": 0.0})


static func plaster(mat_name: String, color: Color, grime: float) -> ShaderMaterial:
	return PbrShaderMaterial.make(mat_name, {
		"folder": "plaster001", "tint": color, "roughness": 0.9, "uv_scale": 0.5, "normal": 0.6, "edge_strength": 0.15,
		"edge_color": color.lightened(0.15), "edge_roughness": 0.9, "streak_noise": true, "streak": 0.12,
		"grime_color": Color(0.17, 0.13, 0.085), "grime_amount": grime, "variation": 0.12, "low_damp": 0.0})


static func marble(mat_name: String, color: Color) -> ShaderMaterial:
	return PbrShaderMaterial.make(mat_name, {
		"folder": "marble012", "tint": color, "roughness": 0.32, "uv_scale": 0.6, "normal": 0.5, "edge_strength": 0.3,
		"edge_color": color.lightened(0.15), "edge_roughness": 0.6, "streak_noise": true, "streak": 0.05,
		"grime_color": Color(0.13, 0.10, 0.07), "grime_amount": 0.55, "variation": 0.12, "low_damp": 0.0})


static func dado_tiles() -> ShaderMaterial:
	return CasaRasoFinishes.tiles("concrete036", Vector2(0.155, 0.155),
		[Color(0.66, 0.62, 0.49), Color(0.11, 0.27, 0.22), Color(0.50, 0.30, 0.09)],
		{"pattern": 2, "grain_amount": 0.10, "gloss": 0.82, "wear": 0.12, "cap_height": 1.10, "cap_size": 0.085,
		"dirt_amount": 0.45, "broken_amount": 0.008, "storey_height": FLOOR_H})


## Rajola de les contrapetges: el mateix dibuix, sense sanefa.
static func riser_tiles() -> ShaderMaterial:
	return CasaRasoFinishes.tiles("concrete036", Vector2(0.155, 0.155),
		[Color(0.66, 0.62, 0.49), Color(0.11, 0.27, 0.22), Color(0.50, 0.30, 0.09)],
		{"pattern": 2, "grain_amount": 0.10, "gloss": 0.82, "wear": 0.12, "cap_height": 100.0,
		"dirt_amount": 0.45, "broken_amount": 0.008})


## Marbre a escacs del vestíbul i els replans.
static func lobby_floor() -> ShaderMaterial:
	return CasaRasoFinishes.tiles("marble012", Vector2(0.50, 0.50),
		[Color(0.58, 0.535, 0.44), Color(0.20, 0.195, 0.14), Color(0.20, 0.195, 0.14)],
		{"pattern": 4, "grain_amount": 0.75, "tex_scale": 0.8, "gloss": 0.74, "wear": 0.5, "dirt_amount": 0.45,
		"broken_amount": 0.004, "joint": 0.0016})


## Mosaic hidràulic de les sales.
static func room_floor(warm: bool) -> ShaderMaterial:
	var colors := [Color(0.52, 0.45, 0.33), Color(0.33, 0.125, 0.085), Color(0.13, 0.155, 0.15)] if warm \
		else [Color(0.50, 0.465, 0.37), Color(0.17, 0.25, 0.245), Color(0.36, 0.20, 0.10)]
	return CasaRasoFinishes.tiles("concrete036", Vector2(0.25, 0.25), colors,
		{"pattern": 3 if warm else 2, "grain_amount": 0.32, "gloss": 0.55, "wear": 0.6, "dirt_amount": 0.5,
		"broken_amount": 0.006, "joint": 0.0015})


static func apply(node: Node, extra := {}) -> void:
	var materials := shell_materials()
	materials.merge(extra, true)
	CasaRasoFinishes.apply(node, materials)
