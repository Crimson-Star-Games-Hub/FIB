class_name VehicleScreen
extends Control
## Panell d'un vehicle aparcat: quant queda al dipòsit, fins on arriba i què porta, amb tres accions:
## viatjar (mapa global), repostar i obrir el maleter.

signal closed
signal map_requested(vehicle: StringName)
signal trunk_requested(vehicle: StringName)

const PANEL_WIDTH := 460.0
const BAR_SIZE := Vector2(396, 14)

var _vehicle: StringName
var _title: Label
var _tank: Label
var _bar: ProgressBar
var _trunk: Label
var _fuel_button: Button
var _travel_button: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build()


func open_for(vehicle: StringName) -> void:
	_vehicle = vehicle
	visible = true
	_refresh()
	_travel_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("interact")):
		_close()
		get_viewport().set_input_as_handled()


func _close() -> void:
	visible = false
	closed.emit()


func _refresh() -> void:
	var data: Dictionary = VehicleCatalog.TYPES[_vehicle]
	var litres := GameState.vehicles.litres(_vehicle)
	_title.text = VehicleCatalog.display_name(_vehicle).to_upper()
	_tank.text = "DIPÒSIT  ·  %d de %d L  ·  arriba a %d km" % [floori(litres), int(data["tank"]),
		VehicleCatalog.range_km(_vehicle, litres)]
	_bar.max_value = float(data["tank"])
	_bar.value = litres
	_trunk.text = "MALETER  ·  %s de %d kg" % [VehicleTrunk.new(_vehicle).weight_text(), int(data["trunk"])]
	var at_hand := RoadTrip.fuel_at_hand(_vehicle)
	var poured := mini(at_hand, GameState.vehicles.room(_vehicle))
	_fuel_button.disabled = poured <= 0
	if poured > 0:
		_fuel_button.text = "REPOSTAR · %d L" % poured
	else:
		_fuel_button.text = "NO PORTES COMBUSTIBLE" if at_hand <= 0 else "DIPÒSIT PLE"


func _on_travel() -> void:
	_close()
	map_requested.emit(_vehicle)


func _on_trunk() -> void:
	_close()
	trunk_requested.emit(_vehicle)


func _on_refuel() -> void:
	RoadTrip.refuel(_vehicle)
	_refresh()
	if _fuel_button.disabled:
		_travel_button.grab_focus()


func _build() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.0, 0.0, 0.0, 0.55)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = PANEL_WIDTH
	panel.add_theme_stylebox_override("panel", MenuStyle.panel_style())
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	_title = MenuStyle.label("", 28, MenuStyle.GOLD)
	column.add_child(_title)
	column.add_child(MenuStyle.divider())
	_tank = MenuStyle.label("", 16, MenuStyle.TEXT)
	column.add_child(_tank)
	_bar = MenuStyle.bar(BAR_SIZE, MenuStyle.GOLD)
	column.add_child(_bar)
	_trunk = MenuStyle.label("", 16, MenuStyle.TEXT)
	column.add_child(_trunk)
	column.add_child(MenuStyle.spacer(6))
	_travel_button = _button(column, "VIATJAR", _on_travel)
	_fuel_button = _button(column, "REPOSTAR", _on_refuel)
	_button(column, "MALETER", _on_trunk)
	_button(column, "TANCAR", _close)


func _button(parent: Control, text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	MenuStyle.style_button(button, 18)
	button.pressed.connect(action)
	parent.add_child(button)
	return button
