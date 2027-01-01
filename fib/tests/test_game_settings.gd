@tool
extends McpTestSuite
## Tests de les opcions del joc (GameSettings): defaults, retalls i persistÃ¨ncia.

const SCRIPT_PATH := "res://scripts/game_settings.gd"
const TMP_PATH := "user://test_opcions.cfg"


func suite_name() -> String:
	return "game_settings"


func _make() -> GameSettings:
	var gs: GameSettings = load(SCRIPT_PATH).new()
	track(gs)
	gs.auto_save = false
	return gs


func test_defaults() -> void:
	var gs := _make()
	assert_eq(gs.brightness, GameSettings.DEFAULT_BRIGHTNESS)
	assert_eq(gs.mouse_sensitivity, GameSettings.DEFAULT_SENSITIVITY)
	assert_false(gs.invert_y)
	assert_eq(gs.fov, GameSettings.DEFAULT_FOV)
	assert_false(gs.fullscreen)
	assert_eq(gs.window_mode, GameSettings.DEFAULT_WINDOW_MODE)
	assert_true(gs.vsync_enabled)
	assert_eq(gs.fps_limit, GameSettings.DEFAULT_FPS_LIMIT)
	assert_eq(gs.ui_scale, GameSettings.DEFAULT_UI_SCALE)
	assert_true(gs.pause_on_focus_loss)
	assert_eq(gs.screen_shake, GameSettings.DEFAULT_SCREEN_SHAKE)
	assert_true(gs.head_bob)
	assert_true(gs.damage_vignette)
	assert_eq(gs.dialogue_speed, GameSettings.DEFAULT_DIALOGUE_SPEED)
	assert_false(gs.dialogue_skip_seen)
	assert_false(gs.dialogue_auto_advance)
	assert_eq(gs.ads_sensitivity, GameSettings.DEFAULT_ADS_SENSITIVITY)
	assert_eq(gs.quality_preset, GameSettings.DEFAULT_QUALITY_PRESET)
	assert_false(gs.retro_filter)
	assert_eq(gs.music_volume, GameSettings.DEFAULT_MUSIC_VOLUME)
	assert_eq(gs.master_volume, GameSettings.DEFAULT_MASTER_VOLUME)
	assert_eq(gs.sfx_volume, GameSettings.DEFAULT_SFX_VOLUME)
	assert_eq(gs.voice_volume, GameSettings.DEFAULT_VOICE_VOLUME)
	assert_eq(gs.ambience_volume, GameSettings.DEFAULT_AMBIENCE_VOLUME)


func test_clamping() -> void:
	var gs := _make()
	gs.set_brightness(9.0)
	assert_eq(gs.brightness, GameSettings.BRIGHTNESS_MAX)
	gs.set_brightness(-3.0)
	assert_eq(gs.brightness, GameSettings.BRIGHTNESS_MIN)
	gs.set_mouse_sensitivity(0.0)
	assert_eq(gs.mouse_sensitivity, GameSettings.SENSITIVITY_MIN)
	gs.set_mouse_sensitivity(100.0)
	assert_eq(gs.mouse_sensitivity, GameSettings.SENSITIVITY_MAX)
	gs.set_fov(10.0)
	assert_eq(gs.fov, GameSettings.FOV_MIN)
	gs.set_fov(300.0)
	assert_eq(gs.fov, GameSettings.FOV_MAX)
	gs.set_music_volume(-1.0)
	assert_eq(gs.music_volume, GameSettings.VOLUME_MIN)
	gs.set_music_volume(4.0)
	assert_eq(gs.music_volume, GameSettings.VOLUME_MAX)
	gs.set_master_volume(9.0)
	assert_eq(gs.master_volume, GameSettings.VOLUME_MAX)
	gs.set_sfx_volume(-2.0)
	assert_eq(gs.sfx_volume, GameSettings.VOLUME_MIN)
	gs.set_voice_volume(2.0)
	assert_eq(gs.voice_volume, GameSettings.VOLUME_MAX)
	gs.set_ambience_volume(-0.5)
	assert_eq(gs.ambience_volume, GameSettings.VOLUME_MIN)
	gs.set_ui_scale(0.1)
	assert_eq(gs.ui_scale, GameSettings.UI_SCALE_MIN)
	gs.set_ui_scale(9.0)
	assert_eq(gs.ui_scale, GameSettings.UI_SCALE_MAX)
	gs.set_fps_limit(-5)
	assert_eq(gs.fps_limit, GameSettings.FPS_LIMIT_MIN)
	gs.set_fps_limit(999)
	assert_eq(gs.fps_limit, GameSettings.FPS_LIMIT_MAX)
	gs.set_window_mode(99)
	assert_eq(gs.window_mode, GameSettings.WINDOW_EXCLUSIVE_FULLSCREEN)
	gs.set_screen_shake(-1.0)
	assert_eq(gs.screen_shake, GameSettings.SHAKE_MIN)
	gs.set_screen_shake(3.0)
	assert_eq(gs.screen_shake, GameSettings.SHAKE_MAX)
	gs.set_dialogue_speed(0.1)
	assert_eq(gs.dialogue_speed, GameSettings.DIALOGUE_SPEED_MIN)
	gs.set_dialogue_speed(9.0)
	assert_eq(gs.dialogue_speed, GameSettings.DIALOGUE_SPEED_MAX)
	gs.set_ads_sensitivity(0.0)
	assert_eq(gs.ads_sensitivity, GameSettings.ADS_SENS_MIN)
	gs.set_ads_sensitivity(9.0)
	assert_eq(gs.ads_sensitivity, GameSettings.ADS_SENS_MAX)
	gs.set_quality_preset(99)
	assert_eq(gs.quality_preset, GameSettings.QUALITY_ULTRA)
	gs.set_quality_preset(-5)
	assert_eq(gs.quality_preset, GameSettings.QUALITY_LOW)


func test_settings_changed_signal() -> void:
	var gs := _make()
	var hits := [0]
	gs.settings_changed.connect(func() -> void: hits[0] += 1)
	gs.set_fov(90.0)
	gs.set_invert_y(true)
	assert_eq(hits[0], 2)


func test_persist_roundtrip() -> void:
	var gs := _make()
	gs.brightness = 1.25
	gs.mouse_sensitivity = 1.75
	gs.invert_y = true
	gs.fov = 95.0
	gs.fullscreen = true
	gs.music_volume = 0.4
	gs.master_volume = 0.55
	gs.sfx_volume = 0.65
	gs.voice_volume = 0.75
	gs.ambience_volume = 0.35
	gs.vsync_enabled = false
	gs.fps_limit = 90
	gs.ui_scale = 1.15
	gs.pause_on_focus_loss = false
	gs.screen_shake = 0.25
	gs.head_bob = false
	gs.damage_vignette = false
	gs.dialogue_speed = 1.4
	gs.dialogue_skip_seen = true
	gs.dialogue_auto_advance = true
	gs.ads_sensitivity = 0.55
	gs.quality_preset = GameSettings.QUALITY_ULTRA
	gs.retro_filter = false
	var err := gs.save_settings(TMP_PATH)
	assert_eq(err, OK)
	var gs2 := _make()
	var err2 := gs2.load_settings(TMP_PATH)
	assert_eq(err2, OK)
	assert_eq(gs2.brightness, 1.25)
	assert_eq(gs2.mouse_sensitivity, 1.75)
	assert_true(gs2.invert_y)
	assert_eq(gs2.fov, 95.0)
	assert_true(gs2.fullscreen)
	assert_eq(gs2.window_mode, GameSettings.WINDOW_FULLSCREEN)
	assert_eq(gs2.music_volume, 0.4)
	assert_eq(gs2.master_volume, 0.55)
	assert_eq(gs2.sfx_volume, 0.65)
	assert_eq(gs2.voice_volume, 0.75)
	assert_eq(gs2.ambience_volume, 0.35)
	assert_false(gs2.vsync_enabled)
	assert_eq(gs2.fps_limit, 90)
	assert_eq(gs2.ui_scale, 1.15)
	assert_false(gs2.pause_on_focus_loss)
	assert_eq(gs2.screen_shake, 0.25)
	assert_false(gs2.head_bob)
	assert_false(gs2.damage_vignette)
	assert_eq(gs2.dialogue_speed, 1.4)
	assert_true(gs2.dialogue_skip_seen)
	assert_true(gs2.dialogue_auto_advance)
	assert_eq(gs2.ads_sensitivity, 0.55)
	assert_eq(gs2.quality_preset, GameSettings.QUALITY_ULTRA)
	assert_false(gs2.retro_filter)
	# Neteja l'arxiu temporal.
	var abs_path := ProjectSettings.globalize_path(TMP_PATH)
	DirAccess.remove_absolute(abs_path)


func test_load_clamps_invalid_values() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value(GameSettings.SECTION, "brightness", 99.0)
	cfg.set_value(GameSettings.SECTION, "mouse_sensitivity", 0.01)
	cfg.set_value(GameSettings.SECTION, "fov", 10.0)
	cfg.set_value(GameSettings.SECTION, "music_volume", 9.0)
	cfg.set_value(GameSettings.SECTION, "master_volume", -2.0)
	cfg.set_value(GameSettings.SECTION, "sfx_volume", 8.0)
	cfg.set_value(GameSettings.SECTION, "voice_volume", -1.0)
	cfg.set_value(GameSettings.SECTION, "ambience_volume", 5.0)
	cfg.set_value(GameSettings.SECTION, "ui_scale", 9.0)
	cfg.set_value(GameSettings.SECTION, "fps_limit", 999)
	cfg.set_value(GameSettings.SECTION, "window_mode", 99)
	cfg.save(TMP_PATH)
	var gs := _make()
	var err := gs.load_settings(TMP_PATH)
	assert_eq(err, OK)
	assert_eq(gs.brightness, GameSettings.BRIGHTNESS_MAX)
	assert_eq(gs.mouse_sensitivity, GameSettings.SENSITIVITY_MIN)
	assert_eq(gs.fov, GameSettings.FOV_MIN)
	assert_eq(gs.music_volume, GameSettings.VOLUME_MAX)
	assert_eq(gs.master_volume, GameSettings.VOLUME_MIN)
	assert_eq(gs.sfx_volume, GameSettings.VOLUME_MAX)
	assert_eq(gs.voice_volume, GameSettings.VOLUME_MIN)
	assert_eq(gs.ambience_volume, GameSettings.VOLUME_MAX)
	assert_eq(gs.ui_scale, GameSettings.UI_SCALE_MAX)
	assert_eq(gs.fps_limit, GameSettings.FPS_LIMIT_MAX)
	assert_eq(gs.window_mode, GameSettings.WINDOW_EXCLUSIVE_FULLSCREEN)
	# Fitxer inexistent: error i valors intactes (defaults).
	var gs2 := _make()
	var err2 := gs2.load_settings("user://no_existeix.cfg")
	assert_ne(err2, OK)
	assert_eq(gs2.brightness, GameSettings.DEFAULT_BRIGHTNESS)
	var abs_path := ProjectSettings.globalize_path(TMP_PATH)
	DirAccess.remove_absolute(abs_path)


func test_reset_defaults() -> void:
	var gs := _make()
	gs.set_brightness(0.6)
	gs.set_mouse_sensitivity(2.5)
	gs.set_invert_y(true)
	gs.set_fov(100.0)
	gs.set_fullscreen(true)
	gs.set_music_volume(0.2)
	gs.set_master_volume(0.1)
	gs.set_sfx_volume(0.1)
	gs.set_voice_volume(0.1)
	gs.set_ambience_volume(0.1)
	gs.set_vsync(false)
	gs.set_fps_limit(30)
	gs.set_ui_scale(1.3)
	gs.set_pause_on_focus_loss(false)
	gs.set_screen_shake(0.1)
	gs.set_head_bob(false)
	gs.set_damage_vignette(false)
	gs.set_dialogue_speed(0.7)
	gs.set_dialogue_skip_seen(true)
	gs.set_dialogue_auto_advance(true)
	gs.set_ads_sensitivity(0.3)
	gs.set_quality_preset(GameSettings.QUALITY_LOW)
	gs.set_retro_filter(false)
	gs.reset_defaults()
	assert_eq(gs.brightness, GameSettings.DEFAULT_BRIGHTNESS)
	assert_eq(gs.mouse_sensitivity, GameSettings.DEFAULT_SENSITIVITY)
	assert_false(gs.invert_y)
	assert_eq(gs.fov, GameSettings.DEFAULT_FOV)
	assert_false(gs.fullscreen)
	assert_eq(gs.window_mode, GameSettings.DEFAULT_WINDOW_MODE)
	assert_true(gs.vsync_enabled)
	assert_eq(gs.fps_limit, GameSettings.DEFAULT_FPS_LIMIT)
	assert_eq(gs.ui_scale, GameSettings.DEFAULT_UI_SCALE)
	assert_true(gs.pause_on_focus_loss)
	assert_eq(gs.screen_shake, GameSettings.DEFAULT_SCREEN_SHAKE)
	assert_true(gs.head_bob)
	assert_true(gs.damage_vignette)
	assert_eq(gs.dialogue_speed, GameSettings.DEFAULT_DIALOGUE_SPEED)
	assert_false(gs.dialogue_skip_seen)
	assert_false(gs.dialogue_auto_advance)
	assert_eq(gs.ads_sensitivity, GameSettings.DEFAULT_ADS_SENSITIVITY)
	assert_eq(gs.quality_preset, GameSettings.DEFAULT_QUALITY_PRESET)
	assert_false(gs.retro_filter)
	assert_eq(gs.music_volume, GameSettings.DEFAULT_MUSIC_VOLUME)
	assert_eq(gs.master_volume, GameSettings.DEFAULT_MASTER_VOLUME)
	assert_eq(gs.sfx_volume, GameSettings.DEFAULT_SFX_VOLUME)
	assert_eq(gs.voice_volume, GameSettings.DEFAULT_VOICE_VOLUME)
	assert_eq(gs.ambience_volume, GameSettings.DEFAULT_AMBIENCE_VOLUME)


func test_audio_buses_exist() -> void:
	for bus_name in ["Master", "Music", "SFX", "Voice", "Ambience", "UI"]:
		assert_true(
			AudioServer.get_bus_index(bus_name) >= 0,
			"Falta el bus d'Ã udio %s" % bus_name
		)


func test_fullscreen_alias_updates_window_mode() -> void:
	var gs := _make()
	gs.fullscreen = true
	assert_eq(gs.window_mode, GameSettings.WINDOW_FULLSCREEN)
	gs.fullscreen = false
	assert_eq(gs.window_mode, GameSettings.WINDOW_WINDOWED)


func test_display_mode_for_embedded_editor() -> void:
	# Amb la finestra incrustada a l'editor només s'hi admet el mode finestra:
	# demanar pantalla completa a Linux la deixa a mig fer. La preferència
	# del jugador no es toca; només canvia el mode que es demana al servidor.
	assert_eq(
		GameSettings.display_mode_for(GameSettings.WINDOW_FULLSCREEN, true),
		DisplayServer.WINDOW_MODE_WINDOWED
	)
	assert_eq(
		GameSettings.display_mode_for(GameSettings.WINDOW_EXCLUSIVE_FULLSCREEN, true),
		DisplayServer.WINDOW_MODE_WINDOWED
	)
	assert_eq(
		GameSettings.display_mode_for(GameSettings.WINDOW_FULLSCREEN, false),
		DisplayServer.WINDOW_MODE_FULLSCREEN
	)
	assert_eq(
		GameSettings.display_mode_for(GameSettings.WINDOW_EXCLUSIVE_FULLSCREEN, false),
		DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	)
	assert_eq(
		GameSettings.display_mode_for(GameSettings.WINDOW_WINDOWED, true),
		DisplayServer.WINDOW_MODE_WINDOWED
	)
	assert_eq(
		GameSettings.display_mode_for(GameSettings.WINDOW_WINDOWED, false),
		DisplayServer.WINDOW_MODE_WINDOWED
	)


func test_apply_all_safe_without_overlay() -> void:
	var gs := _make()
	gs.brightness = 1.3
	gs.fullscreen = true
	# Sense capa d'overlay (no s'ha cridat _ready) no ha de petar.
	gs.apply_all()
	assert_true(true)


func test_retro_filter_toggle_emits_signal() -> void:
	var gs := _make()
	var hits := [0]
	gs.settings_changed.connect(func() -> void: hits[0] += 1)
	gs.set_retro_filter(true)
	assert_true(gs.retro_filter)
	assert_eq(hits[0], 1)
	gs.set_retro_filter(false)
	assert_false(gs.retro_filter)
	assert_eq(hits[0], 2)


func test_retro_shader_exists() -> void:
	var shader: Shader = load("res://shaders/retro_filter.gdshader")
	assert_true(shader != null, "El shader retro ha d'existir")
	var code := FileAccess.get_file_as_string("res://shaders/retro_filter.gdshader")
	assert_contains(code, "pixel_size", "El shader retro ha de tenir l'uniform pixel_size")
	assert_contains(code, "color_levels", "El shader retro ha de tenir l'uniform color_levels")
	assert_contains(code, "hint_screen_texture", "El shader retro ha de llegir la pantalla")
	assert_contains(code, "aberration", "El shader retro ha de tenir aberraciÃ³ cromÃ tica")
	assert_contains(code, "curvature", "El shader retro ha de tenir curvatura de pantalla")
	assert_contains(code, "scanline_strength", "El shader retro ha de tenir scanlines")
	assert_contains(code, "grade_tint", "El shader retro ha de tenir etalonatge de color")


func test_retro_filter_below_ui_canvas() -> void:
	# El filtre ha de viure a una capa negativa: per sota del llenÃ§ per defecte
	# (Ã­ndex 0, on sÃ³n els menÃºs) i per sobre del mÃ³n 3D, per no pixelÂ·litzar la
	# interfÃ­cie ni els menÃºs d'inici.
	assert_true(GameSettings.RETRO_LAYER < 0, "El filtre retro ha d'anar a una capa negativa")
