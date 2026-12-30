class_name BunkerFinishes
extends RefCounted
## Acabats del búnker de l'Inhibidor: formigó encofrat sec, sòcol verd oliva,
## marques pintades, terres polits i vidre blindat. Els models `BK_*Room`
## porten els noms de material.

const WALL := Color(0.385, 0.39, 0.355)
const FRAME := Color(0.455, 0.455, 0.41)
const CEILING := Color(0.44, 0.445, 0.41)
const DADO := Color(0.215, 0.265, 0.165)
const LINE := Color(0.60, 0.43, 0.085)

static var _shared := {}


static func materials() -> Dictionary:
	if _shared.is_empty():
		_shared = {
			"MAT_BunkerWall": _concrete("MAT_BunkerWall", "concrete034", WALL, 0.42),
			"MAT_BunkerFrame": _concrete("MAT_BunkerFrame", "concrete034", FRAME, 0.40),
			"MAT_BunkerCeiling": _concrete("MAT_BunkerCeiling", "concrete034", CEILING, 0.30),
			"MAT_BunkerSkirt": _concrete("MAT_BunkerSkirt", "concrete036", Color(0.27, 0.275, 0.25), 0.60),
			"MAT_BunkerDado": _paint("MAT_BunkerDado", DADO, 0.88, "concrete034"),
			"MAT_BunkerLine": _paint("MAT_BunkerLine", LINE, 0.74, "concrete036"),
			"MAT_BunkerBlack": _paint("MAT_BunkerBlack", Color(0.030, 0.030, 0.028), 0.84, "concrete036"),
			"MAT_BunkerSteel": PbrShaderMaterial.make("MAT_BunkerSteel", {
				"folder": "metal046a", "tint": Color(0.17, 0.18, 0.175), "roughness": 0.50, "metallic": 0.55, "uv_scale": 0.8, "normal": 0.7,
				"edge_strength": 0.75, "edge_color": Color(0.36, 0.35, 0.33), "edge_roughness": 0.45, "streak_noise": true, "streak": 0.3,
				"streak_color": Color(0.10, 0.055, 0.03), "grime_color": Color(0.05, 0.04, 0.03), "grime_amount": 0.55, "variation": 0.16}),
		}
	return _shared


static func _concrete(mat_name: String, folder: String, color: Color, grime: float) -> ShaderMaterial:
	return PbrShaderMaterial.make(mat_name, {
		"folder": folder, "tint": color, "roughness": 0.93, "uv_scale": 0.50, "normal": 0.95, "rough_tex_mix": 0.35,
		"edge_strength": 0.28, "edge_color": color.lightened(0.14), "edge_roughness": 0.9,
		"streak_noise": true, "streak": 0.42, "streak_color": Color(0.085, 0.082, 0.068),
		"grime_color": Color(0.070, 0.068, 0.056), "grime_amount": grime, "variation": 0.18,
		"low_damp": 0.25, "low_damp_height": 0.5, "macro": 0.24, "macro_scale": 0.29})


static func _paint(mat_name: String, color: Color, amount: float, folder: String) -> ShaderMaterial:
	return PbrShaderMaterial.make(mat_name, {
		"layer": "paintedplaster017", "layer_amount": amount, "layer_tint": color, "layer_scale": 0.62,
		"folder": folder, "tint": Color(0.36, 0.36, 0.32), "roughness": 0.52, "uv_scale": 0.6, "normal": 0.8,
		"edge_strength": 0.20, "edge_color": Color(0.40, 0.40, 0.36), "streak_noise": true, "streak": 0.25,
		"grime_color": Color(0.040, 0.040, 0.032), "grime_amount": 0.60, "variation": 0.14, "low_damp": 0.25})


## Solera de formigó polit en plafons amb junts de retracció.
static func floor_material(piece := Vector2(2.4, 2.4)) -> ShaderMaterial:
	var key := "terra_%s" % piece
	if not _shared.has(key):
		materials()
		_shared[key] = CasaRasoFinishes.tiles("concrete036", piece, [Color(0.33, 0.335, 0.305), Color(0.31, 0.315, 0.285), Color(0.35, 0.352, 0.325)],
			{"grain_amount": 0.90, "tex_scale": 0.42, "gloss": 0.32, "wear": 0.7, "joint": 0.006, "joint_color": Color(0.045, 0.045, 0.040),
			"dirt_color": Color(0.075, 0.070, 0.055), "dirt_amount": 0.6, "broken_amount": 0.0, "puddle_amount": 0.06})
	return _shared[key]
