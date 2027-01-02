class_name CheatEvents
extends VBoxContainer
## Pestanya «Esdeveniments» del menú de trampes: una llista de moments importants per saltar-hi directament.
## Què passa a cadascun és a la taula de `StoryEvents`; aquí només es dibuixa.

## Text per a la línia d'estat del menú.
signal said(text: String)
## S'està a punt de canviar d'escena: el menú s'ha de tancar.
signal leaving

const NOTICE := "La partida es desa abans de saltar-hi i després ja no es desa sola: per tornar on eres, carrega l'última partida."

var _supports: CheckButton
var _equipped: CheckButton
## id de l'esdeveniment → el seu botó.
var _buttons := {}


func _ready() -> void:
	add_theme_constant_override("separation", 8)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	var notice := MenuStyle.label(NOTICE, 14, MenuStyle.TEXT)
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(notice)
	var options := HBoxContainer.new()
	options.add_theme_constant_override("separation", 24)
	add_child(options)
	_equipped = _check(options, "Dona'm equip de combat", true)
	_supports = _check(options, "Batalla amb tots els suports", false)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)
	for group in StoryEvents.groups():
		list.add_child(MenuStyle.label(group, 17, MenuStyle.GOLD))
		for event in StoryEvents.EVENTS:
			if event["grup"] == group:
				list.add_child(_row(event))
		list.add_child(MenuStyle.spacer(6))


func _check(parent: Control, text: String, on: bool) -> CheckButton:
	var out := CheckButton.new()
	out.text = text
	out.button_pressed = on
	out.add_theme_font_size_override("font_size", 16)
	out.add_theme_color_override("font_color", MenuStyle.TEXT)
	parent.add_child(out)
	return out


func _row(event: Dictionary) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_theme_constant_override("separation", 0)
	texts.add_child(MenuStyle.label(event["nom"], 16, MenuStyle.TEXT))
	var about := MenuStyle.label(event["text"], 14, MenuStyle.TEXT_MUTED)
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texts.add_child(about)
	row.add_child(texts)
	var button := Button.new()
	button.text = "JUGAR-HO"
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	MenuStyle.style_button(button, 15)
	button.pressed.connect(_on_play.bind(String(event["id"])))
	row.add_child(button)
	_buttons[event["id"]] = button
	return row


func _on_play(id: String) -> void:
	var trip := StoryEvents.start(id, _supports.button_pressed, _equipped.button_pressed)
	if not trip["ok"]:
		said.emit(trip["reason"])
		return
	leaving.emit()
	GameState.modal_open = true
	LoadingScreen.change_scene_to(String(trip["scene_path"]), String(trip["title"]))
