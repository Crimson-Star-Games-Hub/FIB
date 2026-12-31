class_name AccessibilityOptions
extends VBoxContainer
## Bloc «Accessibilitat i assistència» del menú d'opcions. Cada fila surt de
## `ROWS`; el valor es llegeix i s'escriu a `GameSettings.access`.

## [clau, text, tries]. Sense tries és un interruptor.
const ROWS := [
	[&"subtitles", "Subtítols de les veus", []],
	[&"subtitle_size", "Mida dels subtítols", ["Petita", "Mitjana", "Gran"]],
	[&"subtitle_background", "Fons fosc darrere dels subtítols", []],
	[&"high_contrast", "Contrast alt en textos i panells", []],
	[&"colorblind", "Colors per a daltonisme", []],
	[&"reduced_motion", "Moviment reduït (sense balanceig, tremolor ni polsos)", []],
	[&"mono_audio", "So mono", []],
	[&"sound_cues", "Avisos visuals de sons importants", []],
	[&"hud_always", "HUD sempre visible", []],
	[&"difficulty", "Dificultat", ["Història", "Normal", "Dura"]],
	[&"invincible", "Invulnerable (només en Història)", []],
	[&"aim_assist", "Assistència d'apuntat", []],
]

## Clau -> CheckButton o OptionButton.
var controls := {}


func _init() -> void:
	name = "Accessibilitat"
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 10)
	add_child(MenuStyle.label("ACCESSIBILITAT I ASSISTÈNCIA", 17, MenuStyle.GOLD))
	for row in ROWS:
		if (row[2] as Array).is_empty():
			_add_check(row[0], row[1])
		else:
			_add_choice(row[0], row[1], row[2])


func _add_check(key: StringName, text: String) -> void:
	var check := CheckButton.new()
	check.text = text
	check.add_theme_color_override("font_color", MenuStyle.TEXT)
	check.add_theme_font_size_override("font_size", 17)
	check.toggled.connect(func(value: bool) -> void: GameSettings.set_access(key, value))
	add_child(check)
	controls[key] = check


func _add_choice(key: StringName, text: String, choices: Array) -> void:
	var row := HBoxContainer.new()
	add_child(row)
	var label := MenuStyle.label(text, 16, MenuStyle.TEXT)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	var option := OptionButton.new()
	option.custom_minimum_size = Vector2(190, 0)
	for choice in choices:
		option.add_item(choice)
	MenuStyle.style_button(option, 15)
	option.item_selected.connect(func(index: int) -> void:
		GameSettings.set_access(key, index)
		sync())
	row.add_child(option)
	controls[key] = option


## Posa cada fila al valor desat.
func sync() -> void:
	for key in controls:
		var value: Variant = GameSettings.access[key]
		if controls[key] is OptionButton:
			(controls[key] as OptionButton).select(int(value))
		else:
			(controls[key] as CheckButton).set_pressed_no_signal(bool(value))
	(controls[&"invincible"] as CheckButton).disabled = \
		GameSettings.access[&"difficulty"] != Accessibility.STORY
