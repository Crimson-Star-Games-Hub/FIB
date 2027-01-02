extends RefCounted
## Materials i **estils de façana** de Ciudad Caos 2.0.
##
## Un estil diu com són les obertures i el mur d'una cara: `caos_facade.gdshader`
## els dibuixa tots amb un sol material. Afegir un tipus d'edifici és afegir una
## fila a `STYLES`; el color i la llavor surten de la fitxa de cada edifici.

const RUINA := preload("res://scripts/caos_ruina.gd")
const PBR := preload("res://scripts/pbr_material_library.gd")
const SHADER := preload("res://shaders/caos_facade.gdshader")
const WOUNDED_SHADER := preload("res://shaders/caos_facade_ferida.gdshader")
const FOLIAGE := preload("res://shaders/foliage.gdshader")
const TEX := "res://assets/materials/caos_ensanche/"
const TEX_ARRABAL := "res://assets/materials/caos_arrabal/"
const TEX_CASCO := "res://assets/materials/caos_casco/"
const TEX_ESTACION := "res://assets/materials/caos_estacion/"

const PLASTER := 0.0
const BRICK := 1.0
const CONCRETE := 2.0
const STONE := 3.0
const GRANITE := 4.0
const MOSAIC := 5.0

## Per estil:
##   `cell`: amplada desitjada de la cel·la (s'ajusta perquè n'hi càpiguen de senceres)
##   `opening`: [alçada de planta, amplada, alçada, ampit] de la finestra
##   `joinery`: [fondària del brancal, porta de balcó cada n, fulles, cantell de forjat vist]
##   `life`: [persianes, cortines, llums enceses, vidres trencats], de 0 a 1
##   `wall`: [mur, guix caigut, brutícia, persiana (0 cap, 1 PVC, 2 metàl·lica)]
##   `frame`: color de la fusteria
const STYLES := {
	&"mitgera": {"cell": 4.0, "opening": [3.0, 0.0, 0.0, 0.0], "joinery": [0.1, 0, 1, 0.0],
		"life": [0, 0, 0, 0], "wall": [PLASTER, 0.40, 0.75, 0], "frame": Color(0.3, 0.3, 0.3)},
	&"maons": {"cell": 4.0, "opening": [3.0, 0.0, 0.0, 0.0], "joinery": [0.1, 0, 1, 0.0],
		"life": [0, 0, 0, 0], "wall": [BRICK, 0.0, 0.5, 0], "frame": Color(0.3, 0.3, 0.3)},
	&"coberta": {"cell": 4.0, "opening": [3.0, 0.0, 0.0, 0.0], "joinery": [0.1, 0, 1, 0.0],
		"life": [0, 0, 0, 0], "wall": [CONCRETE, 0.0, 0.6, 0], "frame": Color(0.3, 0.3, 0.3)},
	&"avinguda_guix": {"cell": 3.1, "opening": [3.1, 1.75, 1.35, 1.0], "joinery": [0.24, 2, 2, 0.0],
		"life": [0.62, 0.45, 0.05, 0.05], "wall": [PLASTER, 0.34, 0.6, 1], "frame": Color(0.62, 0.62, 0.60)},
	&"avinguda_mao": {"cell": 3.1, "opening": [3.1, 1.60, 1.35, 1.0], "joinery": [0.24, 2, 2, 0.26],
		"life": [0.68, 0.45, 0.05, 0.06], "wall": [BRICK, 0.0, 0.6, 1], "frame": Color(0.20, 0.15, 0.11)},
	&"avinguda_cinta": {"cell": 3.2, "opening": [3.1, 3.02, 1.55, 1.0], "joinery": [0.16, 0, 3, 0.0],
		"life": [0.34, 0.50, 0.05, 0.08], "wall": [MOSAIC, 0.0, 0.55, 1], "frame": Color(0.52, 0.53, 0.53)},
	&"popular_mao": {"cell": 2.8, "opening": [2.9, 1.30, 1.20, 1.0], "joinery": [0.18, 2, 2, 0.24],
		"life": [0.72, 0.42, 0.10, 0.10], "wall": [BRICK, 0.0, 0.85, 1], "frame": Color(0.50, 0.50, 0.48)},
	&"popular_guix": {"cell": 2.8, "opening": [2.9, 1.30, 1.20, 1.0], "joinery": [0.18, 2, 2, 0.0],
		"life": [0.72, 0.42, 0.10, 0.10], "wall": [PLASTER, 0.45, 0.95, 1], "frame": Color(0.50, 0.50, 0.48)},
	&"popular_formigo": {"cell": 2.8, "opening": [2.9, 1.30, 1.20, 1.0], "joinery": [0.22, 2, 2, 0.0],
		"life": [0.72, 0.42, 0.10, 0.12], "wall": [CONCRETE, 0.0, 0.95, 1], "frame": Color(0.44, 0.44, 0.42)},
	&"celosia": {"cell": 0.42, "opening": [0.42, 0.29, 0.29, 0.065], "joinery": [0.16, 0, 1, 0.0],
		"life": [0, 0, 0, 1.0], "wall": [CONCRETE, 0.0, 0.8, 0], "frame": Color(0.3, 0.3, 0.3)},
	&"historic": {"cell": 3.1, "opening": [3.4, 1.15, 2.35, 0.12], "joinery": [0.30, 1, 2, 0.0],
		"life": [0.40, 0.55, 0.04, 0.06], "wall": [PLASTER, 0.38, 0.6, 1], "frame": Color(0.17, 0.23, 0.18)},
	&"carreu": {"cell": 4.0, "opening": [3.0, 0.0, 0.0, 0.0], "joinery": [0.1, 0, 1, 0.0],
		"life": [0, 0, 0, 0], "wall": [STONE, 0.0, 0.85, 0], "frame": Color(0.3, 0.3, 0.3)},
	&"vidriera": {"cell": 2.0, "opening": [4.0, 1.93, 3.30, 0.35], "joinery": [0.20, 0, 1, 0.0],
		"life": [0.05, 0.35, 0.05, 0.16], "wall": [STONE, 0.0, 0.4, 0], "frame": Color(0.16, 0.15, 0.14)},
	&"deco": {"cell": 3.0, "odd": true, "opening": [3.7, 1.55, 2.35, 0.62], "joinery": [0.34, 0, 3, 0.0],
		"life": [0.0, 0.88, 0.42, 0.0], "wall": [STONE, 0.0, 0.10, 0], "frame": Color(0.50, 0.36, 0.13)},
	&"deco_baix": {"cell": 3.0, "odd": true, "opening": [4.8, 1.85, 3.15, 0.75], "joinery": [0.40, 0, 2, 0.0],
		"life": [0.0, 0.70, 0.55, 0.0], "wall": [GRANITE, 0.0, 0.06, 0], "frame": Color(0.50, 0.36, 0.13)},
	&"botiga": {"cell": 4.0, "opening": [4.6, 3.35, 2.60, 0.42], "joinery": [0.34, 0, 2, 0.0],
		"life": [0.70, 0.20, 0.04, 0.35], "wall": [GRANITE, 0.0, 0.8, 2], "frame": Color(0.34, 0.33, 0.31)},
	&"baix_popular": {"cell": 2.8, "opening": [3.4, 1.60, 1.75, 0.85], "joinery": [0.22, 0, 2, 0.0],
		"life": [0.78, 0.25, 0.08, 0.20], "wall": [PLASTER, 0.50, 1.0, 2], "frame": Color(0.34, 0.33, 0.31)},
	&"torre": {"cell": 2.6, "opening": [3.35, 2.52, 1.75, 1.35], "joinery": [0.12, 0, 2, 0.0],
		"life": [0.22, 0.45, 0.10, 0.14], "wall": [CONCRETE, 0.0, 0.8, 1], "frame": Color(0.24, 0.24, 0.23)},
	&"local": {"cell": 2.8, "opening": [3.4, 2.20, 2.34, 0.14], "joinery": [0.30, 0, 2, 0.0],
		"life": [0.72, 0.15, 0.05, 0.28], "wall": [PLASTER, 0.42, 1.0, 2], "frame": Color(0.34, 0.33, 0.31)},
	&"terrat": {"cell": 2.8, "opening": [2.6, 0.9, 0.9, 1.0], "joinery": [0.16, 0, 1, 0.0],
		"life": [0.2, 0.0, 0.0, 0.5], "wall": [PLASTER, 0.42, 0.8, 0], "frame": Color(0.34, 0.33, 0.31)},
}

## El relleu del guix pintat, rebaixat: la xapa gairebé és llisa.
const METAL_RELIEF := 0.12

static var _shared: Dictionary = {}


static func style_index(style: StringName) -> int:
	return STYLES.keys().find(style)


## Material compartit de totes les façanes.
static func skin() -> ShaderMaterial:
	if _shared.has(&"skin"):
		return _shared[&"skin"]
	var mat := ShaderMaterial.new()
	mat.resource_name = "MAT_CaosFacana"
	mat.shader = SHADER
	for entry: Array in [["plaster", "paintedplaster017"], ["concrete", "concrete034"]]:
		mat.set_shader_parameter(entry[0] + "_tex", PbrShaderMaterial.load_tex(entry[1], "color"))
		mat.set_shader_parameter(entry[0] + "_normal", PbrShaderMaterial.load_tex(entry[1], "normal"))
		mat.set_shader_parameter(entry[0] + "_orm", PbrShaderMaterial.load_tex(entry[1], "orm"))
	for field: String in ["opening", "joinery", "life", "wall"]:
		var rows := PackedVector4Array()
		for style: StringName in STYLES:
			var v: Array = STYLES[style][field]
			rows.append(Vector4(float(v[0]), float(v[1]), float(v[2]), float(v[3])))
		mat.set_shader_parameter(field, rows)
	var frames := PackedVector4Array()
	for style: StringName in STYLES:
		var c := (STYLES[style]["frame"] as Color).srgb_to_linear()
		frames.append(Vector4(c.r, c.g, c.b, 1.0))
	mat.set_shader_parameter("frame_color", frames)
	mat.set_shader_parameter("ruin", RUINA.ESTAT)
	_shared[&"skin"] = mat
	return mat


## Pell pròpia d'un edifici amb ferides (`caos_ferida.gd`).
static func wounded_skin(wounds: Array) -> ShaderMaterial:
	var mat := skin().duplicate() as ShaderMaterial
	mat.shader = WOUNDED_SHADER
	var at := PackedVector3Array()
	var size := PackedVector3Array()
	for w: Dictionary in wounds:
		at.append(w["centre"])
		size.append(w["radis"])
	at.resize(RUINA.MAX_WOUNDS)
	size.resize(RUINA.MAX_WOUNDS)
	mat.set_shader_parameter("wounds", wounds.size())
	mat.set_shader_parameter("ruin", 1.0)
	mat.set_shader_parameter("wound_at", at)
	mat.set_shader_parameter("wound_size", size)
	return mat


## Materials de les peces amb volum. El color és al vèrtex, i per això tots els
## edificis fan servir els mateixos.
static func pieces() -> Dictionary:
	if _shared.has(&"pieces"):
		return _shared[&"pieces"]
	var out := {
		&"pell": skin(),
		&"obra": _tinted(&"paint_white", "MAT_CaosObra", 0.88),
		&"formigo": _tinted(&"concrete", "MAT_CaosFormigo", 0.90),
		&"metall": _tinted(&"paint_white", "MAT_CaosMetall", 0.45),
		&"xapa": _tinted(&"paint_white", "MAT_CaosXapa", 0.42),
		&"tela": _tela(),
		&"llauto": _deco(&"gold", "MAT_CaosLlauto", Color(0.86, 0.64, 0.27), 0.28),
		&"granit": _deco(&"marble", "MAT_CaosGranit", Color(0.10, 0.10, 0.12), 0.22),
		&"vidre": GlassMaterial.window(Color(0.10, 0.13, 0.13), 0.55),
		&"llum": PBR.make_emissive(&"paint_white", Color(1.0, 0.72, 0.38), 1.6),
		&"retol": _atlas(TEX + "signs.png", "MAT_CaosRetols"),
		&"fulla": leaves(),
	}
	# Fruita, terra i altres menudeses: la mateixa obra, però sense ombra.
	out[&"menut"] = out[&"obra"]
	for key: StringName in [&"metall", &"xapa"]:
		(out[key] as StandardMaterial3D).normal_scale = METAL_RELIEF
	(out[&"vidre"] as Material).resource_name = "MAT_CaosVidre"
	(out[&"llum"] as Material).resource_name = "MAT_CaosLlum"
	_shared[&"pieces"] = out
	return out


## La tela oneja amb el vent (shaders/caos_tela.gdshader): sense això els
## tendals, faldons i roba estesa de Caos eren papers enganxats.
static func _tela() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/caos_tela.gdshader")
	var path := "res://assets/materials/ambientcg/fabric019/fabric019_color.jpg"
	if ResourceLoader.exists(path):
		mat.set_shader_parameter("albedo_tex", load(path))
	mat.set_shader_parameter("texture_scale", 1.2)
	mat.resource_name = "MAT_CaosTela"
	return mat


static func _tinted(id: StringName, mat_name: String, roughness: float) -> StandardMaterial3D:
	var mat := PBR.make(id)
	mat.albedo_color = Color.WHITE
	mat.roughness = roughness * 1.5
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.uv1_world_triplanar = true
	mat.resource_name = mat_name
	return mat


static func _deco(id: StringName, mat_name: String, color: Color, roughness: float) -> StandardMaterial3D:
	var mat := PBR.make(id)
	mat.albedo_color = PBR.tint_for(id, color)
	mat.roughness = roughness
	mat.uv1_world_triplanar = true
	mat.resource_name = mat_name
	return mat


## Planxa pintada amb l'atles de rètols: relleu i rugositat del guix pintat.
static func _atlas(file: String, mat_name: String) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.resource_name = mat_name
	mat.albedo_texture = load(file) as Texture2D
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.normal_enabled = true
	mat.normal_texture = PbrShaderMaterial.load_tex("paintedplaster017", "normal")
	mat.normal_scale = 0.25
	mat.roughness = 0.9
	mat.roughness_texture = PbrShaderMaterial.load_tex("paintedplaster017", "orm")
	mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	# La planxa del darrere és de metall, que ja s'avança: sense això, de lluny tapava les lletres.
	SurfaceLift.apply_over(mat)
	return mat


## Rètols d'El Arrabal. Només es carreguen al districte que els fa servir.
static func arrabal_signs() -> StandardMaterial3D:
	if not _shared.has(&"retols_arrabal"):
		_shared[&"retols_arrabal"] = _atlas(TEX_ARRABAL + "signs.png", "MAT_CaosRetolsArrabal")
	return _shared[&"retols_arrabal"]


## Rètols d'El Casco Viejo.
static func casco_signs() -> StandardMaterial3D:
	if not _shared.has(&"retols_casco"):
		_shared[&"retols_casco"] = _atlas(TEX_CASCO + "signs.png", "MAT_CaosRetolsCasco")
	return _shared[&"retols_casco"]


## Rètols de La Estación.
static func estacion_signs() -> StandardMaterial3D:
	if not _shared.has(&"retols_estacio"):
		_shared[&"retols_estacio"] = _atlas(TEX_ESTACION + "signs.png", "MAT_CaosRetolsEstacio")
	return _shared[&"retols_estacio"]


## Pintura del dipòsit d'aigua.
static func tank_mural() -> StandardMaterial3D:
	if not _shared.has(&"diposit"):
		_shared[&"diposit"] = _atlas(TEX_ESTACION + "tank.png", "MAT_CaosDiposit")
	return _shared[&"diposit"]


## Pintura mural, amb alfa on ha saltat.
static func murals() -> StandardMaterial3D:
	if not _shared.has(&"murals"):
		var mat := _atlas(TEX_ARRABAL + "murals.png", "MAT_CaosMurals")
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		mat.alpha_scissor_threshold = 0.5
		mat.albedo_color = Color(0.86, 0.83, 0.78)
		_shared[&"murals"] = mat
	return _shared[&"murals"]


## Fulles de palmera, taronger i buguenvíl·lea: un sol atles amb alfa.
static func leaves() -> ShaderMaterial:
	if _shared.has(&"leaves"):
		return _shared[&"leaves"]
	var mat := ShaderMaterial.new()
	mat.resource_name = "MAT_CaosFulles"
	mat.shader = FOLIAGE
	mat.set_shader_parameter("albedo_tex", load(TEX + "plants.png") as Texture2D)
	mat.set_shader_parameter("roughness", 0.7)
	mat.set_shader_parameter("tone_variation", 0.0)
	_shared[&"leaves"] = mat
	return mat
