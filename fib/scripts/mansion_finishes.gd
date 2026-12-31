class_name MansionFinishes
extends RefCounted
## Acabats de l'interior de la mansió: pedra, marbre negre, guix, papers amb
## purpurina, i els terres de marbre i de parquet. El Banquet passa abans del
## col·lapse: tot és net i encerat, amb només l'ús de cada dia.

const MARBLE_SHADER := preload("res://shaders/deco_marble.gdshader")
const PARQUET_SHADER := preload("res://shaders/parquet.gdshader")

static var _cache := {}


static func shell_materials() -> Dictionary:
	if not _cache.is_empty():
		return _cache
	_cache = {
		"MAT_ManStone": stone(),
		"MAT_ManBlack": black(),
		"MAT_ManPlaster": plaster("MAT_ManPlaster", Color(0.70, 0.64, 0.52)),
		"MAT_ManPaint": plaster("MAT_ManPaint", Color(0.68, 0.655, 0.58)),
		"MAT_ManBurl": burl(),
		"MAT_ManBronze": bronze(),
		"MAT_ManTile": wall_tile(),
		"MAT_ManCove": cove(),
		"MAT_ManMirror": mirror(),
		"MAT_ManPaperFans": paper("fans"),
		"MAT_ManPaperScales": paper("scales"),
		"MAT_ManPaperLilies": paper("lilies"),
		"MAT_ManRunner": runner(Color(0.27, 0.035, 0.04)),
		"MAT_ManRunnerEdge": runner(Color(0.42, 0.29, 0.12)),
	}
	return _cache


static func _clean(mat_name: String, folder: String, tint: Color, rough: float, scale: float, extra := {}) -> ShaderMaterial:
	var def := {
		"folder": folder, "tint": tint, "roughness": rough, "uv_scale": scale, "normal": 0.6,
		"edge_strength": 0.0, "streak": 0.0, "low_damp": 0.0, "rust": 0.0,
		"grime_color": Color(0.10, 0.08, 0.055), "grime_amount": 0.30, "variation": 0.10}
	def.merge(extra, true)
	return PbrShaderMaterial.make(mat_name, def)


static func stone() -> ShaderMaterial:
	return _clean("MAT_ManStone", "marble012", Color(0.98, 0.84, 0.62), 0.42, 0.30, {"normal": 0.35, "clearcoat": 0.15})


static func black() -> ShaderMaterial:
	return _clean("MAT_ManBlack", "marble016", Color(0.34, 0.325, 0.31), 0.24, 0.55, {
		"normal": 0.15, "edge_strength": 0.25, "edge_color": Color(0.22, 0.20, 0.18), "edge_roughness": 0.35,
		"clearcoat": 0.35, "clearcoat_roughness": 0.12, "variation": 0.05})


static func plaster(mat_name: String, color: Color) -> ShaderMaterial:
	return _clean(mat_name, "plaster003", color, 0.86, 0.5, {"normal": 0.35})


static func burl() -> ShaderMaterial:
	return _clean("MAT_ManBurl", "wood066", Color(0.44, 0.255, 0.125), 0.34, 0.42, {
		"normal": 0.25, "clearcoat": 0.45, "clearcoat_roughness": 0.18, "variation": 0.22})


static func bronze() -> ShaderMaterial:
	return _clean("MAT_ManBronze", "metal009", Color(0.115, 0.085, 0.055), 0.42, 0.9, {
		"metallic": 0.85, "edge_strength": 0.5, "edge_color": Color(0.42, 0.30, 0.16), "edge_metallic": 1.0})


static func cove() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.resource_name = "MAT_ManCove"
	mat.albedo_color = Color(0.9, 0.78, 0.55)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.76, 0.44)
	mat.emission_energy_multiplier = 1.5
	return mat


## Mirall fumat: es recolza en la sonda de reflexió de la sala.
static func mirror() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.resource_name = "MAT_ManMirror"
	mat.albedo_color = Color(0.62, 0.57, 0.49)
	mat.metallic = 1.0
	mat.roughness = 0.09
	mat.albedo_texture = PbrShaderMaterial.load_tex("plaster003", "color")
	mat.normal_enabled = true
	mat.normal_texture = PbrShaderMaterial.load_tex("plaster003", "normal")
	mat.normal_scale = 0.03
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3.ONE * 0.2
	return mat


static func paper(kind: String) -> ShaderMaterial:
	var mat := _clean("MAT_ManPaper" + kind, "paper" + kind, Color(1, 1, 1), 0.80, 0.95, {"normal": 0.7, "variation": 0.08})
	mat.set_shader_parameter("metallic_base", 0.0)
	return mat


static func runner(color: Color) -> ShaderMaterial:
	return _clean("MAT_ManRunner", "fabric019", color, 0.96, 1.6, {"normal": 1.1})


## Rajola blanca de metro amb junta fina, cuina i serveis.
static func wall_tile() -> ShaderMaterial:
	return _clean("MAT_ManTile", "metrotile", Color(0.95, 0.95, 0.94), 0.17, 1.25, {"normal": 0.9, "clearcoat": 0.3})


static func marble(rect: Rect2, slab := 1.5, border := 0.9, sun := Vector3.ZERO, params := {}) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.resource_name = "MAT_ManMarbleFloor"
	mat.shader = MARBLE_SHADER
	mat.set_shader_parameter("dark_tex", PbrShaderMaterial.load_tex("marble016", "color"))
	mat.set_shader_parameter("light_tex", PbrShaderMaterial.load_tex("marble012", "color"))
	mat.set_shader_parameter("dark_tint", Color(0.36, 0.34, 0.32))
	mat.set_shader_parameter("light_tint", Color(1.0, 0.86, 0.66))
	mat.set_shader_parameter("room_center", rect.get_center())
	mat.set_shader_parameter("room_half", rect.size * 0.5)
	mat.set_shader_parameter("slab", slab)
	mat.set_shader_parameter("border", border)
	mat.set_shader_parameter("sun", sun)
	for key in params:
		mat.set_shader_parameter(key, params[key])
	return mat


static func parquet(rect: Rect2, params := {}) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.resource_name = "MAT_ManParquet"
	mat.shader = PARQUET_SHADER
	mat.set_shader_parameter("albedo_tex", PbrShaderMaterial.load_tex("wood060", "color"))
	mat.set_shader_parameter("normal_tex", PbrShaderMaterial.load_tex("wood060", "normal"))
	mat.set_shader_parameter("mean_color", TextureCalibration.MEAN_COLOR["wood060"])
	mat.set_shader_parameter("room_center", rect.get_center())
	mat.set_shader_parameter("room_half", rect.size * 0.5)
	for key in params:
		mat.set_shader_parameter(key, params[key])
	return mat


## Escacat de cuina, blanc trencat i negre.
static func kitchen_floor() -> ShaderMaterial:
	return CasaRasoFinishes.tiles("concrete036", Vector2(0.40, 0.40),
		[Color(0.50, 0.475, 0.40), Color(0.055, 0.053, 0.05), Color(0.055, 0.053, 0.05)],
		{"pattern": 4, "grain_amount": 0.35, "gloss": 0.66, "wear": 0.25, "dirt_amount": 0.28,
		"broken_amount": 0.0, "joint": 0.0016})


static func apply(node: Node) -> void:
	CasaRasoFinishes.apply(node, shell_materials())
