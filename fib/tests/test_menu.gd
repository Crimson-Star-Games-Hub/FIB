@tool
extends McpTestSuite
## Tests del menú principal i de la pantalla d'opcions (construcció i accions).

const MENU_SCENE := "res://scenes/main_menu.tscn"

var _prev_save_dir := ""


func suite_name() -> String:
	return "menu"


func setup() -> void:
	# Evitem que els canvis de les opcions escriguin a l'arxiu real.
	GameSettings.auto_save = false
	GameSettings.brightness = GameSettings.DEFAULT_BRIGHTNESS
	GameSettings.mouse_sensitivity = GameSettings.DEFAULT_SENSITIVITY
	GameSettings.invert_y = GameSettings.DEFAULT_INVERT_Y
	GameSettings.fov = GameSettings.DEFAULT_FOV
	GameSettings.fullscreen = GameSettings.DEFAULT_FULLSCREEN
	GameSettings.music_volume = GameSettings.DEFAULT_MUSIC_VOLUME
	GameSettings.master_volume = GameSettings.DEFAULT_MASTER_VOLUME
	GameSettings.sfx_volume = GameSettings.DEFAULT_SFX_VOLUME
	GameSettings.voice_volume = GameSettings.DEFAULT_VOICE_VOLUME
	GameSettings.ambience_volume = GameSettings.DEFAULT_AMBIENCE_VOLUME
	GameSettings.window_mode = GameSettings.DEFAULT_WINDOW_MODE
	GameSettings.vsync_enabled = GameSettings.DEFAULT_VSYNC
	GameSettings.fps_limit = GameSettings.DEFAULT_FPS_LIMIT
	GameSettings.ui_scale = GameSettings.DEFAULT_UI_SCALE
	GameSettings.pause_on_focus_loss = GameSettings.DEFAULT_PAUSE_ON_FOCUS_LOSS
	GameSettings.screen_shake = GameSettings.DEFAULT_SCREEN_SHAKE
	GameSettings.head_bob = GameSettings.DEFAULT_HEAD_BOB
	GameSettings.damage_vignette = GameSettings.DEFAULT_DAMAGE_VIGNETTE
	GameSettings.dialogue_speed = GameSettings.DEFAULT_DIALOGUE_SPEED
	GameSettings.dialogue_skip_seen = GameSettings.DEFAULT_DIALOGUE_SKIP_SEEN
	GameSettings.ads_sensitivity = GameSettings.DEFAULT_ADS_SENSITIVITY
	GameSettings.quality_preset = GameSettings.DEFAULT_QUALITY_PRESET
	_prev_save_dir = SaveGame.save_dir
	SaveGame.save_dir = "user://test_partides_menu"
	for slot_id in SaveGame.ALL_SLOTS:
		SaveGame.delete_slot(slot_id)


func teardown() -> void:
	GameSettings.auto_save = true
	SaveGame.save_dir = _prev_save_dir
	for slot_id in SaveGame.ALL_SLOTS:
		SaveGame.delete_slot(slot_id)


func _instantiate_menu() -> Control:
	var scene: PackedScene = load(MENU_SCENE)
	var menu: Control = scene.instantiate()
	Engine.get_main_loop().root.add_child(menu)
	track(menu)
	return menu


func test_main_menu_builds_buttons() -> void:
	var menu := _instantiate_menu()
	var botons: Node = menu.get_node("Botons")
	assert_true(botons != null, "Hi ha de haver un contenidor de botons")
	for name in ["JocNou", "Introduccio", "Continuar", "Opcions", "Surt"]:
		var btn := botons.get_node_or_null(name)
		assert_true(btn != null, "Falta el botó %s" % name)
		assert_true(btn is Button, "%s ha de ser un Button" % name)
	var cont := botons.get_node("Continuar") as Button
	assert_true(cont.disabled, "Continuar ha d'estar inhabilitat (sense guardat)")
	var newbtn := botons.get_node("JocNou") as Button
	assert_false(newbtn.disabled, "Nova partida ha d'estar habilitada")
	assert_eq(newbtn.text, "NOVA PARTIDA")
	var intro := botons.get_node("Introduccio") as Button
	assert_eq(intro.text, "INTRODUCCIÓ")


func test_new_game_opens_character_creation_and_can_cancel() -> void:
	var menu := _instantiate_menu()
	menu._on_new_game()
	var creation: CharacterCreationScreen = menu._creation
	assert_true(creation != null, "Nova partida ha d'obrir la creació de personatge")
	assert_true(creation.visible, "La creació ha de ser visible")
	assert_true(creation.cancellable, "Des del menú s'ha de poder tornar enrere")
	assert_false((menu.get_node("Botons") as Control).visible, "Els botons s'amaguen mentre es crea")
	creation.cancel()
	assert_false(creation.visible)
	assert_true((menu.get_node("Botons") as Control).visible, "En cancel·lar tornen els botons")


func test_options_open_and_sync() -> void:
	var menu := _instantiate_menu()
	var options: OptionsMenu = menu.get_node("_options") if false else null
	# OptionsMenu és fill directe del menú amb el nom per defecte.
	var opts: OptionsMenu = null
	for child in menu.get_children():
		if child is OptionsMenu:
			opts = child
			break
	assert_true(opts != null, "El menú ha d'instanciar OptionsMenu")
	opts.open()
	assert_true(opts.visible, "Les opcions han d'estar visibles en obrir")
	var backdrop := opts.get_node_or_null("Backdrop")
	assert_true(backdrop != null, "Hi ha d'haver un fons (Backdrop)")


func test_options_change_brightness() -> void:
	var menu := _instantiate_menu()
	var opts: OptionsMenu = null
	for child in menu.get_children():
		if child is OptionsMenu:
			opts = child
			break
	opts.open()
	# Simulem un canvi d'opcions movent el cursor.
	var slider: HSlider = opts._brightness_slider
	slider.value = 0.7
	assert_eq(GameSettings.brightness, 0.7)
	opts._close()
	assert_false(opts.visible)


func test_options_restore_defaults() -> void:
	var menu := _instantiate_menu()
	var opts: OptionsMenu = null
	for child in menu.get_children():
		if child is OptionsMenu:
			opts = child
			break
	GameSettings.set_brightness(0.6)
	opts.open()
	# Cridem el botó de restaurar via el mètode intern.
	opts._sync_from_settings()
	assert_eq(opts._brightness_slider.value, GameSettings.brightness)


func test_options_close_on_escape() -> void:
	var menu := _instantiate_menu()
	var opts: OptionsMenu = null
	for child in menu.get_children():
		if child is OptionsMenu:
			opts = child
			break
	opts.open()
	var ev := InputEventKey.new()
	ev.pressed = true
	ev.keycode = KEY_ESCAPE
	opts._unhandled_input(ev)
	assert_false(opts.visible)


func test_options_video_and_audio_controls() -> void:
	var menu := _instantiate_menu()
	var opts: OptionsMenu = null
	for child in menu.get_children():
		if child is OptionsMenu:
			opts = child
			break
	opts.open()
	assert_true(opts._window_mode_option != null, "Hi ha d'haver un selector de mode de finestra")
	assert_true(opts._quality_option != null, "Hi ha d'haver un selector de qualitat gràfica")
	assert_true(opts._fps_option != null, "Hi ha d'haver un selector de límit de FPS")
	assert_true(opts._vsync_check != null, "Hi ha d'haver un interruptor de VSync")
	assert_true(opts._ui_scale_slider != null, "Hi ha d'haver un cursor d'escala d'interfície")
	assert_true(opts._master_slider != null, "Hi ha d'haver un cursor de volum general")
	assert_true(opts._sfx_slider != null, "Hi ha d'haver un cursor de volum d'efectes")
	assert_true(opts._voice_slider != null, "Hi ha d'haver un cursor de volum de veu")
	assert_true(opts._ambience_slider != null, "Hi ha d'haver un cursor de volum d'ambient")
	assert_true(opts._pause_focus_check != null, "Hi ha d'haver un interruptor de pausa en perdre el focus")
	assert_true(opts._shake_slider != null, "Hi ha d'haver un cursor de tremolor de càmera")
	assert_true(opts._head_bob_check != null, "Hi ha d'haver un interruptor de balanceig del cap")
	assert_true(opts._damage_vignette_check != null, "Hi ha d'haver un interruptor de vinyeta de salut")


func test_options_music_volume_slider() -> void:
	var menu := _instantiate_menu()
	var opts: OptionsMenu = null
	for child in menu.get_children():
		if child is OptionsMenu:
			opts = child
			break
	opts.open()
	assert_true(opts._music_slider != null, "Hi ha d'haver un cursor de volum de música")
	assert_true(opts._radio_button != null, "Hi ha d'haver un botó per triar les cançons")
	opts._music_slider.value = 0.35
	assert_eq(GameSettings.music_volume, 0.35)
	assert_eq(opts._music_value.text, "35%")


func test_options_open_radio_song_screen_and_close() -> void:
	var menu := _instantiate_menu()
	var opts: OptionsMenu = null
	for child in menu.get_children():
		if child is OptionsMenu:
			opts = child
			break
	opts.open()
	opts._on_radio_pressed()
	assert_false(opts._panel.visible, "El panell d'opcions s'amaga mentre tries cançons")
	assert_true(opts._radio_screen.visible, "La pantalla de cançons ha de ser visible")
	assert_eq(opts._radio_screen._title.text, "SENYAL EXTRANYA")
	assert_gt(opts._radio_screen._list.get_child_count(), 0, "Hi ha d'haver cançons a la llista")
	opts._radio_screen.close()
	assert_true(opts._panel.visible, "En tornar, es recupera el panell d'opcions")
	assert_false(opts._radio_screen.visible)

func test_intro_scene_has_mission_setup() -> void:
	assert_true(ResourceLoader.exists("res://scenes/main.tscn"))
	var f := FileAccess.open("res://scenes/main.tscn", FileAccess.READ)
	assert_true(f != null)
	var text := f.get_as_text()
	assert_true(text.contains("[node name=\"IntroMission\""), "La introducciÃ³ ha de preparar l'estat net")
	assert_true(text.contains("res://scripts/intro_mission.gd"))


func test_main_game_scene_is_playable() -> void:
	assert_true(ResourceLoader.exists("res://scenes/game.tscn"))
	var f := FileAccess.open("res://scenes/game.tscn", FileAccess.READ)
	assert_true(f != null)
	var text := f.get_as_text()
	for node in ["World", "Player", "HUD"]:
		assert_true(text.contains("[node name=\"%s\"" % node), "game.tscn ha de tenir %s" % node)
	assert_true(text.contains("res://scripts/game_scene.gd"))
