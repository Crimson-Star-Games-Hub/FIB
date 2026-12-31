class_name FactoryFinishes
extends RefCounted
## Acabats de l'interior de les tres fàbriques: maó pintat, sòcol industrial,
## formigó, acer reblat i vidrieres. La nau és el mateix model
## (`FB_PlantHall`, `FB_PlantRooms`, `FB_PlantRoof` i la dent `FB_PlantBay*`) i
## aquí cada fàbrica hi posa els seus colors.

## `paint`: pintura del maó i quanta en queda. `dado`: color del sòcol.
## `soot`: brutícia de l'ofici.
const PALETTE := {
	"conserves": {"paint": Color(0.70, 0.69, 0.60), "amount": 0.83, "dado": Color(0.10, 0.265, 0.27), "line": Color(0.55, 0.53, 0.44),
		"tile": [Color(0.66, 0.66, 0.58), Color(0.66, 0.66, 0.58), Color(0.10, 0.24, 0.26)], "soot": 0.42},
	"hierros": {"paint": Color(0.50, 0.47, 0.41), "amount": 0.50, "dado": Color(0.115, 0.125, 0.13), "line": Color(0.55, 0.39, 0.08),
		"tile": [Color(0.55, 0.54, 0.47), Color(0.55, 0.54, 0.47), Color(0.16, 0.17, 0.17)], "soot": 0.75},
	"textiles": {"paint": Color(0.74, 0.67, 0.52), "amount": 0.78, "dado": Color(0.155, 0.27, 0.17), "line": Color(0.60, 0.53, 0.36),
		"tile": [Color(0.68, 0.64, 0.51), Color(0.68, 0.64, 0.51), Color(0.17, 0.29, 0.18)], "soot": 0.45},
}


static func materials(theme: String) -> Dictionary:
	var p: Dictionary = PALETTE.get(theme, PALETTE["conserves"])
	var soot: float = p["soot"]
	return {
		"MAT_PlantWall": _brick(p["paint"], p["amount"], soot),
		"MAT_PlantDado": _paint("MAT_PlantDado", p["dado"], 0.80, 0.42),
		"MAT_PlantLine": _paint("MAT_PlantLine", p["line"], 0.72, 0.55),
		"MAT_PlantConcrete": concrete("MAT_PlantConcrete", Color(0.52, 0.50, 0.455), soot),
		"MAT_PlantPlaster": _plaster(Color(0.70, 0.665, 0.57), soot),
		"MAT_PlantDeck": _wood(Color(0.50, 0.455, 0.37)),
		"MAT_PlantSteel": _steel("MAT_PlantSteel", Color(0.165, 0.20, 0.19)),
		"MAT_PlantFrame": _steel("MAT_PlantFrame", Color(0.13, 0.175, 0.16)),
		"MAT_PlantShutter": _steel("MAT_PlantShutter", Color(0.30, 0.325, 0.30)),
		"MAT_PlantTile": CasaRasoFinishes.tiles("concrete036", Vector2(0.15, 0.15), p["tile"],
			{"grain_amount": 0.10, "gloss": 0.85, "wear": 0.2, "cap_height": 1.80, "cap_size": 0.10, "dirt_amount": 0.55, "broken_amount": 0.012}),
		"MAT_PlantGlass": glass("MAT_PlantGlass", 1.15),
		"MAT_PlantSkylight": glass("MAT_PlantSkylight", 1.5),
	}


## Maó amb la pintura que salta: el que en queda depèn de cada fàbrica.
static func _brick(paint: Color, amount: float, soot: float) -> ShaderMaterial:
	return PbrShaderMaterial.make("MAT_PlantWall", {
		"layer": "paintedplaster017", "layer_amount": amount, "layer_tint": paint, "layer_scale": 0.30,
		"folder": "bricks023", "tint": Color(0.62, 0.42, 0.32), "roughness": 0.90, "uv_scale": 0.62, "normal": 1.3,
		"rough_tex_mix": 0.7, "edge_strength": 0.0, "streak_noise": true, "streak": 0.34, "grime_color": Color(0.10, 0.085, 0.065),
		"grime_amount": soot, "variation": 0.16, "low_damp": 0.10})


static func _paint(mat_name: String, color: Color, amount: float, roughness: float) -> ShaderMaterial:
	return PbrShaderMaterial.make(mat_name, {
		"layer": "paintedplaster017", "layer_amount": amount, "layer_tint": color, "layer_scale": 0.55,
		"folder": "concrete034", "tint": Color(0.55, 0.52, 0.46), "roughness": roughness, "uv_scale": 0.6, "normal": 0.9,
		"edge_strength": 0.25, "edge_color": Color(0.50, 0.47, 0.41), "streak_noise": true, "streak": 0.12,
		"grime_color": Color(0.055, 0.048, 0.04), "grime_amount": 0.65, "variation": 0.14, "low_damp": 0.22})


static func concrete(mat_name: String, color: Color, soot := 0.5) -> ShaderMaterial:
	return PbrShaderMaterial.make(mat_name, {
		"folder": "concrete034", "tint": color, "roughness": 0.88, "uv_scale": 0.55, "normal": 1.0, "edge_strength": 0.35,
		"edge_color": color.lightened(0.18), "edge_roughness": 0.9, "streak_noise": true, "streak": 0.26,
		"grime_color": Color(0.085, 0.072, 0.055), "grime_amount": soot, "variation": 0.16, "low_damp": 0.15})


static func _plaster(color: Color, soot: float) -> ShaderMaterial:
	return PbrShaderMaterial.make("MAT_PlantPlaster", {
		"layer": "plaster001", "layer_amount": 0.90, "layer_tint": color, "layer_scale": 0.36,
		"folder": "concrete034", "tint": Color(0.52, 0.48, 0.41), "roughness": 0.87, "uv_scale": 0.5, "normal": 0.9,
		"edge_strength": 0.0, "streak_noise": true, "streak": 0.36, "grime_color": Color(0.13, 0.11, 0.075),
		"grime_amount": soot, "variation": 0.14, "low_damp": 0.10})


static func _wood(color: Color) -> ShaderMaterial:
	return PbrShaderMaterial.make("MAT_PlantDeck", {
		"folder": "wood066", "tint": color, "roughness": 0.86, "uv_scale": 0.55, "normal": 1.0, "rough_tex_mix": 0.7,
		"edge_strength": 0.2, "edge_color": color.darkened(0.3), "streak_noise": true, "streak": 0.20,
		"grime_color": Color(0.07, 0.055, 0.04), "grime_amount": 0.55, "variation": 0.20, "low_damp": 0.0})


## Acer pintat amb el rovell als cantells.
static func _steel(mat_name: String, color: Color) -> ShaderMaterial:
	return PbrShaderMaterial.make(mat_name, {
		"folder": "paintedplaster017", "tint": color, "roughness": 0.52, "metallic": 0.10, "uv_scale": 0.8, "normal": 0.5,
		"edge_strength": 0.62, "edge_color": Color(0.27, 0.145, 0.08), "edge_roughness": 0.85, "edge_metallic": 0.1,
		"streak_noise": true, "streak": 0.22, "grime_color": Color(0.12, 0.065, 0.035), "grime_amount": 0.5, "variation": 0.14, "low_damp": 0.1})


## Vidre armat brut: deixa passar el sol i es veu clar de dia.
static func glass(mat_name: String, energy: float) -> StandardMaterial3D:
	var mat := CasaRasoFinishes.window_material()
	mat.resource_name = mat_name
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color.a = 0.90
	mat.emission = Color(0.80, 0.87, 0.93)
	mat.uv1_scale = Vector3.ONE * 0.28
	mat.emission_energy_multiplier = lerpf(0.04, energy, CasaRasoFinishes.daylight())
	return mat


## Solera de formigó remolinat en lloses de 5 m, amb juntes i tolls.
static func hall_floor(theme: String) -> ShaderMaterial:
	var tone := Color(0.335, 0.325, 0.295) if theme == "hierros" else Color(0.43, 0.42, 0.375)
	return CasaRasoFinishes.tiles("concrete034", Vector2(5.0, 5.0), [tone, tone, tone],
		{"grain_amount": 0.95, "tex_scale": 0.38, "gloss": 0.42, "wear": 0.75, "joint": 0.007, "joint_color": Color(0.05, 0.045, 0.04),
		"dirt_amount": 0.78 if theme == "hierros" else 0.62, "broken_amount": 0.0, "puddle_amount": 0.60})


static func room_floor(theme: String, wet: bool) -> ShaderMaterial:
	var tile: Array = PALETTE.get(theme, PALETTE["conserves"])["tile"]
	if wet:
		return CasaRasoFinishes.tiles("concrete036", Vector2(0.20, 0.20), [Color(0.36, 0.205, 0.14), Color(0.36, 0.205, 0.14), Color(0.36, 0.205, 0.14)],
			{"grain_amount": 0.35, "gloss": 0.45, "wear": 0.6, "dirt_amount": 0.6, "broken_amount": 0.012, "joint": 0.004})
	return CasaRasoFinishes.tiles("terrazzo005", Vector2(0.30, 0.30), [Color(0.44, 0.41, 0.335), tile[2], tile[2]],
		{"pattern": 4, "grain_amount": 0.55, "tex_scale": 1.1, "gloss": 0.58, "wear": 0.65, "dirt_amount": 0.6, "broken_amount": 0.012})


## Maó sense pintar, per a l'enderroc.
static func brick_rubble(color: Color) -> ShaderMaterial:
	return PbrShaderMaterial.make("MAT_BrickRubble", {
		"folder": "concrete034", "tint": color, "roughness": 0.93, "uv_scale": 1.2, "normal": 1.2, "edge_strength": 0.3,
		"edge_color": color.lightened(0.2), "edge_roughness": 0.95, "streak_noise": true, "streak": 0.1,
		"grime_color": Color(0.09, 0.06, 0.045), "grime_amount": 0.5, "variation": 0.2, "low_damp": 0.0})
