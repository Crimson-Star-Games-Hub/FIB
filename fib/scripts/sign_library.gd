class_name SignLibrary
extends RefCounted
## Cares de rètol pintades i envellides (PNG RGBA a `assets/materials/signs/`)
## per substituir les antigues `Label3D` de tipografia única.
##
## Cada textura porta la seva pròpia tipografia, emblema o dibuix, marc i
## desgast; el manifest (`manifest.json`, generat per `tools/make_signs.py`)
## aparella `estil|TEXT` amb el fitxer. La cara es col·loca com una `QuadMesh`
## amb `StandardMaterial3D` il·luminat (PBR rugós, com una placa pintada) i
## alpha scissor, per davant de la placa existent (que continua fent de gruix i
## de suport). Així els rètols queden subjectes a la llum i a la foscor de
## l'escena en lloc de brillar sempre. Si una textura falta, els constructors
## poden mantenir la `Label3D` de reserva, també amb `shaded = true`.

const ROOT := "res://assets/materials/signs/"
const MANIFEST_PATH := ROOT + "manifest.json"
const ALPHA_CUTOFF := 0.34

const ACCENTS := {
	"Á": "A", "À": "A", "Ä": "A", "Â": "A", "Ã": "A", "Å": "A",
	"É": "E", "È": "E", "Ë": "E", "Ê": "E",
	"Í": "I", "Ì": "I", "Ï": "I", "Î": "I",
	"Ó": "O", "Ò": "O", "Ö": "O", "Ô": "O", "Õ": "O",
	"Ú": "U", "Ù": "U", "Ü": "U", "Û": "U",
	"Ç": "C", "Ñ": "N", "·": "",
}

static var _loaded := false
static var _entries: Dictionary = {}
static var _textures: Dictionary = {}
static var _materials: Dictionary = {}
static var _missing: Dictionary = {}


static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	if not FileAccess.file_exists(MANIFEST_PATH):
		return
	var txt := FileAccess.get_file_as_string(MANIFEST_PATH)
	var parsed = JSON.parse_string(txt)
	if parsed is Dictionary:
		_entries = parsed


## Normalitza un text com el guió de `make_signs.py` (majúscules, sense
## accents, separadors a guió baix).
static func slug(text: String) -> String:
	var out := ""
	var up := text.to_upper()
	for i in range(up.length()):
		var ch := up[i]
		if ACCENTS.has(ch):
			ch = String(ACCENTS[ch])
		var code := ch.unicode_at(0)
		var is_alnum := (code >= 48 and code <= 57) or (code >= 65 and code <= 90)
		out += ch if is_alnum else "_"
	while out.begins_with("_"):
		out = out.substr(1)
	while out.ends_with("_"):
		out = out.substr(0, out.length() - 1)
	return out


static func key_for(text: String, style: String) -> String:
	return style + "|" + slug(text)


static func has_text(text: String, style: String) -> bool:
	_ensure_loaded()
	return _entries.has(key_for(text, style))


static func aspect_for(text: String, style: String) -> float:
	_ensure_loaded()
	var entry = _entries.get(key_for(text, style))
	if entry is Dictionary:
		return float(entry.get("aspect", 3.0))
	return 3.0


static func style_for_raso(text: String) -> String:
	match text:
		"PLAZA MAYOR":
			return "plaza"
		"HOSPITAL GENERAL", "SERVICIOS GENERALES":
			return "hospital_ext"
		"URGENCIAS":
			return "hospital_red"
		"APARCAMIENTO", "MERCADO":
			return "market"
		"ANTIGUA GASOLINERA":
			return "gas"
		"RECEPCIÓN":
			return "motel_ext"
		"CONSERVAS DEL MAR", "HIERROS DEL MAR", "TEXTILES RUIZ":
			return "factory"
		"EL RASO":
			return "welcome"
	return "factory"


static func style_for_hospital(text: String) -> String:
	if text == "URGENCIAS":
		return "hospital_red"
	return "hospital"


static func style_for_motel(text: String) -> String:
	if text.begins_with("HABITACIÓN"):
		return "motel_room"
	return "motel"


static func style_for_painted(text: String) -> String:
	if text == "FARO DE EL RASO":
		return "painted_dark"
	return "painted"


static func _load_texture(text: String, style: String) -> Texture2D:
	_ensure_loaded()
	var key := key_for(text, style)
	if _textures.has(key):
		return _textures[key]
	if _missing.has(key):
		return null
	var entry = _entries.get(key)
	if not (entry is Dictionary):
		_missing[key] = true
		return null
	var path: String = ROOT + String(entry.get("file", ""))
	if not ResourceLoader.exists(path):
		_missing[key] = true
		return null
	var tex := load(path) as Texture2D
	if tex == null:
		_missing[key] = true
		return null
	_textures[key] = tex
	return tex


static func material_for(text: String, style: String, billboard := false) -> StandardMaterial3D:
	var key := key_for(text, style) + ("|bb" if billboard else "")
	if _materials.has(key):
		return _materials[key]
	var tex := _load_texture(text, style)
	if tex == null:
		return null
	var mat := StandardMaterial3D.new()
	mat.resource_name = "MAT_Sign_" + key.replace("|", "_")
	mat.albedo_texture = tex
	mat.albedo_color = Color.WHITE
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat.alpha_scissor_threshold = ALPHA_CUTOFF
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	mat.roughness = 0.92
	mat.metallic = 0.0
	mat.metallic_specular = 0.2
	mat.cull_mode = BaseMaterial3D.CULL_BACK
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if billboard:
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_materials[key] = mat
	return mat


## Crea la cara del rètol dins `parent` (posició local `local_pos`, mirant cap
## a +Z). Retorna `null` si no existeix textura per a aquest text i estil.
static func make_face(parent: Node, text: String, size_m: Vector2, local_pos: Vector3,
		style: String, opts: Dictionary = {}) -> MeshInstance3D:
	if parent == null:
		return null
	var billboard := bool(opts.get("billboard", false))
	var mat := material_for(text, style, billboard)
	if mat == null:
		return null
	var quad := QuadMesh.new()
	quad.size = Vector2(maxf(size_m.x, 0.02), maxf(size_m.y, 0.02))
	var mi := MeshInstance3D.new()
	mi.name = String(opts.get("name", "SignFace"))
	mi.mesh = quad
	mi.material_override = mat
	mi.position = local_pos
	mi.rotation = opts.get("rotation", Vector3.ZERO)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta(&"sign_text", text)
	mi.set_meta(&"sign_style", style)
	mi.add_to_group("fib_sign_face")
	parent.add_child(mi)
	return mi


## Cara de mida fixada per l'amplada, conservant la proporció de la textura.
static func make_face_width(parent: Node, text: String, width_m: float, local_pos: Vector3,
		style: String, opts: Dictionary = {}) -> MeshInstance3D:
	var asp := aspect_for(text, style)
	var h := maxf(0.05, width_m / maxf(0.2, asp))
	return make_face(parent, text, Vector2(width_m, h), local_pos, style, opts)


static func manifest_count() -> int:
	_ensure_loaded()
	return _entries.size()


static func entry_names() -> Array:
	_ensure_loaded()
	return _entries.keys()
