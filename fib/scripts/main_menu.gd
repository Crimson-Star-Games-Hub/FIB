extends Control
## Menú principal (art decó). Permet començar una partida nova (que porta
## directament a la creació de personatge), jugar la missió d'introducció a la
## mansió, continuar (encara no disponible: cal un sistema de guardat), obrir
## les opcions o sortir del joc.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
static var GAME_SCENE: String = SceneTransitionsScript.scene_path("hospital")
static var INTRO_SCENE: String = SceneTransitionsScript.scene_path("mansion")
const SaveSlotsScreenScript := preload("res://scripts/save_slots_screen.gd")

const CREDITS_TEXT := "FIB — Prototip jugable en desenvolupament\n\nMotor: Godot Engine 4.6\nModels hero Art Deco fets a Blender, materials PBR amb textures CC0 d'AmbientCG, post-processat propi i àudio dels packs del projecte.\n\nGràcies per jugar."

var _options: OptionsMenu
var _creation: CharacterCreationScreen
var _credits: AcceptDialog
var _slots


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Al menú principal no hi ha d'haver música de partida (encara no hi ha
	# personatge): la ràdio arrenca en crear-lo.
	var radio := get_node_or_null("/root/Radio")
	if radio != null and radio.has_method("stop"):
		radio.stop()
	_build_background()
	_build_menu()
	_build_credits()
	_build_footer()
	_refresh_continue_button()
	_options = OptionsMenu.new()
	add_child(_options)
	_options.closed.connect(_on_options_closed)
	# Pantalla de creació de personatge per al flux NOVA PARTIDA.
	_creation = CharacterCreationScreen.new()
	_creation.cancellable = true
	_creation.character_created.connect(_on_character_created)
	_creation.cancelled.connect(_on_creation_cancelled)
	add_child(_creation)
	_slots = SaveSlotsScreenScript.new()
	_slots.closed.connect(_on_slots_closed)
	add_child(_slots)
	# Focus inicial perquè es pugui navegar amb fletxes i Enter des del principi.
	var btn := get_node_or_null("Botons/JocNou") as Button
	if btn != null:
		btn.grab_focus()


## NOVA PARTIDA: obre directament la creació de personatge.
func _on_new_game() -> void:
	var panel := get_node_or_null("Botons")
	if panel != null:
		panel.visible = false
	_creation.cancellable = true
	_creation.open()


## INTRODUCCIÓ: carrega la missió separada de la mansió.
func _on_intro() -> void:
	get_tree().change_scene_to_file(INTRO_SCENE)


## El jugador ha confirmat el personatge des del menú: comença el joc principal.
func _on_character_created(character: Dictionary) -> void:
	var new_name := String(character.get("name", ""))
	var gender := StringName(character.get("gender", GameState.GENDER_MALE))
	var allocations: Dictionary = character.get("attributes", {})
	var talent := StringName(character.get("talent", &""))
	var origin := StringName(character.get("origin", &""))
	var appearance: Dictionary = character.get("appearance", {})
	_creation.visible = false
	_creation.cancellable = false
	GameState.start_new_character(new_name, gender, allocations, origin, talent, appearance)
	GameState.first_mission = false
	GameState.modal_open = false
	DialogueManager.flags.clear()
	QuestManager.load_quests()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().change_scene_to_file(GAME_SCENE)


## El jugador ha tornat enrere des de la creació: recupera el menú.
func _on_creation_cancelled() -> void:
	_creation.visible = false
	var panel := get_node_or_null("Botons")
	if panel != null:
		panel.visible = true
	var btn := get_node_or_null("Botons/JocNou") as Button
	if btn != null:
		btn.grab_focus()


func _on_options() -> void:
	var panel := get_node_or_null("Botons")
	if panel != null:
		panel.visible = false
	_options.open()


func _on_options_closed() -> void:
	var panel := get_node_or_null("Botons")
	if panel != null:
		panel.visible = true
	var btn := get_node_or_null("Botons/JocNou") as Button
	if btn != null:
		btn.grab_focus()


func _build_background() -> void:
	# Fons fosc.
	var bg := ColorRect.new()
	bg.name = "Fons"
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.02, 0.025, 1.0)
	add_child(bg)

	# Raigs daurats darrere del títol (sol naixent art decó).
	var rays_center := Vector2(0, -140)
	for i in range(-3, 4):
		var ray := ColorRect.new()
		ray.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ray.color = Color(0.83, 0.65, 0.25, 0.16)
		ray.size = Vector2(6.0, 260.0)
		ray.position = rays_center - Vector2(3.0, 130.0)
		ray.pivot_offset = Vector2(3.0, 130.0)
		ray.rotation = deg_to_rad(float(i) * 12.0)
		add_child(ray)

	# Columnes laterals (art decó).
	for side in [-1.0, 1.0]:
		var pillar := ColorRect.new()
		pillar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pillar.color = Color(0.06, 0.055, 0.05, 1.0)
		pillar.anchor_left = 0.5 + side * 0.42
		pillar.anchor_right = 0.5 + side * 0.42
		pillar.anchor_top = 0.0
		pillar.anchor_bottom = 1.0
		pillar.offset_left = -13.0
		pillar.offset_right = 13.0
		pillar.offset_top = 0.0
		pillar.offset_bottom = 0.0
		add_child(pillar)

	# Línies daurades verticals a les columnes.
	for side in [-1.0, 1.0]:
		var line := ColorRect.new()
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.color = MenuStyle.GOLD_DIM
		line.anchor_left = 0.5 + side * 0.42
		line.anchor_right = 0.5 + side * 0.42
		line.anchor_top = 0.0
		line.anchor_bottom = 1.0
		line.offset_left = -2.0
		line.offset_right = 2.0
		add_child(line)

	# Marc daurat exterior.
	var frame := PanelContainer.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = 14.0
	frame.offset_top = 14.0
	frame.offset_right = -14.0
	frame.offset_bottom = -14.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0)
	style.border_color = MenuStyle.GOLD_DIM
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	frame.add_theme_stylebox_override("panel", style)
	add_child(frame)


func _build_menu() -> void:
	# Títol.
	var title := MenuStyle.label("FIB", 104, MenuStyle.GOLD)
	title.name = "Titol"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.anchor_left = 0.5
	title.anchor_right = 0.5
	title.anchor_top = 0.5
	title.anchor_bottom = 0.5
	title.position = Vector2(-260, -230)
	title.custom_minimum_size = Vector2(520, 0)
	add_child(title)

	# Diamant daurat damunt del títol.
	var diamond := ColorRect.new()
	diamond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	diamond.color = MenuStyle.GOLD
	diamond.size = Vector2(14, 14)
	diamond.position = Vector2(-7, -262)
	diamond.rotation = deg_to_rad(45.0)
	add_child(diamond)

	# Línia daurada divisòria.
	var divider := ColorRect.new()
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	divider.color = MenuStyle.GOLD
	divider.anchor_left = 0.5
	divider.anchor_right = 0.5
	divider.anchor_top = 0.5
	divider.anchor_bottom = 0.5
	divider.position = Vector2(-130, -100)
	divider.size = Vector2(260, 2)
	add_child(divider)

	# Subtítol.
	var subtitle := MenuStyle.label("— PLAÇA DEL SILENCI —", 15, MenuStyle.GOLD_DIM)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.anchor_left = 0.5
	subtitle.anchor_right = 0.5
	subtitle.anchor_top = 0.5
	subtitle.anchor_bottom = 0.5
	subtitle.position = Vector2(-220, -78)
	subtitle.custom_minimum_size = Vector2(440, 0)
	add_child(subtitle)

	# Botons.
	var botons := VBoxContainer.new()
	botons.name = "Botons"
	botons.anchor_left = 0.5
	botons.anchor_right = 0.5
	botons.anchor_top = 0.5
	botons.anchor_bottom = 0.5
	botons.position = Vector2(-160, -10)
	botons.custom_minimum_size = Vector2(320, 0)
	botons.add_theme_constant_override("separation", 10)
	add_child(botons)

	var btn_new := Button.new()
	btn_new.name = "JocNou"
	btn_new.text = "NOVA PARTIDA"
	MenuStyle.style_button(btn_new, 20)
	btn_new.pressed.connect(_on_new_game)
	botons.add_child(btn_new)

	var btn_intro := Button.new()
	btn_intro.name = "Introduccio"
	btn_intro.text = "INTRODUCCIÓ"
	btn_intro.tooltip_text = "La missió de la mansió: el pròleg del joc."
	MenuStyle.style_button(btn_intro, 20)
	btn_intro.pressed.connect(_on_intro)
	botons.add_child(btn_intro)

	var btn_continue := Button.new()
	btn_continue.name = "Continuar"
	btn_continue.text = "CONTINUAR"
	btn_continue.disabled = true
	btn_continue.tooltip_text = "Encara no hi ha cap partida guardada."
	MenuStyle.style_button(btn_continue, 18, true)
	btn_continue.pressed.connect(_on_continue)
	botons.add_child(btn_continue)

	var btn_options := Button.new()
	btn_options.name = "Opcions"
	btn_options.text = "OPCIONS"
	MenuStyle.style_button(btn_options, 20)
	btn_options.pressed.connect(_on_options)
	botons.add_child(btn_options)

	var btn_quit := Button.new()
	btn_quit.name = "Surt"
	btn_quit.text = "SURT DEL JOC"
	MenuStyle.style_button(btn_quit, 20)
	btn_quit.pressed.connect(func() -> void: get_tree().quit())
	botons.add_child(btn_quit)

	# Indicacions de navegació.
	var hint := MenuStyle.label("Fletxes ↑↓ + Enter per navegar · Ratolí per seleccionar", 13, MenuStyle.GOLD_DIM)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.anchor_left = 0.5
	hint.anchor_right = 0.5
	hint.anchor_top = 1.0
	hint.anchor_bottom = 1.0
	hint.position = Vector2(-280, -34)
	hint.custom_minimum_size = Vector2(560, 0)
	add_child(hint)


## Peu del menú: crèdits discrets i versió del projecte.
func _build_footer() -> void:
	var credits := Button.new()
	credits.name = "Credits"
	credits.text = "CRÈDITS"
	credits.tooltip_text = "Motor, assets i agraïments."
	MenuStyle.style_button(credits, 13, true)
	credits.anchor_left = 0.0
	credits.anchor_top = 1.0
	credits.anchor_right = 0.0
	credits.anchor_bottom = 1.0
	credits.position = Vector2(24, -40)
	credits.custom_minimum_size = Vector2(110, 28)
	credits.pressed.connect(_on_credits)
	add_child(credits)

	var version := String(ProjectSettings.get_setting("application/config/version", "0.1.0"))
	var version_label := MenuStyle.label("v%s · PROTOTIP JUGABLE" % version, 12, MenuStyle.GOLD_DIM)
	version_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	version_label.anchor_left = 1.0
	version_label.anchor_top = 1.0
	version_label.anchor_right = 1.0
	version_label.anchor_bottom = 1.0
	version_label.position = Vector2(-240, -36)
	version_label.custom_minimum_size = Vector2(216, 0)
	version_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(version_label)


func _build_credits() -> void:
	_credits = AcceptDialog.new()
	_credits.name = "CreditsDialog"
	_credits.title = "CRÈDITS"
	_credits.dialog_text = CREDITS_TEXT
	_credits.ok_button_text = "TANCAR"
	add_child(_credits)


func _on_credits() -> void:
	if _credits != null:
		_credits.popup_centered(Vector2i(620, 360))


## Activa CONTINUAR només quan hi ha un sistema de guardat i una partida. Mentre
## la Fase 1 no existeixi, el botó queda desactivat amb un text honest.
func _refresh_continue_button() -> void:
	var btn := get_node_or_null("Botons/Continuar") as Button
	if btn == null:
		return
	var save := get_node_or_null("/root/SaveGame")
	var has_save := save != null \
		and save.has_method("has_any_save") \
		and bool(save.call("has_any_save"))
	btn.disabled = not has_save
	btn.text = "CONTINUAR"
	btn.tooltip_text = "" if has_save else "Encara no hi ha cap partida guardada."
	MenuStyle.style_button(btn, 18, not has_save)


func _on_continue() -> void:
	if _slots == null or not SaveGame.has_any_save():
		return
	var panel := get_node_or_null("Botons")
	if panel != null:
		panel.visible = false
	_slots.open(SaveSlotsScreenScript.MODE_LOAD)


func _on_slots_closed() -> void:
	_refresh_continue_button()
	var panel := get_node_or_null("Botons")
	if panel != null:
		panel.visible = true
	var btn := get_node_or_null("Botons/Continuar") as Button
	if btn != null:
		btn.grab_focus()
