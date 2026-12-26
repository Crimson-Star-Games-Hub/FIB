class_name PauseMenu
extends Control
## Menú de pausa (art decó). S'obre amb Esc durant la partida i congela tot el
## joc (`get_tree().paused = true`). Permet continuar, carregar partida
## (desactivat), guardar (desactivat), obrir les opcions o sortir al menú
## principal.

const SaveSlotsScreenScript := preload("res://scripts/save_slots_screen.gd")
##
## El node té `process_mode = PROCESS_MODE_ALWAYS` perquè pugui rebre entrada
## (Esc, navegació per fletxes/Enter, ratolí) mentre la resta del joc és en
## pausa. L'obre el HUD amb la tecla Esc; tancar-lo també es fa amb Esc (o el
## botó CONTINUAR).

signal closed

var _options: OptionsMenu
var _buttons: VBoxContainer
var _confirm_quit: ConfirmationDialog
var _slots


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	# Ha de seguir processant mentre el joc és en pausa.
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build_ui()
	_build_confirm_quit()
	_slots = SaveSlotsScreenScript.new()
	_slots.closed.connect(_on_slots_closed)
	add_child(_slots)
	_options = OptionsMenu.new()
	_options.process_mode = Node.PROCESS_MODE_ALWAYS
	_options.closed.connect(_on_options_closed)
	add_child(_options)
	_refresh_save_buttons()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause"):
		# Si el diàleg de confirmació és obert, que el gestioni ell.
		if _confirm_quit != null and _confirm_quit.visible:
			return
		# Si les opcions són obertes, les tanca l'OptionsMenu (ho gestiona
		# ell) i no pas el menú de pausa.
		if _options != null and _options.visible:
			return
		_resume()
		get_viewport().set_input_as_handled()


## Obre el menú i congela el joc.
func open() -> void:
	if visible:
		return
	visible = true
	_slots.visible = false
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_refresh_save_buttons()
	var btn := _buttons.get_node_or_null("Continuar") as Button
	if btn != null:
		btn.grab_focus()


func _resume() -> void:
	visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	closed.emit()


func _on_options() -> void:
	_buttons.visible = false
	_options.open()


func _on_options_closed() -> void:
	_buttons.visible = true
	_refresh_save_buttons()
	var btn := _buttons.get_node_or_null("Opcions") as Button
	if btn != null:
		btn.grab_focus()


func _on_save() -> void:
	if not SaveGame.can_save():
		return
	_buttons.visible = false
	_slots.open(SaveSlotsScreenScript.MODE_SAVE)


func _on_load() -> void:
	if not SaveGame.has_any_save():
		return
	_buttons.visible = false
	_slots.open(SaveSlotsScreenScript.MODE_LOAD)


func _on_slots_closed() -> void:
	_buttons.visible = true
	_refresh_save_buttons()
	var btn := _buttons.get_node_or_null("Guardar") as Button
	if btn != null:
		btn.grab_focus()


func _refresh_save_buttons() -> void:
	var load_btn := _buttons.get_node_or_null("Carregar") as Button
	if load_btn != null:
		load_btn.disabled = not SaveGame.has_any_save()
	var save_btn := _buttons.get_node_or_null("Guardar") as Button
	if save_btn != null:
		save_btn.disabled = not SaveGame.can_save()


func _on_quit() -> void:
	if _confirm_quit != null:
		_confirm_quit.popup_centered()
		return
	_do_quit()


func _do_quit() -> void:
	# Desem l'estat actual a l'autoguardat abans de sortir, si és possible.
	if SaveGame.can_save():
		SaveGame.autosave_now(true)
	# Tornem al menú principal. Cal treure la pausa abans de canviar d'escena,
	# perquè `paused` és propietat del SceneTree i sobreviu al canvi.
	get_tree().paused = false
	var radio := get_node_or_null("/root/Radio")
	if radio != null and radio.has_method("stop"):
		radio.stop()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


## Confirmació abans de deixar la partida: evita perdre progrés per un Esc o un
## clic accidental al botó SORTIR.
func _build_confirm_quit() -> void:
	_confirm_quit = ConfirmationDialog.new()
	_confirm_quit.name = "ConfirmacioSortir"
	_confirm_quit.title = "SORTIR DE LA PARTIDA"
	_confirm_quit.dialog_text = "Vols tornar al menú principal?\nEls canvis que no hagis guardat es perdran."
	_confirm_quit.ok_button_text = "SORTIR"
	_confirm_quit.cancel_button_text = "CANCEL·LAR"
	_confirm_quit.confirmed.connect(_do_quit)
	add_child(_confirm_quit)


# --- Construcció de la interfície -------------------------------------------

func _build_ui() -> void:
	# Fons fosc semitransparent (atrapa el clic per darrere).
	var bg := ColorRect.new()
	bg.name = "Backdrop"
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.0, 0.0, 0.0, 0.62)
	add_child(bg)

	# Contenidor que centra el marc a tota la pantalla.
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(440, 0)
	panel.add_theme_stylebox_override("panel", MenuStyle.panel_style())
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var title := MenuStyle.label("PAUSA", 28, MenuStyle.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	vbox.add_child(_spacer(2))

	_buttons = VBoxContainer.new()
	_buttons.add_theme_constant_override("separation", 8)
	vbox.add_child(_buttons)

	_add_button("Continuar", "CONTINUAR", _resume)
	var load_btn := _add_button("Carregar", "CARREGAR PARTIDA", _on_load)
	load_btn.tooltip_text = "Carrega una partida guardada."
	var save_btn := _add_button("Guardar", "GUARDAR", _on_save)
	save_btn.tooltip_text = "Desa la partida en una ranura."
	_add_button("Opcions", "OPCIONS", _on_options)
	_add_button("Sortir", "SORTIR", _on_quit)


func _add_button(nm: String, text: String, callback: Callable, disabled := false) -> Button:
	var b := Button.new()
	b.name = nm
	b.text = text
	MenuStyle.style_button(b, 20, disabled)
	if disabled:
		b.disabled = true
	else:
		b.pressed.connect(callback)
	_buttons.add_child(b)
	return b


func _spacer(h: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	return c
