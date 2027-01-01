class_name CheatClock
extends VBoxContainer
## Bloc «Temps del món» del menú de trampes: avança el rellotge de `DayNight`.

## Text per a la línia d'estat del menú.
signal said(text: String)

## Salts de temps predefinits (en hores del joc) del panell de rellotge.
const TIME_JUMP_HALF_HOUR := 0.5
const TIME_JUMP_HOUR := 1.0
const TIME_JUMP_HALF_DAY := 12.0
const TIME_JUMP_DAY := 24.0
## Salt personalitzat: de 0 a 720 hores més 0–59 minuts.
const TIME_CUSTOM_MIN := 0.0
const TIME_CUSTOM_MAX := 720.0
const TIME_CUSTOM_STEP := 1.0
const TIME_CUSTOM_DEFAULT := 6.0
const TIME_CUSTOM_MINUTES_MAX := 59

var _time_hours: SpinBox
var _time_minutes: SpinBox


func _ready() -> void:
	add_theme_constant_override("separation", 6)

	add_child(MenuStyle.label("TEMPS DEL MÓN", 17, MenuStyle.GOLD))

	var jumps := HBoxContainer.new()
	jumps.add_theme_constant_override("separation", 6)
	_add_action(jumps, "+30 MIN", _on_advance_time.bind(TIME_JUMP_HALF_HOUR))
	_add_action(jumps, "+1 HORA", _on_advance_time.bind(TIME_JUMP_HOUR))
	_add_action(jumps, "+12 HORES", _on_advance_time.bind(TIME_JUMP_HALF_DAY))
	_add_action(jumps, "+24 HORES", _on_advance_time.bind(TIME_JUMP_DAY))
	add_child(jumps)

	var custom := HBoxContainer.new()
	custom.add_theme_constant_override("separation", 8)
	custom.add_child(MenuStyle.label("Hores:", 15, MenuStyle.GOLD_DIM))
	_time_hours = SpinBox.new()
	_time_hours.min_value = TIME_CUSTOM_MIN
	_time_hours.max_value = TIME_CUSTOM_MAX
	_time_hours.step = TIME_CUSTOM_STEP
	_time_hours.value = TIME_CUSTOM_DEFAULT
	_time_hours.custom_minimum_size = Vector2(90, 0)
	custom.add_child(_time_hours)
	custom.add_child(MenuStyle.label("Minuts:", 15, MenuStyle.GOLD_DIM))
	_time_minutes = SpinBox.new()
	_time_minutes.min_value = 0
	_time_minutes.max_value = TIME_CUSTOM_MINUTES_MAX
	_time_minutes.step = 1
	_time_minutes.value = 0
	_time_minutes.custom_minimum_size = Vector2(76, 0)
	custom.add_child(_time_minutes)
	var go := _add_action(custom, "AVANÇAR", _on_advance_custom_time)
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(custom)


func _on_advance_time(hours: float) -> void:
	var clock := get_node_or_null("/root/DayNight")
	if clock == null or not clock.has_method("advance_hours"):
		said.emit("El rellotge del món no està disponible")
		return
	clock.advance_hours(hours)
	said.emit("Temps avançat %s  ·  %s" % [_format_duration(hours), clock.clock_text()])


func _on_advance_custom_time() -> void:
	var hours := float(_time_hours.value) + float(_time_minutes.value) / 60.0
	if hours <= 0.0:
		said.emit("Indica quantes hores o minuts vols avançar")
		return
	_on_advance_time(hours)


func _format_duration(hours: float) -> String:
	if hours < 1.0:
		return "%d min" % roundi(hours * 60.0)
	if absf(hours - 1.0) < 0.01:
		return "1 hora"
	if absf(hours - roundf(hours)) < 0.01:
		return "%d hores" % roundi(hours)
	return "%.1f hores" % hours


func _add_action(parent: Control, text: String, callback: Callable) -> Button:
	var btn := Button.new()
	btn.text = text
	MenuStyle.style_button(btn, 15)
	btn.pressed.connect(callback)
	parent.add_child(btn)
	return btn
