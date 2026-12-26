@tool
extends McpTestSuite
## Proves de la fase 3 de controls: bindings de comandament complets, remapatge
## de tecles i botons amb persistència, detecció de dispositiu amb glyphs i
## opcions mantenir/alternar per a esprint, ajupir, apuntar i bloquejar.

const PlayerScript := preload("res://scripts/player.gd")
const TMP_PATH := "user://test_controls_fase3.cfg"
const REQUIRED_GAMEPAD_ACTIONS := [
	&"move_forward", &"move_back", &"move_left", &"move_right",
	&"jump", &"sprint", &"crouch", &"attack", &"block", &"aim",
	&"reload", &"throw", &"interact", &"flashlight",
	&"toggle_inventory", &"toggle_map", &"toggle_quests", &"pause",
	&"quick_heal", &"weapon_1", &"weapon_2",
]

var _saved_auto_save := true
var _saved_config_path := ControlBindings.CONFIG_PATH


func suite_name() -> String:
	return "phase3_controls"


func setup() -> void:
	_saved_auto_save = ControlBindings.auto_save
	_saved_config_path = ControlBindings.config_path
	ControlBindings.auto_save = false
	ControlBindings.config_path = TMP_PATH
	ControlBindings.reset_all()
	ControlBindings.set_device_for_tests(ControlBindings.DEVICE_KEYBOARD)
	GameSettings.reset_defaults()
	GameState.clear_modals()


func teardown() -> void:
	ControlBindings.reset_all()
	ControlBindings.auto_save = _saved_auto_save
	ControlBindings.config_path = _saved_config_path
	ControlBindings.set_device_for_tests(ControlBindings.DEVICE_KEYBOARD)
	GameSettings.reset_defaults()
	GameState.clear_modals()
	var abs_path := ProjectSettings.globalize_path(TMP_PATH)
	if FileAccess.file_exists(TMP_PATH):
		DirAccess.remove_absolute(abs_path)


func _has_gamepad_event(action: StringName) -> bool:
	for event in InputMap.action_get_events(action):
		if event is InputEventJoypadButton or event is InputEventJoypadMotion:
			return true
	return false


func _text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var out := f.get_as_text()
	f.close()
	return out


# --- Bindings de comandament --------------------------------------------------

func test_gamepad_bindings_are_complete() -> void:
	for action in REQUIRED_GAMEPAD_ACTIONS:
		assert_true(InputMap.has_action(action), "Falta l'acció %s a l'InputMap" % action)
		if InputMap.has_action(action):
			assert_true(_has_gamepad_event(action),
				"L'acció %s ha de tenir un binding de comandament" % action)
	assert_true(InputMap.has_action("toggle_character"),
		"El personatge també ha de ser una acció remapejable")
	var project := _text("res://project.godot")
	for action_name in ["toggle_inventory", "toggle_quests", "toggle_map", "toggle_character", "pause"]:
		assert_contains(project, "%s={" % action_name,
			"Cal declarar %s a project.godot" % action_name)


func test_binding_texts_and_device_glyphs() -> void:
	assert_eq(ControlBindings.binding_text(&"interact", "kb"), "E")
	assert_eq(ControlBindings.binding_text(&"interact", "pad"), "Y")
	assert_eq(ControlBindings.binding_text(&"move_forward", "pad"), "Palanca esquerra")
	assert_eq(ControlBindings.glyph_bracketed(&"interact", ControlBindings.DEVICE_KEYBOARD), "[E]")
	assert_eq(ControlBindings.glyph_bracketed(&"interact", ControlBindings.DEVICE_GAMEPAD), "[Y]")
	var changes := [0]
	var probe := func(_device: StringName) -> void: changes[0] += 1
	ControlBindings.device_changed.connect(probe)
	var key := InputEventKey.new()
	key.pressed = true
	key.physical_keycode = KEY_F
	key.keycode = KEY_F
	ControlBindings._input(key)
	assert_eq(ControlBindings.current_device, ControlBindings.DEVICE_KEYBOARD)
	var pad := InputEventJoypadButton.new()
	pad.pressed = true
	pad.button_index = JOY_BUTTON_A
	ControlBindings._input(pad)
	assert_eq(ControlBindings.current_device, ControlBindings.DEVICE_GAMEPAD,
		"Prémer un botó de comandament ha de canviar el dispositiu actiu")
	assert_gt(changes[0], 0, "El canvi de dispositiu ha d'emetre el senyal")
	if ControlBindings.device_changed.is_connected(probe):
		ControlBindings.device_changed.disconnect(probe)
	ControlBindings.set_device_for_tests(ControlBindings.DEVICE_KEYBOARD)


func test_remap_rebinds_input_map_and_persists() -> void:
	var key := InputEventKey.new()
	key.pressed = true
	key.physical_keycode = KEY_K
	key.keycode = KEY_K
	var spec := ControlBindings.spec_from_event(key, "kb")
	assert_false(spec.is_empty(), "Una tecla premuda ha de servir com a binding")
	assert_true(ControlBindings.set_binding(&"interact", "kb", spec))
	var keyboard_events := 0
	var rebound := false
	for event in InputMap.action_get_events("interact"):
		if event is InputEventKey:
			keyboard_events += 1
			var k := event as InputEventKey
			if k.physical_keycode == KEY_K or k.keycode == KEY_K:
				rebound = true
	assert_eq(keyboard_events, 1,
		"Remapejar una acció de teclat n'ha de substituir el binding vell")
	assert_true(rebound, "L'InputMap ha de respondre a la nova tecla K")
	assert_eq(ControlBindings.binding_text(&"interact", "kb"), "K")

	var pad := InputEventJoypadButton.new()
	pad.pressed = true
	pad.button_index = JOY_BUTTON_A
	var pad_spec := ControlBindings.spec_from_event(pad, "pad")
	assert_true(ControlBindings.set_binding(&"interact", "pad", pad_spec))
	assert_eq(ControlBindings.binding_text(&"interact", "pad"), "A")

	assert_eq(ControlBindings.save_overrides(TMP_PATH), OK)
	ControlBindings.reset_all()
	assert_eq(ControlBindings.binding_text(&"interact", "kb"), "E",
		"Restablir ha de recuperar la tecla per defecte")
	assert_false(ControlBindings.has_override(&"interact", "kb"))
	assert_eq(ControlBindings.load_overrides(TMP_PATH), OK)
	assert_eq(ControlBindings.binding_text(&"interact", "kb"), "K",
		"El remapatge desat s'ha de recuperar en carregar")
	assert_eq(ControlBindings.binding_text(&"interact", "pad"), "A")
	# Restablir només un tipus no ha de tocar l'altre.
	ControlBindings.reset_binding(&"interact", "kb")
	assert_eq(ControlBindings.binding_text(&"interact", "kb"), "E")
	assert_eq(ControlBindings.binding_text(&"interact", "pad"), "A",
		"Restablir el teclat no ha de perdre el botó de comandament")


func test_controls_screen_captures_and_cancels() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var screen := ControlsScreen.new()
	tree.root.add_child(screen)
	track(screen)
	screen.open()
	assert_true(screen.visible, "La pantalla de remapatge s'ha d'obrir")
	assert_false(screen._binding_buttons.is_empty(), "Hi ha d'haver files de bindings")

	screen._begin_capture(&"interact", "kb")
	assert_true(screen.is_capturing(), "Fer clic en un binding ha d'iniciar la captura")
	var key := InputEventKey.new()
	key.pressed = true
	key.physical_keycode = KEY_Q
	key.keycode = KEY_Q
	screen._input(key)
	assert_false(screen.is_capturing(), "En capturar una tecla s'ha d'acabar la captura")
	assert_eq(ControlBindings.binding_text(&"interact", "kb"), "Q")

	screen._begin_capture(&"interact", "kb")
	var esc := InputEventKey.new()
	esc.pressed = true
	esc.keycode = KEY_ESCAPE
	screen._input(esc)
	assert_false(screen.is_capturing(), "Esc ha de cancel·lar la captura")
	assert_eq(ControlBindings.binding_text(&"interact", "kb"), "Q",
		"Cancel·lar la captura no ha de canviar el binding")

	screen._begin_capture(&"interact", "pad")
	assert_true(screen.is_capturing())
	var pad := InputEventJoypadButton.new()
	pad.pressed = true
	pad.button_index = JOY_BUTTON_B
	screen._input(pad)
	assert_false(screen.is_capturing())
	assert_eq(ControlBindings.binding_text(&"interact", "pad"), "B")
	screen.close()
	assert_false(screen.visible)


func test_options_menu_opens_controls_screen() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var opts := OptionsMenu.new()
	tree.root.add_child(opts)
	track(opts)
	opts.open()
	assert_true(opts._controls_button != null, "Opcions ha de tenir el botó de remapatge")
	assert_true(opts._controls_screen != null, "Opcions ha de crear la pantalla de remapatge")
	opts._on_controls_pressed()
	assert_false(opts._panel.visible, "El panell d'opcions s'amaga en obrir el remapatge")
	assert_true(opts._controls_screen.visible, "La pantalla de remapatge ha de ser visible")
	opts._controls_screen.close()
	assert_true(opts._panel.visible, "En tornar es recupera el panell d'opcions")
	assert_false(opts._controls_screen.visible)
	opts.visible = false


# --- Opcions mantenir / alternar ---------------------------------------------

func test_toggle_settings_defaults_and_persist() -> void:
	assert_false(GameSettings.DEFAULT_SPRINT_TOGGLE)
	assert_false(GameSettings.DEFAULT_CROUCH_TOGGLE)
	assert_false(GameSettings.DEFAULT_AIM_TOGGLE)
	assert_false(GameSettings.DEFAULT_BLOCK_TOGGLE)
	var gs: GameSettings = load("res://scripts/game_settings.gd").new()
	gs.auto_save = false
	assert_false(gs.sprint_toggle)
	gs.sprint_toggle = true
	gs.crouch_toggle = true
	gs.aim_toggle = true
	gs.block_toggle = true
	assert_eq(gs.save_settings(TMP_PATH), OK)
	var gs2: GameSettings = load("res://scripts/game_settings.gd").new()
	gs2.auto_save = false
	assert_eq(gs2.load_settings(TMP_PATH), OK)
	assert_true(gs2.sprint_toggle)
	assert_true(gs2.crouch_toggle)
	assert_true(gs2.aim_toggle)
	assert_true(gs2.block_toggle)
	gs2.set_sprint_toggle(false)
	gs2.reset_defaults()
	assert_false(gs2.sprint_toggle)
	assert_false(gs2.crouch_toggle)
	assert_false(gs2.aim_toggle)
	assert_false(gs2.block_toggle)
	gs.free()
	gs2.free()


func test_player_hold_toggle_resolution() -> void:
	assert_true(PlayerScript._resolve_hold_toggle(false, true, true),
		"En mode alternar, l'estat commutat val encara que el botó no es mantingui")
	assert_false(PlayerScript._resolve_hold_toggle(true, true, false),
		"En mode alternar, deixar de prémer no activa res")
	assert_false(PlayerScript._resolve_hold_toggle(false, false, true),
		"En mode mantenir, l'estat commutat no compta")
	assert_true(PlayerScript._resolve_hold_toggle(true, false, false),
		"En mode mantenir, cal el botó premut")
	var text := _text("res://scripts/player.gd")
	assert_contains(text, "sprint_toggle", "El jugador ha de consultar l'opció d'esprint")
	assert_contains(text, "crouch_toggle", "El jugador ha de consultar l'opció d'ajupir")
	assert_contains(text, "aim_toggle", "El jugador ha de consultar l'opció d'apuntar")
	assert_contains(text, "block_toggle", "El jugador ha de consultar l'opció de bloquejar")


func test_player_toggles_reset_with_modal_and_next_state() -> void:
	assert_true(PlayerScript._next_toggle_state(true, true, false),
		"Amb alternança activa, la primera pulsació activa l'estat")
	assert_false(PlayerScript._next_toggle_state(true, true, true),
		"Una segona pulsació el desactiva")
	assert_true(PlayerScript._next_toggle_state(true, false, true),
		"Sense prémer res, l'estat alternat es conserva")
	assert_false(PlayerScript._next_toggle_state(false, true, true),
		"Amb el mode mantenir, l'estat alternat s'apaga")
	var player = PlayerScript.new()
	track(player)
	GameState.clear_modals()
	player._crouch_toggled = true
	player._sprint_toggled = true
	player._aim_toggled = true
	player._block_toggled = true
	GameState.push_modal(&"prova")
	player._update_toggles()
	assert_false(player._crouch_toggled,
		"Amb un modal obert els modes alternables es reinicien")
	assert_false(player._sprint_toggled)
	assert_false(player._aim_toggled)
	assert_false(player._block_toggled)
	GameState.clear_modals()


func test_gamepad_look_deadzone_and_source() -> void:
	assert_eq(PlayerScript._apply_stick_deadzone(0.1), 0.0,
		"Sota la zona morta, la palanca no ha de girar")
	assert_eq(PlayerScript._apply_stick_deadzone(1.0), 1.0)
	assert_true(PlayerScript._apply_stick_deadzone(-0.59) < -0.4)
	var text := _text("res://scripts/player.gd")
	assert_contains(text, "JOY_AXIS_RIGHT_X", "La palanca dreta ha de girar la càmera")
	assert_contains(text, "GAMEPAD_LOOK_SENS", "La sensibilitat de la palanca ha de ser una constant")
	assert_contains(text, "ads_sensitivity", "La palanca ha de respectar la sensibilitat ADS")


func test_hud_hint_switches_with_device() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var hud: CanvasLayer = load("res://scripts/hud.gd").new()
	tree.root.add_child(hud)
	track(hud)
	ControlBindings.set_device_for_tests(ControlBindings.DEVICE_KEYBOARD)
	hud._refresh_hint_label()
	assert_contains(hud._hint_label.text, "Bloq Maj: llanterna")
	assert_contains(hud._hint_label.text, "bloquejar/apuntar")
	ControlBindings.set_device_for_tests(ControlBindings.DEVICE_GAMEPAD)
	hud._refresh_hint_label()
	assert_contains(hud._hint_label.text, "LT: bloquejar/apuntar")
	assert_contains(hud._hint_label.text, "Back: inventari")
	hud.visible = false
	ControlBindings.set_device_for_tests(ControlBindings.DEVICE_KEYBOARD)
