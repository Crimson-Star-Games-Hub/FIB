extends Control
## Menú principal (art decó). Permet començar una partida nova (que porta
## directament a la creació de personatge), jugar la missió d'introducció a la
## mansió, continuar una partida desada, obrir
## les opcions o sortir del joc.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
static var GAME_SCENE: String = SceneTransitionsScript.scene_path("hospital")
static var INTRO_SCENE: String = SceneTransitionsScript.scene_path("mansion")
const SaveSlotsScreenScript := preload("res://scripts/save_slots_screen.gd")

const CREDITS_TEXT := "Codename Iberia — Prototip jugable en desenvolupament\n\nMotor: Godot Engine 4.6\nModels hero Art Deco fets a Blender, materials PBR amb textures CC0 d'AmbientCG, tipografies Limelight (Sorkin Type) i Barlow (The Barlow Project) amb llicència OFL, post-processat propi i àudio dels packs del projecte.\n\nGràcies per jugar."
## Marge esquerre i amplada de la columna del menú.
const MARGIN := 120.0
const COLUMN_WIDTH := 430.0
const NIGHT := Color(0.012, 0.014, 0.02)
const REVEAL_TIME := 1.6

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
	_focus_entry("Continuar")


## NOVA PARTIDA: obre directament la creació de personatge.
func _on_new_game() -> void:
	_show_menu(false)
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
	_show_menu(true)
	_focus_entry("JocNou")


func _on_options() -> void:
	_show_menu(false)
	_options.open()


func _on_options_closed() -> void:
	_show_menu(true)
	_focus_entry("Opcions")


## Fons: el vestíbul en 3D, que es descobreix quan ha acabat de carregar, i un
## vel fosc a l'esquerra perquè el menú es llegeixi sempre.
func _build_background() -> void:
	var night := ColorRect.new()
	night.name = "Fons"
	night.mouse_filter = Control.MOUSE_FILTER_IGNORE
	night.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	night.color = NIGHT
	add_child(night)
	# Sense pantalla (proves) no hi ha res a dibuixar.
	if DisplayServer.get_name() != "headless":
		var backdrop := MenuBackdrop.new()
		backdrop.ready_to_show.connect(_reveal_backdrop.bind(night))
		add_child(backdrop)

	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	ramp.colors = PackedColorArray([Color(NIGHT, 0.9), Color(NIGHT, 0.55), Color(NIGHT, 0.0)])
	var shade_tex := GradientTexture2D.new()
	shade_tex.gradient = ramp
	var shade := TextureRect.new()
	shade.name = "Vel"
	shade.texture = shade_tex
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.anchor_right = 0.55
	add_child(shade)


func _reveal_backdrop(cover: ColorRect) -> void:
	var tween := create_tween()
	tween.tween_property(cover, "color:a", 0.0, REVEAL_TIME).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(cover.hide)


func _build_menu() -> void:
	var column := VBoxContainer.new()
	column.name = "Capcalera"
	column.position = Vector2(MARGIN, 0)
	column.anchor_top = 0.5
	column.anchor_bottom = 0.5
	column.offset_top = -290.0
	column.custom_minimum_size = Vector2(COLUMN_WIDTH, 0)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 0)
	add_child(column)

	var spaced := FontVariation.new()
	spaced.base_font = MenuStyle.TEXT_FONT
	spaced.spacing_glyph = 9
	var codename := MenuStyle.label("CODENAME", 34, MenuStyle.TEXT)
	codename.name = "Sobretitol"
	codename.add_theme_font_override("font", spaced)
	column.add_child(codename)
	var title := MenuStyle.label("IBERIA", 132, MenuStyle.GOLD)
	title.name = "Titol"
	column.add_child(title)
	column.add_child(MenuStyle.divider())

	var botons := VBoxContainer.new()
	botons.name = "Botons"
	botons.anchor_top = 0.5
	botons.anchor_bottom = 0.5
	botons.offset_left = MARGIN - 22.0
	botons.offset_top = 36.0
	botons.custom_minimum_size = Vector2(COLUMN_WIDTH, 0)
	botons.add_theme_constant_override("separation", 6)
	add_child(botons)
	# CONTINUAR va primer: és el que es vol gairebé sempre que hi ha partida.
	_add_entry(botons, "Continuar", "CONTINUAR", _on_continue)
	_add_entry(botons, "JocNou", "NOVA PARTIDA", _on_new_game)
	_add_entry(botons, "Introduccio", "INTRODUCCIÓ", _on_intro).tooltip_text = \
		"La missió de la mansió: el pròleg del joc."
	_add_entry(botons, "Opcions", "OPCIONS", _on_options)
	_add_entry(botons, "Surt", "SURT DEL JOC", func() -> void: get_tree().quit())


func _add_entry(parent: Node, id: String, text: String, action: Callable) -> Button:
	var btn := Button.new()
	btn.name = id
	btn.text = text
	MenuStyle.style_menu_entry(btn)
	btn.pressed.connect(action)
	parent.add_child(btn)
	return btn


## Mostra o amaga el menú (la creació, les opcions i les partides l'ocupen tot).
func _show_menu(shown: bool) -> void:
	for id in ["Botons", "Capcalera", "Credits", "Versio"]:
		var node := get_node_or_null(id) as Control
		if node != null:
			node.visible = shown


## Focus a l'opció `id`, o a NOVA PARTIDA si no es pot triar.
func _focus_entry(id: String) -> void:
	var btn := get_node_or_null("Botons/" + id) as Button
	if btn == null or btn.disabled:
		btn = get_node_or_null("Botons/JocNou") as Button
	if btn != null:
		btn.grab_focus()


## Peu del menú: crèdits discrets i versió del projecte.
func _build_footer() -> void:
	var credits := Button.new()
	credits.name = "Credits"
	credits.text = "CRÈDITS"
	credits.tooltip_text = "Motor, assets i agraïments."
	MenuStyle.style_menu_entry(credits, 16)
	credits.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	credits.offset_left = MARGIN - 22.0
	credits.offset_top = -78.0
	credits.offset_bottom = -42.0
	credits.offset_right = credits.offset_left + 150.0
	credits.pressed.connect(_on_credits)
	add_child(credits)

	var version := String(ProjectSettings.get_setting("application/config/version", "0.1.0"))
	var label := MenuStyle.label("v%s · PROTOTIP JUGABLE" % version, 15, Color(MenuStyle.TEXT, 0.6))
	label.name = "Versio"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	label.offset_left = -400.0
	label.offset_right = -56.0
	label.offset_top = -70.0
	label.offset_bottom = -44.0
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)


func _build_credits() -> void:
	_credits = AcceptDialog.new()
	_credits.name = "CreditsDialog"
	_credits.title = "CRÈDITS"
	_credits.dialog_text = CREDITS_TEXT
	_credits.dialog_autowrap = true
	_credits.ok_button_text = "TANCAR"
	add_child(_credits)


func _on_credits() -> void:
	if _credits != null:
		_credits.popup_centered(Vector2i(620, 360))


## CONTINUAR només es pot triar si hi ha alguna partida desada.
func _refresh_continue_button() -> void:
	var btn := get_node_or_null("Botons/Continuar") as Button
	if btn == null:
		return
	var save := get_node_or_null("/root/SaveGame")
	var has_save := save != null \
		and save.has_method("has_any_save") \
		and bool(save.call("has_any_save"))
	btn.disabled = not has_save
	btn.tooltip_text = "" if has_save else "Encara no hi ha cap partida guardada."


func _on_continue() -> void:
	if _slots == null or not SaveGame.has_any_save():
		return
	_show_menu(false)
	_slots.open(SaveSlotsScreenScript.MODE_LOAD)


func _on_slots_closed() -> void:
	_refresh_continue_button()
	_show_menu(true)
	_focus_entry("Continuar")
