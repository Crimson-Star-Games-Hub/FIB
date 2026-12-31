class_name ChurchFinishes
extends RefCounted
## Acabats de l'interior de l'església: calç vella, pedra de sòcols i arcs,
## sostre de fusta, vitralls emplomats i marbre a escacs. La closca és una sola
## malla (`RB_ChurchInterior`) i aquí se li donen els materials.

const GLASS_SHADER := preload("res://shaders/stained_glass.gdshader")
const FLOOR_HALF := Vector2(11.75, 15.75)

const LIME := Color(0.80, 0.735, 0.615)
const STONE := Color(0.62, 0.52, 0.385)
const MARBLE_LIGHT := Color(0.60, 0.55, 0.46)
const MARBLE_DARK := Color(0.27, 0.155, 0.12)


static func shell_materials() -> Dictionary:
	return {
		"MAT_NaveWall": wall(),
		"MAT_NaveStone": stone("MAT_NaveStone", STONE),
		"MAT_NaveTrim": stone("MAT_NaveTrim", Color(0.74, 0.665, 0.53)),
		"MAT_NaveMarble": stone("MAT_NaveMarble", Color(0.60, 0.55, 0.475), "marble012", 0.34),
		"MAT_NaveDado": dado(),
		"MAT_NaveBeam": wood("MAT_NaveBeam", Color(0.20, 0.125, 0.075)),
		"MAT_NaveBoard": wood("MAT_NaveBoard", Color(0.33, 0.215, 0.13)),
		"MAT_NaveIron": HeroMaterialLibrary.get_material("MAT_FnIron"),
		"MAT_NaveGlass": glass(0, Vector2(0.86, 1.79)),
		"MAT_NaveGlassHigh": glass(0, Vector2(1.06, 2.13)),
		"MAT_NaveVault": stone("MAT_NaveVault", Color(0.80, 0.75, 0.65), "plaster001", 0.93),
		"MAT_NaveRose": glass(1, Vector2(2.9, 2.9)),
		"MAT_NaveSanctuary": floor_tiles(0.40),
		"MAT_NaveRunner": cloth("MAT_NaveRunner", Color(0.30, 0.045, 0.04)),
		"MAT_NaveRunnerEdge": cloth("MAT_NaveRunnerEdge", Color(0.42, 0.29, 0.11)),
	}


## Calç que salta en clapes i deixa veure el maó.
static func wall() -> ShaderMaterial:
	return PbrShaderMaterial.make("MAT_NaveWall", {
		"layer": "plaster001", "layer_amount": 0.90, "layer_tint": LIME, "layer_scale": 0.30,
		"folder": "bricks023", "tint": Color(0.56, 0.38, 0.28), "roughness": 0.93, "uv_scale": 0.62, "normal": 1.1,
		"rough_tex_mix": 0.7, "edge_strength": 0.0, "streak_noise": true, "streak": 0.32,
		"grime_color": Color(0.17, 0.13, 0.085), "grime_amount": 0.45, "variation": 0.14, "low_damp": 0.15})


static func stone(mat_name: String, color: Color, folder := "concrete034", rough := 0.82) -> ShaderMaterial:
	return PbrShaderMaterial.make(mat_name, {
		"folder": folder, "tint": color, "roughness": rough, "uv_scale": 0.55, "normal": 0.9,
		"edge_strength": 0.35, "edge_color": color.lightened(0.22), "edge_roughness": 0.8, "streak_noise": true, "streak": 0.18,
		"grime_color": Color(0.13, 0.10, 0.07), "grime_amount": 0.6, "variation": 0.16, "low_damp": 0.2})


## Arrambador de taulells pintats, com als pobles de la Vega.
static func dado() -> ShaderMaterial:
	return CasaRasoFinishes.tiles("concrete036", Vector2(0.155, 0.155),
		[Color(0.70, 0.655, 0.53), Color(0.10, 0.20, 0.42), Color(0.50, 0.29, 0.07)],
		{"pattern": 1, "grain_amount": 0.10, "gloss": 0.78, "wear": 0.15, "cap_height": 1.24, "cap_size": 0.09,
		"dirt_amount": 0.55, "broken_amount": 0.012})


static func floor_tiles(size := 0.50) -> ShaderMaterial:
	return CasaRasoFinishes.tiles("marble012", Vector2(size, size), [MARBLE_LIGHT, MARBLE_DARK, MARBLE_DARK],
		{"pattern": 4, "grain_amount": 0.75, "tex_scale": 0.8, "gloss": 0.62, "wear": 0.55, "dirt_amount": 0.55,
		"broken_amount": 0.006, "room_half": Vector2.ZERO, "joint": 0.0018})


static func wood(mat_name: String, color: Color) -> ShaderMaterial:
	return CasaRasoFinishes._wood(mat_name, color)


static func cloth(mat_name: String, color: Color) -> ShaderMaterial:
	return PbrShaderMaterial.make(mat_name, {
		"folder": "carpet015", "tint": color, "roughness": 0.97, "uv_scale": 1.6, "normal": 0.9, "edge_strength": 0.0,
		"grime_color": Color(0.10, 0.075, 0.05), "grime_amount": 0.4, "variation": 0.22, "streak": 0.0})


## De dia els vitralls s'encenen amb la claror del carrer.
static func glass(kind: int, size: Vector2) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.resource_name = "MAT_NaveGlass" if kind == 0 else "MAT_NaveRose"
	mat.shader = GLASS_SHADER
	mat.set_shader_parameter("kind", kind)
	mat.set_shader_parameter("size", size)
	mat.set_shader_parameter("glow", lerpf(0.10, 1.9, CasaRasoFinishes.daylight()))
	return mat


static func apply(shell: Node) -> void:
	CasaRasoFinishes.apply(shell, shell_materials())
