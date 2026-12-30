class_name CharacterPreview
extends SubViewportContainer
## Previsualització 3D del personatge del jugador (Fase E).
##
## Mostra el cos base en roba interior amb la peça de dalt i la de baix que
## tingui equipades (`GameState.SLOT_TOP` / `SLOT_BOTTOM`), de manera que el
## jugador veu el resultat modular a la pantalla de personatge (C). S'actualitza
## quan canvia l'equipament o el gènere.

const PREVIEW_MIN_SIZE := Vector2(150, 200)
const CAMERA_POS := Vector3(0.0, 1.20, 3.35)
const CAMERA_TARGET := Vector3(0.0, 0.93, 0.0)
## En manera retrat (pantalla de creació) la càmera s'acosta al cap i a les
## espatlles per veure-hi bé el cabell, la barba, la forma de la cara i les arrugues.
const PORTRAIT_CAMERA_DISTANCE := 0.92
const PORTRAIT_CAMERA_Y_MALE := 1.62
const PORTRAIT_CAMERA_Y_FEMALE := 1.51
## En mode retrat el cap mira gairebé de front (petit balanceig) perquè es vegin
## bé les dues bandes de la mandíbula i la forma de la cara.
const PORTRAIT_YAW_SWAY := 0.13
const YAW_SPEED := 0.35
const BASE_YAW := 0.35

var _viewport: SubViewport
var _camera: Camera3D
var _character: ModularCharacter
var _look_key: String = ""
var _yaw := BASE_YAW
var _caption: Label
## Si és cert, `refresh_from_state()` mostra aquest perfil en lloc del de
## `GameState` (l'usa la pantalla de creació amb les tries en directe).
var _manual_profile: Dictionary = {}
var _manual_top: StringName = &""
var _manual_bottom: StringName = &""
var _portrait := false


func _ready() -> void:
	stretch = true
	custom_minimum_size = PREVIEW_MIN_SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	_viewport = SubViewport.new()
	_viewport.name = "PreviewViewport"
	_viewport.own_world_3d = true
	_viewport.transparent_bg = true
	visibility_changed.connect(_update_rendering)
	_update_rendering()
	_viewport.msaa_3d = Viewport.MSAA_2X
	_viewport.size = Vector2i(360, 480)
	add_child(_viewport)
	_build_stage()
	_build_character()
	GameState.equipment_changed.connect(_on_equipment_changed)
	refresh_from_state()


## Tancat no es dibuixa: cada retrat costava més d'un mil·lisegon per fotograma.
## (`UPDATE_WHEN_PARENT_VISIBLE` no serveix: mira el viewport pare, no el panell.)
func _update_rendering() -> void:
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS \
		if is_visible_in_tree() else SubViewport.UPDATE_DISABLED


func _build_stage() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.68, 0.66, 0.64)
	e.ambient_light_energy = 1.0
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	e.tonemap_exposure = 1.0
	e.tonemap_white = 6.0
	e.glow_enabled = true
	e.glow_intensity = 0.35
	e.glow_bloom = 0.05
	e.glow_hdr_threshold = 1.0
	env.environment = e
	_viewport.add_child(env)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-38, 28, 0)
	key.light_color = Color(1.0, 0.92, 0.80)
	key.light_energy = 2.1
	key.shadow_enabled = true
	key.shadow_blur = 2.0
	_viewport.add_child(key)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-18, -142, 0)
	rim.light_color = Color(0.62, 0.72, 1.0)
	rim.light_energy = 0.7
	_viewport.add_child(rim)
	var cam := Camera3D.new()
	cam.position = CAMERA_POS
	cam.fov = 28.0
	cam.current = true
	_viewport.add_child(cam)
	cam.look_at_from_position(CAMERA_POS, CAMERA_TARGET, Vector3.UP)
	_camera = cam


func _build_character() -> void:
	_character = ModularCharacter.new()
	_character.name = "PreviewCharacter"
	_character.rotation.y = _yaw
	_viewport.add_child(_character)


func _process(delta: float) -> void:
	if not is_visible_in_tree() or _character == null:
		return
	_yaw += delta * YAW_SPEED
	if _portrait:
		_character.rotation.y = sin(_yaw) * PORTRAIT_YAW_SWAY
	else:
		_character.rotation.y = BASE_YAW + sin(_yaw) * 0.32


## Activa o desactiva la càmera de retrat (cap i espatlles) per a la creació.
func set_portrait(enabled: bool) -> void:
	_portrait = enabled
	_update_camera()


## Mostra un perfil d'aspecte concret (pantalla de creació) amb la roba
## indicada, sense llegir l'estat del joc.
func show_profile(profile: Dictionary, top: StringName = &"", bottom: StringName = &"") -> void:
	_manual_profile = profile.duplicate()
	_manual_top = top
	_manual_bottom = bottom
	refresh_from_state()


## Torna a mostrar l'aspecte del personatge de `GameState`.
func clear_manual_profile() -> void:
	_manual_profile = {}
	_manual_top = &""
	_manual_bottom = &""
	refresh_from_state()


func _update_camera(gender: StringName = &"home") -> void:
	if _camera == null:
		return
	if _portrait:
		var center_y := PORTRAIT_CAMERA_Y_FEMALE if gender == &"dona" else PORTRAIT_CAMERA_Y_MALE
		var pos := Vector3(0.0, center_y + 0.03, PORTRAIT_CAMERA_DISTANCE)
		_camera.position = pos
		_camera.look_at_from_position(pos, Vector3(0.0, center_y, 0.0), Vector3.UP)
	else:
		_camera.position = CAMERA_POS
		_camera.look_at_from_position(CAMERA_POS, CAMERA_TARGET, Vector3.UP)


## Refresca el personatge a partir de l'estat del joc (gènere i roba equipada)
## o del perfil manual indicat amb `show_profile()`.
func refresh_from_state() -> void:
	if _character == null:
		return
	var profile: Dictionary
	var top: StringName
	var bottom: StringName
	if not _manual_profile.is_empty():
		profile = _manual_profile
		top = _manual_top
		bottom = _manual_bottom
	else:
		var gender: StringName = CharacterStyleLibrary.normalize_gender(String(GameState.character_gender))
		profile = GameState.character_appearance_profile()
		profile["gender"] = gender
		top = GameState.equipped_id(GameState.SLOT_TOP)
		bottom = GameState.equipped_id(GameState.SLOT_BOTTOM)
	var pgender: StringName = CharacterStyleLibrary.normalize_gender(String(profile.get("gender", &"home")))
	_update_camera(pgender)
	var key := "%s|%d|%d|%d|%d|%d|%d|%d|%d|%s|%s" % [
		String(pgender), int(profile.get("skin_tone", 0)),
		int(profile.get("hair_style", 0)), int(profile.get("hair_tone", 0)),
		int(profile.get("beard_style", 0)), int(profile.get("beard_tone", 0)),
		int(profile.get("face_shape", 0)), int(profile.get("age", 1)),
		int(profile.get("scar", 0)), String(top), String(bottom),
	]
	if key != _look_key or not _character._built:
		_look_key = key
		_character.setup({
			"gender": pgender,
			"skin_tone": int(profile.get("skin_tone", 0)),
			"hair_style": int(profile.get("hair_style", 0)),
			"hair_tone": int(profile.get("hair_tone", 0)),
			"beard_style": int(profile.get("beard_style", 0)),
			"beard_tone": int(profile.get("beard_tone", profile.get("hair_tone", 0))),
			"face_shape": int(profile.get("face_shape", 0)),
			"age": int(profile.get("age", 1)),
			"scar": int(profile.get("scar", 0)),
			"top": top,
			"bottom": bottom,
		})
	else:
		_character.set_top_item(top)
		_character.set_bottom_item(bottom)


func _on_equipment_changed(slot: StringName, _id: StringName) -> void:
	if _character == null:
		return
	if slot == GameState.SLOT_TOP:
		_character.set_top_item(GameState.equipped_id(GameState.SLOT_TOP))
	elif slot == GameState.SLOT_BOTTOM:
		_character.set_bottom_item(GameState.equipped_id(GameState.SLOT_BOTTOM))


## Personatge modular intern (per a proves i diagnòstic).
func preview_character() -> ModularCharacter:
	return _character
