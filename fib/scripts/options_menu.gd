class_name OptionsMenu
extends Control
## Pantalla d'opcions (art decó). Llegeix i escriu les opcions del singleton
## `GameSettings` i les desa automàticament. Agrupa vídeo, àudio, controls i
## accessibilitat; inclou el volum de la música i la tria de cançons de la
## ràdio (`RadioStationScreen`). Emet `closed` en tornar enrere.

signal closed

var _brightness_slider: HSlider
var _brightness_value: Label
var _sens_slider: HSlider
var _sens_value: Label
var _fov_slider: HSlider
var _fov_value: Label
var _ui_scale_slider: HSlider
var _ui_scale_value: Label
var _master_slider: HSlider
var _master_value: Label
var _music_slider: HSlider
var _music_value: Label
var _sfx_slider: HSlider
var _sfx_value: Label
var _voice_slider: HSlider
var _voice_value: Label
var _ambience_slider: HSlider
var _ambience_value: Label
var _shake_slider: HSlider
var _shake_value: Label
var _dialogue_speed_slider: HSlider
var _dialogue_speed_value: Label
var _ads_slider: HSlider
var _ads_value: Label
var _window_mode_option: OptionButton
var _quality_option: OptionButton
var _upscale_option: OptionButton
var _fps_option: OptionButton
var _vsync_check: CheckButton
var _invert_check: CheckButton
var _pause_focus_check: CheckButton
var _head_bob_check: CheckButton
var _damage_vignette_check: CheckButton
var _retro_filter_check: CheckButton
var _skip_seen_check: CheckButton
var _auto_advance_check: CheckButton
var _sprint_toggle_check: CheckButton
var _crouch_toggle_check: CheckButton
var _aim_toggle_check: CheckButton
var _block_toggle_check: CheckButton
var _accessibility: AccessibilityOptions
var _radio_button: Button
var _controls_button: Button
var _panel: PanelContainer
var _radio_screen: RadioStationScreen
var _controls_screen: ControlsScreen
var _station_option: OptionButton
var _radio_station_option: OptionButton
var _emissora_option: OptionButton
var _station_selector: OptionButton
var _radio_station_ids: Array = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build_backdrop()
	_build_panel()
	_radio_screen = RadioStationScreen.new()
	_radio_screen.closed.connect(_on_radio_closed)
	add_child(_radio_screen)
	var radio_node := get_node_or_null("/root/Radio")
	if radio_node != null and radio_node.has_signal("station_changed"):
		radio_node.station_changed.connect(_on_radio_station_changed)
	_controls_screen = ControlsScreen.new()
	_controls_screen.closed.connect(_on_controls_closed)
	add_child(_controls_screen)


func open() -> void:
	visible = true
	if _panel != null:
		_panel.visible = true
	if _radio_screen != null:
		_radio_screen.visible = false
	if _controls_screen != null:
		_controls_screen.visible = false
	_sync_from_settings()
	if _brightness_slider:
		_brightness_slider.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if _controls_screen != null and _controls_screen.visible:
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
			_controls_screen.close()
			get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if _radio_screen != null and _radio_screen.visible:
			_radio_screen.close()
			get_viewport().set_input_as_handled()
			return
		_close()
		get_viewport().set_input_as_handled()


func _close() -> void:
	# En sortir de les opcions, no deixem cap desat pendent del debounce.
	GameSettings.flush_pending_save()
	visible = false
	closed.emit()


func _build_backdrop() -> void:
	var bg := ColorRect.new()
	bg.name = "Backdrop"
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.0, 0.0, 0.0, 0.62)
	add_child(bg)


func _build_panel() -> void:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	_panel = panel
	panel.custom_minimum_size = Vector2(560, 0)
	panel.add_theme_stylebox_override("panel", MenuStyle.panel_style())
	center.add_child(panel)

	# El contingut pot ser més alt que la pantalla en resolucions petites:
	# un ScrollContainer evita que els botons de baix quedin tallats.
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 560)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_child(scroll)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 10)
	# La barra de desplaçament no ha de tocar els controls de la dreta.
	var inset := MarginContainer.new()
	inset.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inset.add_theme_constant_override("margin_right", 18)
	inset.add_child(vbox)
	scroll.add_child(inset)

	var title := MenuStyle.label("OPCIONS", 28, MenuStyle.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	vbox.add_child(MenuStyle.spacer(2))

	# --- VÍDEO ---------------------------------------------------------------
	vbox.add_child(_section_title("VÍDEO"))

	_quality_option = _make_option_row(vbox, "Qualitat gràfica", [
		["Baix", GameSettings.QUALITY_LOW],
		["Mitjà", GameSettings.QUALITY_MEDIUM],
		["Alt", GameSettings.QUALITY_HIGH],
		["Ultra", GameSettings.QUALITY_ULTRA],
	])
	_quality_option.item_selected.connect(func(index: int) -> void:
		GameSettings.set_quality_preset(int(_quality_option.get_item_id(index)))
	)

	_upscale_option = _make_option_row(vbox, "Escalat (FSR2)", [
		["Automàtic", GameSettings.UPSCALE_AUTO],
		["Natiu", GameSettings.UPSCALE_NATIVE],
		["Qualitat", GameSettings.UPSCALE_QUALITY],
		["Equilibrat", GameSettings.UPSCALE_BALANCED],
		["Rendiment", GameSettings.UPSCALE_PERFORMANCE],
	])
	_upscale_option.item_selected.connect(func(index: int) -> void:
		GameSettings.set_upscale_mode(int(_upscale_option.get_item_id(index)))
	)

	_window_mode_option = _make_option_row(vbox, "Mode de finestra", [
		["Finestra", GameSettings.WINDOW_WINDOWED],
		["Pantalla completa", GameSettings.WINDOW_FULLSCREEN],
		["Pantalla completa exclusiva", GameSettings.WINDOW_EXCLUSIVE_FULLSCREEN],
	])
	_window_mode_option.item_selected.connect(func(index: int) -> void:
		GameSettings.set_window_mode(int(_window_mode_option.get_item_id(index)))
	)

	_vsync_check = _make_check(vbox, "Sincronització vertical (VSync)")
	_vsync_check.toggled.connect(func(value: bool) -> void:
		GameSettings.set_vsync(value)
	)

	_fps_option = _make_option_row(vbox, "Límit de FPS", [
		["Il·limitat", 0],
		["30 FPS", 30],
		["60 FPS", 60],
		["90 FPS", 90],
		["120 FPS", 120],
		["144 FPS", 144],
	])
	_fps_option.item_selected.connect(func(index: int) -> void:
		GameSettings.set_fps_limit(int(_fps_option.get_item_id(index)))
	)

	_ui_scale_slider = _make_slider_row(vbox, "Escala de la interfície", GameSettings.UI_SCALE_MIN, GameSettings.UI_SCALE_MAX, 0.05, func(v: float) -> String:
		return "%d%%" % roundi(v * 100.0)
	)
	_ui_scale_slider.value_changed.connect(func(v: float) -> void:
		GameSettings.set_ui_scale(v)
		_ui_scale_value.text = "%d%%" % roundi(v * 100.0)
	)

	_brightness_slider = _make_slider_row(vbox, "Brillantor", GameSettings.BRIGHTNESS_MIN, GameSettings.BRIGHTNESS_MAX, 0.05, func(v: float) -> String:
		return "%d%%" % roundi(v * 100.0)
	)
	_brightness_slider.value_changed.connect(func(v: float) -> void:
		GameSettings.set_brightness(v)
		_brightness_value.text = "%d%%" % roundi(v * 100.0)
	)

	_fov_slider = _make_slider_row(vbox, "Camp de visió (FOV)", GameSettings.FOV_MIN, GameSettings.FOV_MAX, 1.0, func(v: float) -> String:
		return "%d°" % roundi(v)
	)
	_fov_slider.value_changed.connect(func(v: float) -> void:
		GameSettings.set_fov(v)
		_fov_value.text = "%d°" % roundi(v)
	)

	_retro_filter_check = _make_check(vbox, "Filtre retro (estil PS1)")
	_retro_filter_check.toggled.connect(func(value: bool) -> void:
		GameSettings.set_retro_filter(value)
	)

	# --- ÀUDIO ---------------------------------------------------------------
	vbox.add_child(_gold_line())
	vbox.add_child(_section_title("ÀUDIO"))

	_master_slider = _make_slider_row(vbox, "Volum general", GameSettings.VOLUME_MIN, GameSettings.VOLUME_MAX, 0.01, func(v: float) -> String:
		return "%d%%" % roundi(v * 100.0)
	)
	_master_slider.value_changed.connect(func(v: float) -> void:
		GameSettings.set_master_volume(v)
		_master_value.text = "%d%%" % roundi(v * 100.0)
	)

	_music_slider = _make_slider_row(vbox, "Volum de la música", GameSettings.VOLUME_MIN, GameSettings.VOLUME_MAX, 0.01, func(v: float) -> String:
		return "%d%%" % roundi(v * 100.0)
	)
	_music_slider.value_changed.connect(func(v: float) -> void:
		GameSettings.set_music_volume(v)
		_music_value.text = "%d%%" % roundi(v * 100.0)
	)

	_sfx_slider = _make_slider_row(vbox, "Volum dels efectes", GameSettings.VOLUME_MIN, GameSettings.VOLUME_MAX, 0.01, func(v: float) -> String:
		return "%d%%" % roundi(v * 100.0)
	)
	_sfx_slider.value_changed.connect(func(v: float) -> void:
		GameSettings.set_sfx_volume(v)
		_sfx_value.text = "%d%%" % roundi(v * 100.0)
	)

	_voice_slider = _make_slider_row(vbox, "Volum de la veu", GameSettings.VOLUME_MIN, GameSettings.VOLUME_MAX, 0.01, func(v: float) -> String:
		return "%d%%" % roundi(v * 100.0)
	)
	_voice_slider.value_changed.connect(func(v: float) -> void:
		GameSettings.set_voice_volume(v)
		_voice_value.text = "%d%%" % roundi(v * 100.0)
	)

	_ambience_slider = _make_slider_row(vbox, "Volum de l'ambient", GameSettings.VOLUME_MIN, GameSettings.VOLUME_MAX, 0.01, func(v: float) -> String:
		return "%d%%" % roundi(v * 100.0)
	)
	_ambience_slider.value_changed.connect(func(v: float) -> void:
		GameSettings.set_ambience_volume(v)
		_ambience_value.text = "%d%%" % roundi(v * 100.0)
	)

	# Selector d'emissora de ràdio (Senyal Extranya, Anys Daurats, ...).
	var radio_node := get_node_or_null("/root/Radio")
	var station_items: Array = []
	_radio_station_ids = []
	if radio_node != null:
		for id in radio_node.call("station_ids"):
			_radio_station_ids.append(id)
			station_items.append([radio_node.call("station_name", id), _radio_station_ids.size() - 1])
	_station_option = _make_option_row(vbox, "Emissora de ràdio", station_items)
	_station_option.name = "EmissoraRadio"
	_radio_station_option = _station_option
	_emissora_option = _station_option
	_station_selector = _station_option
	if radio_node != null:
		_station_option.item_selected.connect(_on_station_option_selected)

	_radio_button = Button.new()
	_radio_button.name = "CanconsRadio"
	_radio_button.text = "TRIAR CANÇONS DE LA RÀDIO"
	MenuStyle.style_button(_radio_button, 16)
	_radio_button.pressed.connect(_on_radio_pressed)
	vbox.add_child(_radio_button)

	# --- CONTROLS ------------------------------------------------------------
	vbox.add_child(_gold_line())
	vbox.add_child(_section_title("CONTROLS"))

	_sens_slider = _make_slider_row(vbox, "Sensibilitat del ratolí", GameSettings.SENSITIVITY_MIN, GameSettings.SENSITIVITY_MAX, 0.05, func(v: float) -> String:
		return "×%.2f" % v
	)
	_sens_slider.value_changed.connect(func(v: float) -> void:
		GameSettings.set_mouse_sensitivity(v)
		_sens_value.text = "×%.2f" % v
	)

	_ads_slider = _make_slider_row(vbox, "Sensibilitat en apuntar", GameSettings.ADS_SENS_MIN, GameSettings.ADS_SENS_MAX, 0.05, func(v: float) -> String:
		return "×%.2f" % v
	)
	_ads_slider.value_changed.connect(func(v: float) -> void:
		GameSettings.set_ads_sensitivity(v)
		_ads_value.text = "×%.2f" % v
	)

	_invert_check = _make_check(vbox, "Invertir eix vertical del ratolí")
	_invert_check.toggled.connect(func(value: bool) -> void:
		GameSettings.set_invert_y(value)
	)

	_sprint_toggle_check = _make_check(vbox, "Esprintar: alternar (prémer per activar)")
	_sprint_toggle_check.toggled.connect(func(value: bool) -> void:
		GameSettings.set_sprint_toggle(value)
	)

	_crouch_toggle_check = _make_check(vbox, "Ajupir-se: alternar")
	_crouch_toggle_check.toggled.connect(func(value: bool) -> void:
		GameSettings.set_crouch_toggle(value)
	)

	_aim_toggle_check = _make_check(vbox, "Apuntar: alternar")
	_aim_toggle_check.toggled.connect(func(value: bool) -> void:
		GameSettings.set_aim_toggle(value)
	)

	_block_toggle_check = _make_check(vbox, "Bloquejar: alternar")
	_block_toggle_check.toggled.connect(func(value: bool) -> void:
		GameSettings.set_block_toggle(value)
	)

	_controls_button = Button.new()
	_controls_button.name = "RemapatgeControls"
	_controls_button.text = "REMAPATGE DE CONTROLS"
	MenuStyle.style_button(_controls_button, 16)
	_controls_button.pressed.connect(_on_controls_pressed)
	vbox.add_child(_controls_button)

	_pause_focus_check = _make_check(vbox, "Pausar en perdre el focus")
	_pause_focus_check.toggled.connect(func(value: bool) -> void:
		GameSettings.set_pause_on_focus_loss(value)
	)

	_shake_slider = _make_slider_row(vbox, "Intensitat del tremolor", GameSettings.SHAKE_MIN, GameSettings.SHAKE_MAX, 0.05, func(v: float) -> String:
		return "%d%%" % roundi(v * 100.0)
	)
	_shake_slider.value_changed.connect(func(v: float) -> void:
		GameSettings.set_screen_shake(v)
		_shake_value.text = "%d%%" % roundi(v * 100.0)
	)

	_head_bob_check = _make_check(vbox, "Balanceig del cap en caminar")
	_head_bob_check.toggled.connect(func(value: bool) -> void:
		GameSettings.set_head_bob(value)
	)

	_damage_vignette_check = _make_check(vbox, "Vinyeta de salut baixa")
	_damage_vignette_check.toggled.connect(func(value: bool) -> void:
		GameSettings.set_damage_vignette(value)
	)

	_dialogue_speed_slider = _make_slider_row(vbox, "Velocitat del text", GameSettings.DIALOGUE_SPEED_MIN, GameSettings.DIALOGUE_SPEED_MAX, 0.1, func(v: float) -> String:
		return "×%.1f" % v
	)
	_dialogue_speed_slider.value_changed.connect(func(v: float) -> void:
		GameSettings.set_dialogue_speed(v)
		_dialogue_speed_value.text = "×%.1f" % v
	)

	_skip_seen_check = _make_check(vbox, "Saltar text ja llegit")
	_skip_seen_check.toggled.connect(func(value: bool) -> void:
		GameSettings.set_dialogue_skip_seen(value)
	)

	_auto_advance_check = _make_check(vbox, "Avanç automàtic del diàleg")
	_auto_advance_check.toggled.connect(func(value: bool) -> void:
		GameSettings.set_dialogue_auto_advance(value)
	)

	vbox.add_child(_gold_line())
	_accessibility = AccessibilityOptions.new()
	vbox.add_child(_accessibility)
	vbox.add_child(_gold_line())

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 12)
	vbox.add_child(buttons)

	var restore := Button.new()
	restore.text = "RESTAURAR VALORS"
	MenuStyle.style_button(restore, 15, true)
	restore.pressed.connect(func() -> void:
		GameSettings.reset_defaults()
		_sync_from_settings()
		GameSettings.flush_pending_save()
	)
	buttons.add_child(restore)

	var back := Button.new()
	back.text = "TORNAR"
	MenuStyle.style_button(back, 18)
	back.pressed.connect(_close)
	buttons.add_child(back)


func _section_title(text: String) -> Label:
	var title := MenuStyle.label(text, 17, MenuStyle.GOLD)
	return title


func _make_check(parent: Control, label_text: String) -> CheckButton:
	var check := CheckButton.new()
	check.text = label_text
	# Alineat amb la resta de files: sense el marge interior del botó.
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		check.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	check.add_theme_color_override("font_color", MenuStyle.TEXT)
	check.add_theme_font_size_override("font_size", 17)
	check.toggled.connect(func(_value: bool) -> void: _play_ui("click"))
	parent.add_child(check)
	return check


## Crea una fila (etiqueta + selector + valor) i retorna el selector.
func _make_option_row(parent: Control, label_text: String, items: Array) -> OptionButton:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)

	var lbl := MenuStyle.label(label_text, 16, MenuStyle.TEXT)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(lbl)

	var opt := OptionButton.new()
	opt.custom_minimum_size = Vector2(190, 0)
	opt.add_theme_font_size_override("font_size", 15)
	for entry in items:
		var pair: Array = entry
		opt.add_item(String(pair[0]), int(pair[1]))
	MenuStyle.style_button(opt, 15)
	opt.item_selected.connect(func(_index: int) -> void: _play_ui("click"))
	row.add_child(opt)
	return opt


## Crea una fila (etiqueta + cursor + valor) i retorna el cursor.
func _make_slider_row(parent: Control, label_text: String, mn: float, mx: float, step: float, _fmt: Callable) -> HSlider:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)

	var lbl := MenuStyle.label(label_text, 16, MenuStyle.TEXT)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(lbl)

	var sl := HSlider.new()
	sl.min_value = mn
	sl.max_value = mx
	sl.step = step
	sl.custom_minimum_size = Vector2(170, 0)
	_style_slider(sl)
	row.add_child(sl)

	var val := MenuStyle.label("", 16, MenuStyle.GOLD)
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	val.custom_minimum_size = Vector2(72, 0)
	row.add_child(val)
	match label_text:
		"Brillantor": _brightness_value = val
		"Sensibilitat del ratolí": _sens_value = val
		"Camp de visió (FOV)": _fov_value = val
		"Escala de la interfície": _ui_scale_value = val
		"Volum general": _master_value = val
		"Volum de la música": _music_value = val
		"Volum dels efectes": _sfx_value = val
		"Volum de la veu": _voice_value = val
		"Volum de l'ambient": _ambience_value = val
		"Intensitat del tremolor": _shake_value = val
		"Velocitat del text": _dialogue_speed_value = val
		"Sensibilitat en apuntar": _ads_value = val

	return sl


func _style_slider(sl: HSlider) -> void:
	var fill := StyleBoxFlat.new()
	fill.bg_color = MenuStyle.GOLD
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.02, 0.02, 0.02, 0.85)
	bg.border_color = MenuStyle.GOLD_DIM
	bg.set_border_width_all(1)
	sl.add_theme_stylebox_override("slider", bg)
	sl.add_theme_stylebox_override("grabber_area", fill)
	sl.add_theme_stylebox_override("grabber_area_highlight", fill)


func _sync_from_settings() -> void:
	_brightness_slider.value = GameSettings.brightness
	_brightness_value.text = "%d%%" % roundi(GameSettings.brightness * 100.0)
	_sens_slider.value = GameSettings.mouse_sensitivity
	_sens_value.text = "×%.2f" % GameSettings.mouse_sensitivity
	_fov_slider.value = GameSettings.fov
	_fov_value.text = "%d°" % roundi(GameSettings.fov)
	_ui_scale_slider.value = GameSettings.ui_scale
	_ui_scale_value.text = "%d%%" % roundi(GameSettings.ui_scale * 100.0)
	_master_slider.value = GameSettings.master_volume
	_master_value.text = "%d%%" % roundi(GameSettings.master_volume * 100.0)
	_music_slider.value = GameSettings.music_volume
	_music_value.text = "%d%%" % roundi(GameSettings.music_volume * 100.0)
	_sfx_slider.value = GameSettings.sfx_volume
	_sfx_value.text = "%d%%" % roundi(GameSettings.sfx_volume * 100.0)
	_voice_slider.value = GameSettings.voice_volume
	_voice_value.text = "%d%%" % roundi(GameSettings.voice_volume * 100.0)
	_ambience_slider.value = GameSettings.ambience_volume
	_ambience_value.text = "%d%%" % roundi(GameSettings.ambience_volume * 100.0)
	_shake_slider.value = GameSettings.screen_shake
	_shake_value.text = "%d%%" % roundi(GameSettings.screen_shake * 100.0)
	_dialogue_speed_slider.value = GameSettings.dialogue_speed
	_dialogue_speed_value.text = "×%.1f" % GameSettings.dialogue_speed
	_ads_slider.value = GameSettings.ads_sensitivity
	_ads_value.text = "×%.2f" % GameSettings.ads_sensitivity
	_select_option_value(_window_mode_option, GameSettings.window_mode)
	_select_option_value(_quality_option, GameSettings.quality_preset)
	_select_option_value(_upscale_option, GameSettings.upscale_mode)
	_select_option_value(_fps_option, GameSettings.fps_limit)
	_vsync_check.set_pressed_no_signal(GameSettings.vsync_enabled)
	_invert_check.set_pressed_no_signal(GameSettings.invert_y)
	_pause_focus_check.set_pressed_no_signal(GameSettings.pause_on_focus_loss)
	_head_bob_check.set_pressed_no_signal(GameSettings.head_bob)
	_damage_vignette_check.set_pressed_no_signal(GameSettings.damage_vignette)
	_retro_filter_check.set_pressed_no_signal(GameSettings.retro_filter)
	_skip_seen_check.set_pressed_no_signal(GameSettings.dialogue_skip_seen)
	_auto_advance_check.set_pressed_no_signal(GameSettings.dialogue_auto_advance)
	_sprint_toggle_check.set_pressed_no_signal(GameSettings.sprint_toggle)
	_crouch_toggle_check.set_pressed_no_signal(GameSettings.crouch_toggle)
	_aim_toggle_check.set_pressed_no_signal(GameSettings.aim_toggle)
	_block_toggle_check.set_pressed_no_signal(GameSettings.block_toggle)
	_accessibility.sync()
	_sync_radio_station()

func _on_station_option_selected(index: int) -> void:
	var radio_node := get_node_or_null("/root/Radio")
	if radio_node == null or _station_option == null:
		return
	if index < 0 or index >= _station_option.item_count:
		return
	var id_index := _station_option.get_item_id(index)
	if id_index < 0 or id_index >= _radio_station_ids.size():
		return
	radio_node.call("set_station", _radio_station_ids[id_index])
	_play_ui("click")


func _on_radio_station_changed(_id: Variant = null) -> void:
	_sync_radio_station()


func _sync_radio_station() -> void:
	var radio_node := get_node_or_null("/root/Radio")
	if radio_node == null or _station_option == null:
		return
	var current = radio_node.get("current_station")
	var target_index := -1
	for i in range(_radio_station_ids.size()):
		if _radio_station_ids[i] == current:
			target_index = i
			break
	if target_index < 0:
		return
	for i in range(_station_option.item_count):
		if _station_option.get_item_id(i) == target_index:
			_station_option.select(i)
			return


func _select_option_value(option: OptionButton, value: int) -> void:
	for i in range(option.item_count):
		if option.get_item_id(i) == value:
			option.select(i)
			return


## Obre la tria de cançons de la ràdio (pantalla reutilitzable per a més
## emissores en el futur).
func _on_radio_pressed() -> void:
	if _radio_screen == null:
		return
	_panel.visible = false
	_radio_screen.open()


## En tancar la tria de cançons, torna a mostrar el panell d'opcions.
func _on_radio_closed() -> void:
	_panel.visible = true
	if _radio_button != null:
		_radio_button.grab_focus()


## Obre la pantalla de remapatge de tecles i botons.
func _on_controls_pressed() -> void:
	if _controls_screen == null:
		return
	_panel.visible = false
	_controls_screen.open()


func _on_controls_closed() -> void:
	_panel.visible = true
	if _controls_button != null:
		_controls_button.grab_focus()


func _gold_line() -> Control:
	var line := ColorRect.new()
	line.color = MenuStyle.GOLD_DIM
	line.custom_minimum_size = Vector2(0, 2)
	return line


func _play_ui(kind: StringName) -> void:
	if not is_inside_tree():
		return
	var audio := get_node_or_null("/root/AudioDirector")
	if audio != null:
		audio.call("play_ui", kind, -5.0)
