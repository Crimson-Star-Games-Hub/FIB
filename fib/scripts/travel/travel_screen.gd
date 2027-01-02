class_name TravelScreen
extends Control
## Pantalla d'un viatge: qui viatja avança pel camí del mapa mentre corren el rellotge, els quilòmetres i el
## dipòsit, i s'atura quan passa alguna cosa (`TravelEvents`). Amb moviment reduït no hi ha animació: es passa
## d'un esdeveniment al següent i, en arribar, surt el resum.

signal arrived(journey: Journey)
## Una resposta porta a una escena de carretera (`journey.road`).
signal road_entered(journey: Journey)

const PDATA := preload("res://scripts/provincial_map_data.gd")

## Segons que dura l'animació, segons si el viatge és curt o llarg.
const SECONDS := Vector2(6.0, 10.0)
const LONG_KM := 600.0
const FAST := 4.0
const STRIP_HEIGHT := 92.0
## So de cada mitjà: bucle, to i volum (dB).
const SOUNDS := {
	Journey.VEHICLE: [&"generator", 1.45, -14.0],
	Journey.CARAVAN: [&"generator", 0.95, -17.0],
	Journey.TRAIN: [&"generator", 0.72, -14.0],
	Journey.WALK: [&"wind", 1.0, -12.0],
}

var _journey: Journey
var _at := 0.0
var _fast := false
var _event_id := ""
var _map: ProvincialMap
var _marker: TravelMarker
var _readouts: Dictionary = {}
var _fast_button: Button
var _panel: ChoicePanel
var _sound: AudioStreamPlayer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build()


func open_for(journey: Journey) -> void:
	_journey = journey
	_at = journey.at
	_fast = false
	_panel.visible = false
	GameState.road.travelling = true
	set_process(true)
	var local := PDATA.same_province(journey.from, journey.to) and not PDATA.is_far(journey.from) and not PDATA.is_far(journey.to)
	_map.by_road = journey.kind() != Journey.WALK
	var known := {}
	for id: StringName in [journey.from, journey.to, PDATA.capital_of(PDATA.province_of(journey.from))]:
		known[String(id)] = true
	_map.set_state(journey.from, known, journey.to, not local)
	_marker.kind = journey.kind()
	for key: String in _readouts:
		_readouts[key].get_parent().visible = key in _shown_readouts()
	_play_sound()
	visible = true
	_refresh()
	if GameSettings.access[&"reduced_motion"]:
		_skip_ahead.call_deferred()


## Continua un viatge que s'havia aturat a la carretera, pel node on ha portat el que hi ha passat.
func resume(journey: Journey, exit: String) -> void:
	var outcome := journey.leave_road(exit)
	open_for(journey)
	_event_id = outcome["event"]
	_show_node(outcome["node"], PackedStringArray())


func is_stopped() -> bool:
	return _panel.visible


func _process(delta: float) -> void:
	if not visible or _panel.visible or _journey == null or GameSettings.access[&"reduced_motion"]:
		return
	_at = minf(_target(), _at + delta * (FAST if _fast else 1.0) / _duration())
	_refresh()
	if _at >= _target():
		_reach()


func _duration() -> float:
	return lerpf(SECONDS.x, SECONDS.y, clampf(_journey.km / LONG_KM, 0.0, 1.0))


## Fins on s'avança ara: la pròxima parada, o la destinació.
func _target() -> float:
	return float(_journey.stops[_journey.next_stop]["at"]) if _journey.next_stop < _journey.stops.size() else 1.0


## Amb moviment reduït, directe fins a la pròxima parada.
func _skip_ahead() -> void:
	if not _panel.visible:
		_at = _target()
		_refresh()
		_reach()


## S'ha arribat a la parada o a la destinació.
func _reach() -> void:
	_journey.advance(_at)
	if _journey.next_stop < _journey.stops.size():
		_event_id = _journey.stops[_journey.next_stop]["id"]
		_journey.next_stop += 1
		_show_node(TravelEvents.START, PackedStringArray())
	elif GameSettings.access[&"reduced_motion"]:
		_show_summary()
	else:
		_finish()


func _finish() -> void:
	set_process(false)
	_sound.stop()
	arrived.emit(_journey)


# --- Esdeveniments ---------------------------------------------------------------

func _show_node(node_id: String, lines: PackedStringArray) -> void:
	var event: Dictionary = TravelEvents.all()[_event_id]
	var node: Dictionary = event["nodes"][node_id]
	lines.append_array(TravelEvents.apply(node.get("effects", []), _journey))
	_open_panel(String(event["title"]), TravelEvents.text(node, _journey), lines)
	for option: Dictionary in TravelEvents.choices(node, _journey):
		var free: bool = option["missing"] == ""
		_panel.add_choice(option["label"] if free else "%s · %s" % [option["label"].trim_suffix("."), option["missing"]],
			_choose.bind(option["choice"]), free, option["check"])
	if not _panel.has_choices():
		_panel.add_choice("Continuar el camí.", _resume)
	_panel.focus_first()
	_refresh()


func _choose(choice: Dictionary) -> void:
	var outcome := TravelEvents.resolve(_event_id, choice, _journey)
	if choice.has("scene"):
		_journey.enter_road(_event_id, choice)
		set_process(false)
		road_entered.emit(_journey)
	elif choice.has("divert"):
		_journey.divert(StringName(choice["divert"]))
		_panel.visible = false
		_finish()
	elif outcome["next"] != "":
		_show_node(outcome["next"], outcome["lines"])
	else:
		_resume()


func _resume() -> void:
	_panel.visible = false
	_sound.stream_paused = false
	_fast = false
	_refresh()
	if GameSettings.access[&"reduced_motion"]:
		_skip_ahead()


func _show_summary() -> void:
	var lines := PackedStringArray()
	if _journey.hours > 0.0:
		lines.append(TravelInfo.hours_text(_journey.hours))
	if _journey.litres > 0.0:
		lines.append("-%s L" % TravelInfo.litres_text(_journey.litres))
	if _journey.rations > 0:
		lines.append("-" + TravelInfo.rations_text(_journey.rations))
	_open_panel("ARRIBADA", "%d km després, arribes a %s." % [_journey.km, PDATA.display_name(_journey.to)], lines)
	_panel.add_choice("Entrar-hi.", func() -> void:
		_panel.visible = false
		_finish())
	_panel.focus_first()


func _open_panel(title: String, text: String, lines: PackedStringArray) -> void:
	_sound.stream_paused = true
	_panel.open(title, text, lines)


# --- Entrada ---------------------------------------------------------------------

## Mentre dura el viatge, cap tecla no arriba al joc de sota.
func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey:
		return
	get_viewport().set_input_as_handled()
	if not event.pressed or event.is_echo():
		return
	if _panel.visible:
		_panel.press_number(event)
	elif event.is_action("ui_accept"):
		_toggle_fast()


func _toggle_fast() -> void:
	_fast = not _fast
	_refresh()


# --- Dades del viatge --------------------------------------------------------------

func _shown_readouts() -> Array[String]:
	var out: Array[String] = ["clock", "km"]
	match _journey.kind():
		Journey.VEHICLE:
			out.append_array(["tank", "rations"])
		Journey.WALK:
			out.append("rations")
		Journey.CARAVAN, Journey.TRAIN:
			out.append("vaines")
	return out


func _refresh() -> void:
	_marker.at = _at
	_marker.night = DayNight.night_factor_at(_journey.clock_at(_at))
	var total := _journey.total_hours_at(_at)
	var clock := fposmod(total, 24.0)
	_readouts["clock"].text = "DIA %d · %02d:%02d" % [int(total / 24.0) + 1, int(clock), int(fposmod(clock, 1.0) * 60.0)]
	_readouts["km"].text = "%d de %d" % [roundi(_journey.km * _at), _journey.km]
	_readouts["tank"].text = "%d L" % floori(_journey.litres_at(_at))
	_readouts["rations"].text = str(_journey.rations_at(_at))
	_readouts["vaines"].text = str(GameState.inventory.vaines)
	_fast_button.visible = not _panel.visible and not GameSettings.access[&"reduced_motion"]
	_fast_button.text = "A POC A POC  [Espai]" if _fast else "ACCELERAR  [Espai]"


func _play_sound() -> void:
	var spec: Array = SOUNDS[_journey.kind()]
	_sound.stream = AmbienceSoundLibrary.positional_loop_stream(spec[0])
	_sound.pitch_scale = spec[1]
	_sound.volume_db = spec[2]
	_sound.stream_paused = false
	_sound.play()


# --- Construcció -----------------------------------------------------------------------

func _build() -> void:
	var back := ColorRect.new()
	back.color = MenuStyle.INK
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	_map = ProvincialMap.new()
	_map.travelling = true
	add_child(_map)
	_map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_map.offset_top = STRIP_HEIGHT
	_marker = TravelMarker.new()
	_map.add_child(_marker)
	_marker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_strip()
	_panel = ChoicePanel.new()
	add_child(_panel)
	_panel.offset_top = STRIP_HEIGHT
	_sound = AudioStreamPlayer.new()
	_sound.bus = &"Ambience"
	add_child(_sound)


## Franja de dalt. La salut no hi surt perquè el HUD ja la deixa a la vista, a baix.
func _build_strip() -> void:
	var strip := PanelContainer.new()
	strip.add_theme_stylebox_override("panel", MenuStyle.box(MenuStyle.PANEL_BG, MenuStyle.GOLD_DIM, 1, 0, Vector2(40, 12)))
	add_child(strip)
	strip.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	strip.offset_bottom = STRIP_HEIGHT
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 56)
	strip.add_child(row)
	for spec: Array in [["clock", "HORA"], ["km", "QUILÒMETRES"], ["tank", "DIPÒSIT"], ["rations", "RACIONS"],
			["vaines", "VAINES"]]:
		var column := VBoxContainer.new()
		column.alignment = BoxContainer.ALIGNMENT_CENTER
		column.add_child(MenuStyle.label(spec[1], 14, MenuStyle.TEXT_MUTED))
		_readouts[spec[0]] = MenuStyle.label("", 24, MenuStyle.BRIGHT)
		column.add_child(_readouts[spec[0]])
		row.add_child(column)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(gap)
	_fast_button = Button.new()
	_fast_button.focus_mode = Control.FOCUS_NONE
	_fast_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	MenuStyle.style_button(_fast_button, 18)
	_fast_button.pressed.connect(_toggle_fast)
	row.add_child(_fast_button)

