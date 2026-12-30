extends Node
## Singleton global (autoload) amb les opcions del joc (brillantor, ratolí, FOV,
## vídeo, àudio i accessibilitat).
##
## Carrega i desa les opcions a `user://opcions.cfg`, les aplica al motor i
## reemet `settings_changed` perquè la interfície i el jugador hi reaccionin.

signal settings_changed

const SETTINGS_PATH := "user://opcions.cfg"
const SECTION := "opcions"

const BRIGHTNESS_LAYER := 100

## Calibratge HDR dels materials emissius (vegeu `hdr_emissives.gd`).
const HDR_EMISSIVES := preload("res://scripts/hdr_emissives.gd")

## Capa del filtre retro PS1. Viu a la capa -1: per sota del llenç per defecte
## (índex 0, on són els menús i la resta d'interfície 2D) i per sobre del món
## 3D. Així només pixel·litza l'escena 3D i deixa HUD i menús completament nítids.
const RETRO_LAYER := -1

# Rangs permesos (fora d'aquest rang es retalla).
const BRIGHTNESS_MIN := 0.5
const BRIGHTNESS_MAX := 1.5
const SENSITIVITY_MIN := 0.25
const SENSITIVITY_MAX := 3.0
const FOV_MIN := 60.0
const FOV_MAX := 110.0
const VOLUME_MIN := 0.0
const VOLUME_MAX := 1.0
const UI_SCALE_MIN := 0.8
const UI_SCALE_MAX := 1.4
const FPS_LIMIT_MIN := 0
const FPS_LIMIT_MAX := 240
const SHAKE_MIN := 0.0
const SHAKE_MAX := 1.0
const DIALOGUE_SPEED_MIN := 0.5
const DIALOGUE_SPEED_MAX := 2.0
const ADS_SENS_MIN := 0.2
const ADS_SENS_MAX := 1.5

# Presets de qualitat gràfica. Els valors són enters per a les propietats de
# Viewport/Environment (MSAA i antialiasing) i floats per a la resta.
const QUALITY_LOW := 0
const QUALITY_MEDIUM := 1
const QUALITY_HIGH := 2
const QUALITY_ULTRA := 3
const QUALITY_PRESETS := [
	{
		"name": "Baix",
		"render_scale": 0.70,
		"msaa_3d": 0,
		"screen_space_aa": 1, # FXAA
		"use_taa": false,
		"ssao": false,
		"ssil": false,
		"ssr": false,
		"ssr_max_steps": 16,
		"ssr_fade_in": 0.10,
		"ssr_fade_out": 1.2,
		"ssr_depth_tolerance": 0.30,
		"volumetric_fog": false,
		"gi": false,
		"glow_enabled": true,
		"glow_intensity": 0.24,
		"glow_strength": 0.78,
		"glow_bloom": 0.030,
		"glow_hdr_threshold": 1.40,
		"glow_hdr_scale": 1.0,
		"emissive_scale": 0.82,
		"shadow_distance": 25.0,
		"shadow_mode": 0,
		"shadow_blur": 1.0,
	},
	{
		"name": "Mitjà",
		"render_scale": 0.85,
		"msaa_3d": 0,
		"screen_space_aa": 1, # FXAA
		"use_taa": false,
		"ssao": true,
		"ssil": false,
		"ssr": false,
		"ssr_max_steps": 20,
		"ssr_fade_in": 0.11,
		"ssr_fade_out": 1.4,
		"ssr_depth_tolerance": 0.32,
		"volumetric_fog": true,
		"gi": false,
		"glow_enabled": true,
		"glow_intensity": 0.30,
		"glow_strength": 0.82,
		"glow_bloom": 0.045,
		"glow_hdr_threshold": 1.28,
		"glow_hdr_scale": 1.5,
		"emissive_scale": 0.92,
		"shadow_distance": 35.0,
		"shadow_mode": 1,
		"shadow_blur": 1.5,
	},
	{
		"name": "Alt",
		"render_scale": 1.0,
		# TAA sol (sense MSAA 4x redundant): més barat i igual de net.
		"msaa_3d": 0,
		"screen_space_aa": 0, # TAA (use_taa)
		"use_taa": true,
		"ssao": true,
		# SSIL queda reservat a Ultra: al bosc i als exteriors costava molt.
		"ssil": false,
		# SSR actiu a Alt per a terres molls i marbre (Fase F), amb passos continguts.
		"ssr": true,
		"ssr_max_steps": 28,
		"ssr_fade_in": 0.12,
		"ssr_fade_out": 1.6,
		"ssr_depth_tolerance": 0.35,
		"volumetric_fog": true,
		"gi": true,
		"glow_enabled": true,
		"glow_intensity": 0.34,
		"glow_strength": 0.85,
		"glow_bloom": 0.055,
		"glow_hdr_threshold": 1.15,
		"glow_hdr_scale": 2.0,
		"emissive_scale": 1.0,
		"shadow_distance": 45.0,
		"shadow_mode": 1,
		"shadow_blur": 2.0,
	},
	{
		"name": "Ultra",
		"render_scale": 1.0,
		"msaa_3d": 2, # 4×
		"screen_space_aa": 0, # TAA (use_taa)
		"use_taa": true,
		"ssao": true,
		"ssil": true,
		"ssr": true,
		"ssr_max_steps": 56,
		"ssr_fade_in": 0.15,
		"ssr_fade_out": 2.0,
		"ssr_depth_tolerance": 0.40,
		"volumetric_fog": true,
		"gi": true,
		"glow_enabled": true,
		"glow_intensity": 0.38,
		"glow_strength": 0.88,
		"glow_bloom": 0.070,
		"glow_hdr_threshold": 1.05,
		"glow_hdr_scale": 2.5,
		"emissive_scale": 1.0,
		"shadow_distance": 60.0,
		"shadow_mode": 2,
		"shadow_blur": 2.0,
	},
]

# Modes de finestra. `WINDOW_FULLSCREEN` és la pantalla completa sense vores de
# Godot; `WINDOW_EXCLUSIVE_FULLSCREEN` és la pantalla completa exclusiva.
const WINDOW_WINDOWED := 0
const WINDOW_FULLSCREEN := 1
const WINDOW_EXCLUSIVE_FULLSCREEN := 2

## Límits de FPS oferts a les opcions (0 = il·limitat).
const FPS_LIMITS: Array[int] = [0, 30, 60, 90, 120, 144]

# Valors per defecte.
const DEFAULT_BRIGHTNESS := 1.0
const DEFAULT_SENSITIVITY := 1.0
const DEFAULT_INVERT_Y := false
const DEFAULT_FOV := 80.0  # FOV per defecte de la càmera del jugador.
const DEFAULT_FULLSCREEN := false
const DEFAULT_MUSIC_VOLUME := 0.7
const DEFAULT_MASTER_VOLUME := 0.8
const DEFAULT_SFX_VOLUME := 0.9
const DEFAULT_VOICE_VOLUME := 1.0
const DEFAULT_AMBIENCE_VOLUME := 0.8
const DEFAULT_WINDOW_MODE := WINDOW_WINDOWED
const DEFAULT_VSYNC := true
const DEFAULT_FPS_LIMIT := 0
const DEFAULT_UI_SCALE := 1.0
const DEFAULT_PAUSE_ON_FOCUS_LOSS := true
const DEFAULT_SCREEN_SHAKE := 0.6
const DEFAULT_HEAD_BOB := true
const DEFAULT_DAMAGE_VIGNETTE := true
const DEFAULT_DIALOGUE_SPEED := 1.0
const DEFAULT_DIALOGUE_SKIP_SEEN := false
const DEFAULT_DIALOGUE_AUTO_ADVANCE := false
const DEFAULT_ADS_SENSITIVITY := 0.7
## Mode mantenir (fals) o alternar (cert) per a esprint, ajupir, apuntar i bloquejar.
const DEFAULT_SPRINT_TOGGLE := false
const DEFAULT_CROUCH_TOGGLE := false
const DEFAULT_AIM_TOGGLE := false
const DEFAULT_BLOCK_TOGGLE := false
const DEFAULT_QUALITY_PRESET := QUALITY_HIGH
const DEFAULT_RETRO_FILTER := false

## Petit retard per no escriure el fitxer a cada píxel mentre s'arrossega un
## cursor. `_flush_pending_save()` força l'escriptura en tancar les opcions.
const SAVE_DEBOUNCE := 0.25

## Cert (per defecte) = cada canvi es desa sol a SETTINGS_PATH.
## Els tests el posen a false per no tocar l'arxiu d'opcions real.
var auto_save := true

var brightness: float = DEFAULT_BRIGHTNESS
var mouse_sensitivity: float = DEFAULT_SENSITIVITY
var invert_y: bool = DEFAULT_INVERT_Y
var fov: float = DEFAULT_FOV
var music_volume: float = DEFAULT_MUSIC_VOLUME
var master_volume: float = DEFAULT_MASTER_VOLUME
var sfx_volume: float = DEFAULT_SFX_VOLUME
var voice_volume: float = DEFAULT_VOICE_VOLUME
var ambience_volume: float = DEFAULT_AMBIENCE_VOLUME
var window_mode: int = DEFAULT_WINDOW_MODE
var vsync_enabled: bool = DEFAULT_VSYNC
var fps_limit: int = DEFAULT_FPS_LIMIT
var ui_scale: float = DEFAULT_UI_SCALE
var pause_on_focus_loss: bool = DEFAULT_PAUSE_ON_FOCUS_LOSS
var screen_shake: float = DEFAULT_SCREEN_SHAKE
var head_bob: bool = DEFAULT_HEAD_BOB
var damage_vignette: bool = DEFAULT_DAMAGE_VIGNETTE
var dialogue_speed: float = DEFAULT_DIALOGUE_SPEED
var dialogue_skip_seen: bool = DEFAULT_DIALOGUE_SKIP_SEEN
var dialogue_auto_advance: bool = DEFAULT_DIALOGUE_AUTO_ADVANCE
var ads_sensitivity: float = DEFAULT_ADS_SENSITIVITY
var sprint_toggle: bool = DEFAULT_SPRINT_TOGGLE
var crouch_toggle: bool = DEFAULT_CROUCH_TOGGLE
var aim_toggle: bool = DEFAULT_AIM_TOGGLE
var block_toggle: bool = DEFAULT_BLOCK_TOGGLE
var quality_preset: int = DEFAULT_QUALITY_PRESET
var retro_filter: bool = DEFAULT_RETRO_FILTER
## Accessibilitat i assistència (claus i valors: `Accessibility.DEFAULTS`).
var access: Dictionary = Accessibility.DEFAULTS.duplicate()

## Àlies compatible amb el codi antic: `true` equival a pantalla completa.
var fullscreen: bool:
	get:
		return window_mode != WINDOW_WINDOWED
	set(value):
		window_mode = WINDOW_FULLSCREEN if value else WINDOW_WINDOWED

var _overlay_layer: CanvasLayer
var _overlay_mat: ShaderMaterial
var _retro_layer: CanvasLayer
var _retro_mat: ShaderMaterial
var _save_pending := false
var _save_countdown := 0.0
var _quality_apply_queued := false
var _last_quality_scene: Node = null


func _ready() -> void:
	# Les opcions s'han de poder canviar amb el joc en pausa.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_brightness_overlay()
	_build_retro_overlay()
	load_settings()
	_ensure_master_limiter()
	apply_all()
	if get_tree() != null:
		get_tree().tree_changed.connect(_on_tree_changed)
	set_process(true)


func _process(delta: float) -> void:
	if not _save_pending:
		return
	_save_countdown -= delta
	if _save_countdown <= 0.0:
		_save_pending = false
		save_settings()


func set_brightness(value: float) -> void:
	brightness = clampf(value, BRIGHTNESS_MIN, BRIGHTNESS_MAX)
	_apply_brightness()
	_changed()


func set_mouse_sensitivity(value: float) -> void:
	mouse_sensitivity = clampf(value, SENSITIVITY_MIN, SENSITIVITY_MAX)
	_changed()


func set_invert_y(value: bool) -> void:
	invert_y = value
	_changed()


func set_fov(value: float) -> void:
	fov = clampf(value, FOV_MIN, FOV_MAX)
	_changed()


func set_window_mode(value: int) -> void:
	window_mode = clampi(value, WINDOW_WINDOWED, WINDOW_EXCLUSIVE_FULLSCREEN)
	_apply_window_mode()
	_changed()


func set_fullscreen(value: bool) -> void:
	set_window_mode(WINDOW_FULLSCREEN if value else WINDOW_WINDOWED)


func set_vsync(value: bool) -> void:
	vsync_enabled = value
	_apply_vsync()
	_changed()


func set_fps_limit(value: int) -> void:
	fps_limit = clampi(value, FPS_LIMIT_MIN, FPS_LIMIT_MAX)
	_apply_fps_limit()
	_changed()


func set_ui_scale(value: float) -> void:
	ui_scale = clampf(value, UI_SCALE_MIN, UI_SCALE_MAX)
	_apply_ui_scale()
	_changed()


func set_pause_on_focus_loss(value: bool) -> void:
	pause_on_focus_loss = value
	_changed()


func set_screen_shake(value: float) -> void:
	screen_shake = clampf(value, SHAKE_MIN, SHAKE_MAX)
	_changed()


func set_head_bob(value: bool) -> void:
	head_bob = value
	_changed()


func set_damage_vignette(value: bool) -> void:
	damage_vignette = value
	_changed()


func set_dialogue_speed(value: float) -> void:
	dialogue_speed = clampf(value, DIALOGUE_SPEED_MIN, DIALOGUE_SPEED_MAX)
	_changed()


func set_dialogue_skip_seen(value: bool) -> void:
	dialogue_skip_seen = value
	_changed()


func set_dialogue_auto_advance(value: bool) -> void:
	dialogue_auto_advance = value
	_changed()


func set_ads_sensitivity(value: float) -> void:
	ads_sensitivity = clampf(value, ADS_SENS_MIN, ADS_SENS_MAX)
	_changed()


func set_sprint_toggle(value: bool) -> void:
	sprint_toggle = value
	_changed()


func set_crouch_toggle(value: bool) -> void:
	crouch_toggle = value
	_changed()


func set_aim_toggle(value: bool) -> void:
	aim_toggle = value
	_changed()


func set_block_toggle(value: bool) -> void:
	block_toggle = value
	_changed()


## Canvia el preset de qualitat i l'aplica immediatament a l'escena actual.
func set_quality_preset(value: int) -> void:
	quality_preset = clampi(value, QUALITY_LOW, QUALITY_ULTRA)
	_apply_quality()
	_changed()


## Activa o desactiva el filtre retro PS1 (baixa resolució + quantització de
## color + tramat). Té efecte immediat perquè la capa es mostra o s'amaga.
func set_retro_filter(value: bool) -> void:
	retro_filter = value
	_apply_retro_filter()
	_changed()


## Canvia una opció d'accessibilitat.
func set_access(key: StringName, value: Variant) -> void:
	access[key] = Accessibility.sanitize(key, value)
	if key == &"mono_audio":
		_apply_mono()
	_changed()


## Multiplicador del mal que rep (`taken`) o fa (`dealt`) el jugador.
func damage_mult(which: String) -> float:
	return float(Accessibility.DIFFICULTY[access[&"difficulty"]][which])


## La invulnerabilitat només compta en dificultat Història.
func is_invincible() -> bool:
	return access[&"invincible"] and access[&"difficulty"] == Accessibility.STORY


## El moviment reduït passa per davant del balanceig i del tremolor.
func bob_enabled() -> bool:
	return head_bob and not access[&"reduced_motion"]


func shake_strength() -> float:
	return 0.0 if access[&"reduced_motion"] else screen_shake


static func quality_preset_name(value: int) -> String:
	var idx := clampi(value, QUALITY_LOW, QUALITY_ULTRA)
	return String(QUALITY_PRESETS[idx].get("name", "Alt"))


static func quality_preset_data(value: int) -> Dictionary:
	return QUALITY_PRESETS[clampi(value, QUALITY_LOW, QUALITY_ULTRA)]


func set_music_volume(value: float) -> void:
	music_volume = clampf(value, VOLUME_MIN, VOLUME_MAX)
	_apply_bus_volume(&"Music", music_volume)
	_changed()


func set_master_volume(value: float) -> void:
	master_volume = clampf(value, VOLUME_MIN, VOLUME_MAX)
	_apply_bus_volume(&"Master", master_volume)
	_changed()


func set_sfx_volume(value: float) -> void:
	sfx_volume = clampf(value, VOLUME_MIN, VOLUME_MAX)
	_apply_bus_volume(&"SFX", sfx_volume)
	_changed()


func set_voice_volume(value: float) -> void:
	voice_volume = clampf(value, VOLUME_MIN, VOLUME_MAX)
	_apply_bus_volume(&"Voice", voice_volume)
	_changed()


func set_ambience_volume(value: float) -> void:
	ambience_volume = clampf(value, VOLUME_MIN, VOLUME_MAX)
	_apply_bus_volume(&"Ambience", ambience_volume)
	_changed()


func reset_defaults() -> void:
	set_brightness(DEFAULT_BRIGHTNESS)
	set_mouse_sensitivity(DEFAULT_SENSITIVITY)
	set_invert_y(DEFAULT_INVERT_Y)
	set_fov(DEFAULT_FOV)
	set_window_mode(DEFAULT_WINDOW_MODE)
	set_vsync(DEFAULT_VSYNC)
	set_fps_limit(DEFAULT_FPS_LIMIT)
	set_ui_scale(DEFAULT_UI_SCALE)
	set_pause_on_focus_loss(DEFAULT_PAUSE_ON_FOCUS_LOSS)
	set_screen_shake(DEFAULT_SCREEN_SHAKE)
	set_head_bob(DEFAULT_HEAD_BOB)
	set_damage_vignette(DEFAULT_DAMAGE_VIGNETTE)
	set_dialogue_speed(DEFAULT_DIALOGUE_SPEED)
	set_dialogue_skip_seen(DEFAULT_DIALOGUE_SKIP_SEEN)
	set_dialogue_auto_advance(DEFAULT_DIALOGUE_AUTO_ADVANCE)
	set_ads_sensitivity(DEFAULT_ADS_SENSITIVITY)
	set_sprint_toggle(DEFAULT_SPRINT_TOGGLE)
	set_crouch_toggle(DEFAULT_CROUCH_TOGGLE)
	set_aim_toggle(DEFAULT_AIM_TOGGLE)
	set_block_toggle(DEFAULT_BLOCK_TOGGLE)
	set_quality_preset(DEFAULT_QUALITY_PRESET)
	set_retro_filter(DEFAULT_RETRO_FILTER)
	set_master_volume(DEFAULT_MASTER_VOLUME)
	set_music_volume(DEFAULT_MUSIC_VOLUME)
	set_sfx_volume(DEFAULT_SFX_VOLUME)
	set_voice_volume(DEFAULT_VOICE_VOLUME)
	set_ambience_volume(DEFAULT_AMBIENCE_VOLUME)
	for key in Accessibility.DEFAULTS:
		set_access(key, Accessibility.DEFAULTS[key])


## Força l'escriptura si hi ha un desat pendent (en tancar les opcions).
func flush_pending_save() -> void:
	if not _save_pending:
		return
	_save_pending = false
	save_settings()


func _changed() -> void:
	if auto_save:
		_save_pending = true
		_save_countdown = SAVE_DEBOUNCE
	settings_changed.emit()


## Desa les opcions a `path` (per defecte l'arxiu de l'usuari).
func save_settings(path: String = SETTINGS_PATH) -> Error:
	_save_pending = false
	var cfg := ConfigFile.new()
	cfg.set_value(SECTION, "brightness", brightness)
	cfg.set_value(SECTION, "mouse_sensitivity", mouse_sensitivity)
	cfg.set_value(SECTION, "invert_y", invert_y)
	cfg.set_value(SECTION, "fov", fov)
	cfg.set_value(SECTION, "fullscreen", fullscreen)
	cfg.set_value(SECTION, "window_mode", window_mode)
	cfg.set_value(SECTION, "vsync_enabled", vsync_enabled)
	cfg.set_value(SECTION, "fps_limit", fps_limit)
	cfg.set_value(SECTION, "ui_scale", ui_scale)
	cfg.set_value(SECTION, "pause_on_focus_loss", pause_on_focus_loss)
	cfg.set_value(SECTION, "screen_shake", screen_shake)
	cfg.set_value(SECTION, "head_bob", head_bob)
	cfg.set_value(SECTION, "damage_vignette", damage_vignette)
	cfg.set_value(SECTION, "dialogue_speed", dialogue_speed)
	cfg.set_value(SECTION, "dialogue_skip_seen", dialogue_skip_seen)
	cfg.set_value(SECTION, "dialogue_auto_advance", dialogue_auto_advance)
	cfg.set_value(SECTION, "ads_sensitivity", ads_sensitivity)
	cfg.set_value(SECTION, "sprint_toggle", sprint_toggle)
	cfg.set_value(SECTION, "crouch_toggle", crouch_toggle)
	cfg.set_value(SECTION, "aim_toggle", aim_toggle)
	cfg.set_value(SECTION, "block_toggle", block_toggle)
	cfg.set_value(SECTION, "quality_preset", quality_preset)
	cfg.set_value(SECTION, "retro_filter", retro_filter)
	cfg.set_value(SECTION, "master_volume", master_volume)
	cfg.set_value(SECTION, "music_volume", music_volume)
	cfg.set_value(SECTION, "sfx_volume", sfx_volume)
	cfg.set_value(SECTION, "voice_volume", voice_volume)
	cfg.set_value(SECTION, "ambience_volume", ambience_volume)
	for key in access:
		cfg.set_value(SECTION, String(key), access[key])
	return cfg.save(path)


## Carrega les opcions des de `path`; si l'arxiu no existeix o hi ha errors,
## es mantenen els valors actuals (els defaults en una arrencada).
func load_settings(path: String = SETTINGS_PATH) -> Error:
	var cfg := ConfigFile.new()
	var err := cfg.load(path)
	if err != OK:
		return err
	brightness = clampf(float(cfg.get_value(SECTION, "brightness", DEFAULT_BRIGHTNESS)), BRIGHTNESS_MIN, BRIGHTNESS_MAX)
	mouse_sensitivity = clampf(float(cfg.get_value(SECTION, "mouse_sensitivity", DEFAULT_SENSITIVITY)), SENSITIVITY_MIN, SENSITIVITY_MAX)
	invert_y = bool(cfg.get_value(SECTION, "invert_y", DEFAULT_INVERT_Y))
	fov = clampf(float(cfg.get_value(SECTION, "fov", DEFAULT_FOV)), FOV_MIN, FOV_MAX)
	# Els arxius antics només tenien `fullscreen`; els nous guarden el mode.
	if cfg.has_section_key(SECTION, "window_mode"):
		window_mode = clampi(
			int(cfg.get_value(SECTION, "window_mode", DEFAULT_WINDOW_MODE)),
			WINDOW_WINDOWED,
			WINDOW_EXCLUSIVE_FULLSCREEN
		)
	else:
		window_mode = WINDOW_FULLSCREEN if bool(
			cfg.get_value(SECTION, "fullscreen", DEFAULT_FULLSCREEN)
		) else WINDOW_WINDOWED
	vsync_enabled = bool(cfg.get_value(SECTION, "vsync_enabled", DEFAULT_VSYNC))
	fps_limit = clampi(int(cfg.get_value(SECTION, "fps_limit", DEFAULT_FPS_LIMIT)), FPS_LIMIT_MIN, FPS_LIMIT_MAX)
	ui_scale = clampf(float(cfg.get_value(SECTION, "ui_scale", DEFAULT_UI_SCALE)), UI_SCALE_MIN, UI_SCALE_MAX)
	pause_on_focus_loss = bool(cfg.get_value(SECTION, "pause_on_focus_loss", DEFAULT_PAUSE_ON_FOCUS_LOSS))
	screen_shake = clampf(float(cfg.get_value(SECTION, "screen_shake", DEFAULT_SCREEN_SHAKE)), SHAKE_MIN, SHAKE_MAX)
	head_bob = bool(cfg.get_value(SECTION, "head_bob", DEFAULT_HEAD_BOB))
	damage_vignette = bool(cfg.get_value(SECTION, "damage_vignette", DEFAULT_DAMAGE_VIGNETTE))
	dialogue_speed = clampf(float(cfg.get_value(SECTION, "dialogue_speed", DEFAULT_DIALOGUE_SPEED)), DIALOGUE_SPEED_MIN, DIALOGUE_SPEED_MAX)
	dialogue_skip_seen = bool(cfg.get_value(SECTION, "dialogue_skip_seen", DEFAULT_DIALOGUE_SKIP_SEEN))
	dialogue_auto_advance = bool(cfg.get_value(SECTION, "dialogue_auto_advance", DEFAULT_DIALOGUE_AUTO_ADVANCE))
	ads_sensitivity = clampf(float(cfg.get_value(SECTION, "ads_sensitivity", DEFAULT_ADS_SENSITIVITY)), ADS_SENS_MIN, ADS_SENS_MAX)
	sprint_toggle = bool(cfg.get_value(SECTION, "sprint_toggle", DEFAULT_SPRINT_TOGGLE))
	crouch_toggle = bool(cfg.get_value(SECTION, "crouch_toggle", DEFAULT_CROUCH_TOGGLE))
	aim_toggle = bool(cfg.get_value(SECTION, "aim_toggle", DEFAULT_AIM_TOGGLE))
	block_toggle = bool(cfg.get_value(SECTION, "block_toggle", DEFAULT_BLOCK_TOGGLE))
	quality_preset = clampi(int(cfg.get_value(SECTION, "quality_preset", DEFAULT_QUALITY_PRESET)), QUALITY_LOW, QUALITY_ULTRA)
	retro_filter = bool(cfg.get_value(SECTION, "retro_filter", DEFAULT_RETRO_FILTER))
	master_volume = clampf(float(cfg.get_value(SECTION, "master_volume", DEFAULT_MASTER_VOLUME)), VOLUME_MIN, VOLUME_MAX)
	music_volume = clampf(float(cfg.get_value(SECTION, "music_volume", DEFAULT_MUSIC_VOLUME)), VOLUME_MIN, VOLUME_MAX)
	sfx_volume = clampf(float(cfg.get_value(SECTION, "sfx_volume", DEFAULT_SFX_VOLUME)), VOLUME_MIN, VOLUME_MAX)
	voice_volume = clampf(float(cfg.get_value(SECTION, "voice_volume", DEFAULT_VOICE_VOLUME)), VOLUME_MIN, VOLUME_MAX)
	ambience_volume = clampf(float(cfg.get_value(SECTION, "ambience_volume", DEFAULT_AMBIENCE_VOLUME)), VOLUME_MIN, VOLUME_MAX)
	for key in Accessibility.DEFAULTS:
		access[key] = Accessibility.sanitize(key,
			cfg.get_value(SECTION, String(key), Accessibility.DEFAULTS[key]))
	return err


func apply_all() -> void:
	_apply_brightness()
	_apply_window_mode()
	_apply_vsync()
	_apply_fps_limit()
	_apply_ui_scale()
	_apply_audio_buses()
	_apply_quality()
	_apply_retro_filter()


func _on_tree_changed() -> void:
	if not is_inside_tree():
		return
	var current := get_tree().current_scene
	if current == null or current == _last_quality_scene:
		return
	_last_quality_scene = current
	if _quality_apply_queued:
		return
	_quality_apply_queued = true
	call_deferred("_apply_quality_deferred")


func _apply_quality_deferred() -> void:
	_quality_apply_queued = false
	_apply_quality()


## Aplica el preset de qualitat al viewport i a l'escena actual. També es pot
## cridar amb una escena de prova; no toca res si no hi ha cap escena.
func apply_quality_to_scene(scene_root: Node = null) -> void:
	var preset := quality_preset_data(quality_preset)
	var target := scene_root
	if target == null and is_inside_tree():
		target = get_tree().current_scene
	if target == null:
		HDR_EMISSIVES.scale = float(preset.get("emissive_scale", 1.0))
		return
	_apply_quality_node(target, preset)
	HDR_EMISSIVES.calibrate_scene(target, float(preset.get("emissive_scale", 1.0)))


func _apply_quality() -> void:
	var preset := quality_preset_data(quality_preset)
	if is_inside_tree():
		var tree := get_tree()
		if tree != null and tree.root != null:
			var viewport := tree.root.get_viewport()
			if viewport != null:
				viewport.msaa_3d = int(preset.get("msaa_3d", 2))
				viewport.scaling_3d_scale = float(preset.get("render_scale", 1.0))
				match int(preset.get("screen_space_aa", 0)):
					1:
						viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
					2:
						viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA
					_:
						viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
				viewport.use_taa = bool(preset.get("use_taa", false))
		if tree != null:
			_last_quality_scene = tree.current_scene
	apply_quality_to_scene()


func _apply_quality_node(node: Node, preset: Dictionary) -> void:
	if node is WorldEnvironment:
		var world_env := node as WorldEnvironment
		if world_env.environment != null:
			_apply_environment_quality(world_env.environment, preset)
	elif node is DirectionalLight3D:
		var sun := node as DirectionalLight3D
		sun.directional_shadow_max_distance = float(preset.get("shadow_distance", 45.0))
		sun.directional_shadow_mode = int(preset.get("shadow_mode", 1))
		sun.shadow_blur = float(preset.get("shadow_blur", 2.0))
	elif node is VoxelGI:
		(node as VoxelGI).visible = bool(preset.get("gi", true))
	elif node is LightmapGI:
		(node as LightmapGI).visible = bool(preset.get("gi", true))
	elif node is FogVolume:
		(node as FogVolume).visible = bool(preset.get("volumetric_fog", true))
	for child in node.get_children():
		_apply_quality_node(child, preset)


func _apply_environment_quality(env: Environment, preset: Dictionary) -> void:
	env.sdfgi_enabled = false
	env.ssao_enabled = bool(preset.get("ssao", true))
	env.ssil_enabled = bool(preset.get("ssil", true))
	env.ssr_enabled = bool(preset.get("ssr", false))
	if env.ssr_enabled:
		env.ssr_max_steps = int(preset.get("ssr_max_steps", 32))
		env.ssr_fade_in = float(preset.get("ssr_fade_in", 0.12))
		env.ssr_fade_out = float(preset.get("ssr_fade_out", 2.0))
		env.ssr_depth_tolerance = float(preset.get("ssr_depth_tolerance", 0.4))
	env.volumetric_fog_enabled = bool(preset.get("volumetric_fog", true))
	# Calibratge de bloom/HDR (Fase F): cada preset ajusta el halo i el llindar
	# perquè l'emissió HDR no cremi els blancs ni desaparegui a Baix.
	env.glow_enabled = bool(preset.get("glow_enabled", true))
	if env.glow_enabled:
		env.glow_intensity = float(preset.get("glow_intensity", env.glow_intensity))
		env.glow_strength = float(preset.get("glow_strength", env.glow_strength))
		env.glow_bloom = float(preset.get("glow_bloom", env.glow_bloom))
		env.glow_hdr_threshold = float(preset.get("glow_hdr_threshold", env.glow_hdr_threshold))
		env.glow_hdr_scale = float(preset.get("glow_hdr_scale", env.glow_hdr_scale))
		env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE


func _apply_brightness() -> void:
	if _overlay_mat == null:
		return
	_overlay_mat.set_shader_parameter("brightness", brightness)
	# Amb brillantor normal (1.0) amaguem la capa: estalviem una còpia de pantalla.
	_overlay_layer.visible = not is_equal_approx(brightness, 1.0)


func _apply_retro_filter() -> void:
	if _retro_layer == null:
		return
	_retro_layer.visible = retro_filter


func _apply_window_mode() -> void:
	if DisplayServer.get_name() == "headless":
		return
	match window_mode:
		WINDOW_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		WINDOW_EXCLUSIVE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		_:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


func _apply_vsync() -> void:
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if vsync_enabled else DisplayServer.VSYNC_DISABLED
	)


func _apply_fps_limit() -> void:
	Engine.max_fps = maxi(FPS_LIMIT_MIN, fps_limit)


func _apply_ui_scale() -> void:
	# En tests sense arbre (GameSettings.new()) no hi ha cap arrel on aplicar-ho.
	if not is_inside_tree():
		return
	var tree := get_tree()
	if tree == null or tree.root == null:
		return
	tree.root.content_scale_factor = ui_scale


func _apply_audio_buses() -> void:
	_apply_bus_volume(&"Master", master_volume)
	_apply_bus_volume(&"Music", music_volume)
	_apply_bus_volume(&"SFX", sfx_volume)
	_apply_bus_volume(&"Voice", voice_volume)
	_apply_bus_volume(&"Ambience", ambience_volume)
	_apply_mono()


## So mono: ajunta els dos canals del bus general.
func _apply_mono() -> void:
	var index := AudioServer.get_bus_index("Master")
	if index < 0:
		return
	for i in range(AudioServer.get_bus_effect_count(index)):
		if AudioServer.get_bus_effect(index, i) is AudioEffectStereoEnhance:
			AudioServer.set_bus_effect_enabled(index, i, access[&"mono_audio"])
			return
	if access[&"mono_audio"]:
		var mono := AudioEffectStereoEnhance.new()
		mono.pan_pullout = 0.0
		AudioServer.add_bus_effect(index, mono, 0)


func _apply_bus_volume(bus_name: StringName, value: float) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	if index < 0:
		return
	AudioServer.set_bus_mute(index, value <= 0.001)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(value, 0.001)))


## El limitador evita que la suma de música, armes i veu saturi la sortida.
## S'afegeix en temps d'execució perquè el layout de busos no depengui d'un
## recurs editat a mà.
func _ensure_master_limiter() -> void:
	var index := AudioServer.get_bus_index("Master")
	if index < 0:
		return
	for i in range(AudioServer.get_bus_effect_count(index)):
		if AudioServer.get_bus_effect(index, i) is AudioEffectLimiter:
			return
	AudioServer.add_bus_effect(index, AudioEffectLimiter.new())


func _build_brightness_overlay() -> void:
	_overlay_layer = CanvasLayer.new()
	_overlay_layer.layer = BRIGHTNESS_LAYER
	var rect := ColorRect.new()
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE  # no intercepta el ratolí!
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shader: Shader = load("res://shaders/brightness.gdshader")
	_overlay_mat = ShaderMaterial.new()
	_overlay_mat.shader = shader
	rect.material = _overlay_mat
	_overlay_layer.add_child(rect)
	add_child(_overlay_layer)


## Capa del filtre retro PS1: un ColorRect a pantalla completa que llegeix la
## textura de pantalla i la torna a dibuixar pixelada (vegeu
## `shaders/retro_filter.gdshader`). Es construeix aquí, com l'overlay de
## brillantor, perquè s'apliqui a totes les escenes sense tocar-ne cap.
func _build_retro_overlay() -> void:
	_retro_layer = CanvasLayer.new()
	_retro_layer.layer = RETRO_LAYER
	var rect := ColorRect.new()
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE  # no intercepta el ratolí!
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shader: Shader = load("res://shaders/retro_filter.gdshader")
	_retro_mat = ShaderMaterial.new()
	_retro_mat.shader = shader
	rect.material = _retro_mat
	_retro_layer.add_child(rect)
	add_child(_retro_layer)
	_retro_layer.visible = retro_filter
