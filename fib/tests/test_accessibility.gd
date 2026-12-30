@tool
extends McpTestSuite
## Opcions d'accessibilitat i d'assistència.

const PATH := "user://test_accessibilitat.cfg"
const CONTROLS_PATH := "user://test_perfils.cfg"

var _saved := {}
var _auto := true


func suite_name() -> String:
	return "accessibility"


func setup() -> void:
	_saved = GameSettings.access.duplicate()
	_auto = GameSettings.auto_save
	GameSettings.auto_save = false


func teardown() -> void:
	GameSettings.access = _saved.duplicate()
	GameSettings.set_access(&"mono_audio", _saved[&"mono_audio"])
	GameSettings.auto_save = _auto
	for path in [PATH, CONTROLS_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_defaults_leave_the_game_as_it_was() -> void:
	GameSettings.access = Accessibility.DEFAULTS.duplicate()
	assert_eq(GameSettings.damage_mult("taken"), 1.0)
	assert_eq(GameSettings.damage_mult("dealt"), 1.0)
	assert_false(GameSettings.is_invincible())
	assert_eq(GameSettings.shake_strength(), GameSettings.screen_shake)


func test_options_survive_a_restart() -> void:
	GameSettings.set_access(&"subtitle_size", 2)
	GameSettings.set_access(&"difficulty", Accessibility.HARD)
	GameSettings.set_access(&"colorblind", true)
	assert_eq(GameSettings.save_settings(PATH), OK)
	GameSettings.access = Accessibility.DEFAULTS.duplicate()
	assert_eq(GameSettings.load_settings(PATH), OK)
	assert_eq(GameSettings.access[&"subtitle_size"], 2)
	assert_eq(GameSettings.access[&"difficulty"], Accessibility.HARD)
	assert_true(GameSettings.access[&"colorblind"])
	GameSettings.set_access(&"difficulty", 99)
	assert_eq(GameSettings.access[&"difficulty"], Accessibility.HARD, "Fora de rang es retalla")


func test_invincible_only_in_story() -> void:
	GameSettings.set_access(&"invincible", true)
	GameSettings.set_access(&"difficulty", Accessibility.NORMAL)
	assert_false(GameSettings.is_invincible())
	GameSettings.set_access(&"difficulty", Accessibility.STORY)
	assert_true(GameSettings.is_invincible())
	assert_eq(GameState.take_damage(Attribute.PLOM, 10.0), 0.0)
	assert_eq(GameState.take_fall_damage(10.0), 0.0)


func test_difficulty_changes_damage_taken() -> void:
	GameSettings.set_access(&"invincible", false)
	var hp: float = GameState.health._current_hp
	GameSettings.set_access(&"difficulty", Accessibility.STORY)
	var story := GameState.take_damage(Attribute.PLOM, 8.0)
	GameState.health._current_hp = hp
	GameSettings.set_access(&"difficulty", Accessibility.HARD)
	var hard := GameState.take_damage(Attribute.PLOM, 8.0)
	GameState.health._current_hp = hp
	assert_gt(hard, story, "En Dura has de rebre més mal que en Història")


func test_reduced_motion_stops_everything() -> void:
	GameSettings.set_access(&"reduced_motion", true)
	assert_false(GameSettings.bob_enabled())
	assert_eq(GameSettings.shake_strength(), 0.0)


func test_mono_is_a_single_effect() -> void:
	for value in [true, false, true]:
		GameSettings.set_access(&"mono_audio", value)
	var found := 0
	for i in range(AudioServer.get_bus_effect_count(0)):
		var effect := AudioServer.get_bus_effect(0, i)
		if effect is AudioEffectStereoEnhance:
			found += 1
			assert_eq((effect as AudioEffectStereoEnhance).pan_pullout, 0.0)
			assert_true(AudioServer.is_bus_effect_enabled(0, i))
	assert_eq(found, 1)


func test_checks_do_not_depend_on_color() -> void:
	var ok := DialogueScreen.format_check_label(1, "[ Autoritat 8 ] Va", true, true)
	var ko := DialogueScreen.format_check_label(1, "[ Autoritat 8 ] Va", false, true)
	assert_contains(ok, "✓")
	assert_contains(ko, "✗")
	assert_contains(ok, DialogueScreen.CHECK_PASS_CB)
	assert_contains(ko, DialogueScreen.CHECK_FAIL_CB)


func test_subtitles_off_keep_notes() -> void:
	assert_false(Accessibility.speech_visible("Convidat Nerviós", false))
	assert_true(Accessibility.speech_visible("NOTA", false), "Una nota no és una veu")
	assert_true(Accessibility.speech_visible("Convidat Nerviós", true))


func test_contrast_goes_and_comes_back() -> void:
	var label := Label.new()
	label.add_theme_color_override("font_color", Color(0.4, 0.3, 0.1))
	Accessibility.apply_contrast(label, true)
	Accessibility.apply_contrast(label, true)
	assert_gt(label.get_theme_color("font_color").get_luminance(), 0.5)
	Accessibility.apply_contrast(label, false)
	assert_true(label.get_theme_color("font_color").is_equal_approx(Color(0.4, 0.3, 0.1)))
	label.free()


func test_sound_cue_points_the_right_way() -> void:
	var view := Transform3D.IDENTITY
	assert_eq(SoundCues.arrow(view, Vector3(0, 0, -5)), "▲")
	assert_eq(SoundCues.arrow(view, Vector3(5, 0, 0)), "►")
	assert_eq(SoundCues.arrow(view, Vector3(0, 0, 5)), "▼")
	assert_eq(SoundCues.arrow(view, Vector3(-5, 0, 0)), "◄")


func test_aim_cone_is_narrow() -> void:
	assert_true(Accessibility.in_aim_cone(Transform3D.IDENTITY, Vector3(0.5, 0, -10)))
	assert_false(Accessibility.in_aim_cone(Transform3D.IDENTITY, Vector3(3, 0, -10)))


func test_menu_has_every_option() -> void:
	var menu := AccessibilityOptions.new()
	for key in Accessibility.DEFAULTS:
		assert_true(menu.controls.has(key), "Falta %s al menú" % key)
	GameSettings.set_access(&"difficulty", Accessibility.NORMAL)
	menu.sync()
	assert_true((menu.controls[&"invincible"] as CheckButton).disabled)
	menu.free()


func test_control_profiles_are_independent() -> void:
	var bindings: Node = load("res://scripts/control_bindings.gd").new()
	bindings.config_path = CONTROLS_PATH
	var original: Dictionary = bindings.current_spec(&"interact")
	var other: Dictionary = bindings.current_spec(&"attack")
	bindings.set_profile(1)
	bindings.set_binding(&"interact", "kb", other)
	bindings.set_profile(0)
	assert_eq(bindings.current_spec(&"interact"), original, "El perfil 1 no ha canviat")
	bindings.set_profile(1)
	assert_eq(bindings.current_spec(&"interact"), other, "El perfil 2 recorda el seu")
	var again: Node = load("res://scripts/control_bindings.gd").new()
	again.config_path = CONTROLS_PATH
	again.load_overrides()
	assert_eq(again.profile, 1, "El perfil actiu es recorda")
	bindings.free()
	again.free()
	ControlBindings.apply_to_input_map()
