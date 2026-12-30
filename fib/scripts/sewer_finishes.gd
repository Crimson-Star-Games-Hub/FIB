class_name SewerFinishes
extends RefCounted
## Acabats del clavegueram d'El Raso: formigó encofrat xop, arrebossat amb la
## marca de les crescudes, llot, acer rovellat, paviments i l'aigua del canal.
## Els models `CV_*Gallery` i `CV_*Room` porten els noms de material.

const WATER_SHADER := preload("res://shaders/sewer_water.gdshader")
const RIPPLES := "res://assets/materials/ambientcg/plaster003/plaster003_normal.jpg"

const WALL := Color(0.40, 0.385, 0.325)
const FRAME := Color(0.47, 0.45, 0.385)
const CEILING := Color(0.315, 0.305, 0.265)
const DADO := Color(0.115, 0.205, 0.165)
const LINE := Color(0.50, 0.37, 0.085)

static var _shared := {}


static func materials() -> Dictionary:
	if _shared.is_empty():
		_shared = {
			"MAT_SewerWall": _concrete("MAT_SewerWall", "concrete034", WALL, 0.72, 0.62),
			"MAT_SewerFrame": _concrete("MAT_SewerFrame", "concrete034", FRAME, 0.60, 0.50),
			"MAT_SewerCeiling": _concrete("MAT_SewerCeiling", "concrete031", CEILING, 0.55, 0.60),
			"MAT_SewerKerb": _concrete("MAT_SewerKerb", "concrete036", Color(0.385, 0.365, 0.30), 0.85, 0.65),
			"MAT_SewerRender": _render(),
			"MAT_SewerDado": _paint("MAT_SewerDado", DADO, 0.84),
			"MAT_SewerLine": _paint("MAT_SewerLine", LINE, 0.70),
			"MAT_SewerSlime": _slime(),
			"MAT_SewerSteel": _steel(),
			"MAT_SewerBrick": PbrShaderMaterial.make("MAT_SewerBrick", {
				"folder": "bricks023", "tint": Color(0.46, 0.33, 0.26), "roughness": 0.86, "uv_scale": 0.62, "normal": 1.3,
				"edge_strength": 0.0, "streak_noise": true, "streak": 0.45, "grime_color": Color(0.06, 0.065, 0.04), "grime_amount": 0.7}),
			"MAT_SewerSoil": PbrShaderMaterial.make("MAT_SewerSoil", {
				"folder": "ground080", "tint": Color(0.36, 0.29, 0.21), "roughness": 0.94, "uv_scale": 0.45, "normal": 1.5,
				"edge_strength": 0.0, "streak": 0.0, "grime_amount": 0.5, "variation": 0.24, "low_damp": 0.0}),
		}
	return _shared


static func _concrete(mat_name: String, folder: String, color: Color, damp: float, grime: float) -> ShaderMaterial:
	return PbrShaderMaterial.make(mat_name, {
		"folder": folder, "tint": color, "roughness": 0.84, "uv_scale": 0.50, "normal": 1.1, "rough_tex_mix": 0.8,
		"edge_strength": 0.30, "edge_color": color.lightened(0.14), "edge_roughness": 0.9,
		"streak_noise": true, "streak": 0.62, "streak_color": Color(0.050, 0.052, 0.036),
		"grime_color": Color(0.060, 0.066, 0.040), "grime_amount": grime, "variation": 0.22,
		"low_damp": damp, "low_damp_height": 1.15, "macro": 0.26, "macro_scale": 0.31})


## Arrebossat de ciment del sòcol: fosc i verdós fins on arriben les crescudes.
static func _render() -> ShaderMaterial:
	return PbrShaderMaterial.make("MAT_SewerRender", {
		"layer": "concrete031", "layer_amount": 0.40, "layer_tint": Color(0.20, 0.215, 0.145), "layer_scale": 0.42,
		"folder": "concrete036", "tint": Color(0.34, 0.325, 0.265), "roughness": 0.70, "uv_scale": 0.55, "normal": 0.9,
		"edge_strength": 0.15, "edge_color": Color(0.42, 0.40, 0.33), "streak_noise": true, "streak": 0.7,
		"grime_color": Color(0.045, 0.054, 0.028), "grime_amount": 0.85, "variation": 0.24, "low_damp": 0.95, "low_damp_height": 1.0})


static func _paint(mat_name: String, color: Color, amount: float) -> ShaderMaterial:
	return PbrShaderMaterial.make(mat_name, {
		"layer": "paintedplaster017", "layer_amount": amount, "layer_tint": color, "layer_scale": 0.55,
		"folder": "concrete034", "tint": Color(0.42, 0.40, 0.34), "roughness": 0.60, "uv_scale": 0.6, "normal": 0.9,
		"edge_strength": 0.20, "edge_color": Color(0.42, 0.40, 0.34), "streak_noise": true, "streak": 0.35,
		"grime_color": Color(0.045, 0.045, 0.030), "grime_amount": 0.75, "variation": 0.18, "low_damp": 0.6})


static func _slime() -> ShaderMaterial:
	return PbrShaderMaterial.make("MAT_SewerSlime", {
		"folder": "ground054", "tint": Color(0.085, 0.100, 0.042), "roughness": 0.58, "uv_scale": 0.9, "normal": 0.55, "rough_tex_mix": 0.3,
		"edge_strength": 0.0, "streak": 0.0, "grime_amount": 0.4, "variation": 0.30})


static func _steel() -> ShaderMaterial:
	return PbrShaderMaterial.make("MAT_SewerSteel", {
		"folder": "paintedplaster017", "tint": Color(0.135, 0.165, 0.155), "roughness": 0.55, "metallic": 0.10, "uv_scale": 0.8, "normal": 0.6,
		"edge_strength": 0.80, "edge_color": Color(0.26, 0.135, 0.07), "edge_roughness": 0.88, "streak_noise": true, "streak": 0.45,
		"streak_color": Color(0.13, 0.062, 0.028), "grime_color": Color(0.12, 0.06, 0.03), "grime_amount": 0.65, "variation": 0.18, "low_damp": 0.3})


## Voreres i soleres: lloses de formigó gastades amb tolls.
static func floor_material(piece := Vector2(1.18, 1.0), puddles := 0.55) -> ShaderMaterial:
	var key := "terra_%s_%s" % [piece, puddles]
	if not _shared.has(key):
		materials()
		_shared[key] = CasaRasoFinishes.tiles("concrete036", piece, [Color(0.315, 0.30, 0.25), Color(0.285, 0.275, 0.23), Color(0.26, 0.25, 0.205)],
			{"grain_amount": 0.95, "tex_scale": 0.55, "gloss": 0.40, "wear": 0.8, "joint": 0.006, "joint_color": Color(0.055, 0.055, 0.040),
			"dirt_color": Color(0.070, 0.074, 0.044), "dirt_amount": 0.90, "broken_amount": 0.0, "puddle_amount": puddles})
	return _shared[key]


## Làmina d'aigua d'un canal de `width` metres; `flow` és el corrent en el món.
static func water(width: float, flow: Vector2) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.resource_name = "MAT_SewerWater"
	mat.shader = WATER_SHADER
	mat.set_shader_parameter("ripple_tex", load(RIPPLES))
	mat.set_shader_parameter("canal_width", width)
	mat.set_shader_parameter("flow", flow)
	return mat


## Sang a mig assecar: fosca i lluent pel mig.
static func blood() -> ShaderMaterial:
	if not _shared.has("sang"):
		materials()
		_shared["sang"] = PbrShaderMaterial.make("MAT_SewerBlood", {
			"folder": "concrete036", "tint": Color(0.105, 0.012, 0.009), "roughness": 0.24, "uv_scale": 0.9, "normal": 0.35, "rough_tex_mix": 0.4,
			"edge_strength": 0.0, "streak": 0.0, "grime_amount": 0.3, "variation": 0.12, "low_damp": 0.0, "clearcoat": 0.3})
	return _shared["sang"]


## Els ossos surten de `furn_bones.py`, amb el material de les catacumbes.
static func bone() -> Dictionary:
	return {"MAT_CryptBone": CatacumbaMaterialLibrary.get_material("MAT_CryptBone")}


## Lent de llanterna encesa: qui la fa servir en pot variar la brillantor.
static func lamp_lens(energy: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.resource_name = "MAT_FlashlightLens"
	mat.albedo_color = Color(1.0, 0.86, 0.58)
	mat.roughness = 0.2
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.84, 0.52)
	mat.emission_energy_multiplier = energy
	return mat
