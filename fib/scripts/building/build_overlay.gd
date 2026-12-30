class_name BuildOverlay
extends Control
## Informació del mode de construcció mentre es camina: zona, límits, peça i
## controls. No atura el joc ni toca el ratolí.
##
## `show_*` es criden a cada fotograma: només es refà el text quan canvia el que
## s'ensenya.

## Dalt, sota el seguiment de la missió del HUD; a baix, sobre els subtítols.
const TOP_MARGIN := 46.0
const TRACKER_GAP := 10.0
const BOTTOM_MARGIN := 160.0
const PANEL_WIDTH := 620.0
const HUD_TRACKER := "TrackerMissio"

var _header: PanelContainer
var _title: Label
var _limits: Label
var _panel: PanelContainer
var _name: Label
var _info: Label
var _status: Label
var _hints: Label
## El que s'ensenya ara; si no canvia, no es toca res.
var _shown: Array = []
var _tracker: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_header = _build_panel(Control.PRESET_CENTER_TOP)
	_header.offset_top = TOP_MARGIN
	var head := _header.get_child(0)
	_title = _add_line(head, 19, MenuStyle.GOLD)
	_limits = _add_line(head, 15, MenuStyle.TEXT)
	_panel = _build_panel(Control.PRESET_CENTER_BOTTOM)
	_panel.custom_minimum_size.x = PANEL_WIDTH
	_panel.offset_bottom = -BOTTOM_MARGIN
	_panel.offset_top = -BOTTOM_MARGIN
	var box := _panel.get_child(0)
	_name = _add_line(box, 21, MenuStyle.GOLD)
	_info = _add_line(box, 15, MenuStyle.TEXT)
	_status = _add_line(box, 17, MenuStyle.TEXT)
	box.add_child(_ignore(MenuStyle.separator()))
	_hints = _add_line(box, 15, MenuStyle.TEXT)
	GameSettings.settings_changed.connect(_on_settings_changed)
	ControlBindings.bindings_changed.connect(_forget)
	ControlBindings.device_changed.connect(_forget)


## Sense res a les mans. `target` és la peça que es mira (null si cap) i
## `message`, un avís curt.
func show_browse(zone: BuildZone, target: BuildPiece, message := "") -> void:
	_place_header()
	var id := target.id if target != null else &""
	if not _changed([zone, zone.piece_count(), zone.light_count(), id, message]):
		return
	_show_zone(zone)
	if target == null:
		_name.text = "Mira una peça o obre el catàleg"
	else:
		_name.text = BuildCatalog.entry(id).get("name", "")
	_set_line(_info, "" if target == null else
		"Desmuntada: %s" % BuildCosts.describe(BuildCosts.refund(id)), MenuStyle.TEXT)
	_set_line(_status, message, MenuStyle.GOLD)
	var hints: Array = [[&"build_catalog", "Catàleg"]]
	if target != null:
		hints += [[&"attack", "Moure"], [&"reload", "Desmuntar"], [&"throw", "Desar al magatzem"]]
	_show_hints(hints + [[&"build_mode", "Sortir"]])


## Col·locant una peça. `moving` és cert si ja existia; `reason` diu per què no
## es pot posar aquí ("" si es pot).
func show_placing(zone: BuildZone, id: StringName, moving: bool, reason: String,
		snap: bool) -> void:
	_place_header()
	var stored := zone.stored_count(id)
	if not _changed([zone, zone.piece_count(), zone.light_count(), id, moving, reason, snap, stored]):
		return
	_show_zone(zone)
	_name.text = BuildCatalog.entry(id).get("name", "")
	_set_line(_info, "" if moving else _price(id, stored), MenuStyle.TEXT)
	if reason.is_empty():
		_set_line(_status, "✓ Es pot posar", BuildScreen.GOOD)
	else:
		_set_line(_status, "✗ " + reason, BuildScreen.BAD)
	_show_hints([
		[&"attack", "Posar"], [&"block", "Cancel\u200c·lar"],
		[&"build_rotate_left", &"build_rotate_right", "Girar"],
		[&"build_snap", "Quadrícula: %s" % ("sí" if snap else "no")],
	])


static func _price(id: StringName, stored: int) -> String:
	if stored > 0:
		return "Del magatzem (n'hi ha %d)" % stored
	if GameState.cheat_free_build:
		return "Gratis (trampa)"
	return "Cost: %s" % BuildCosts.describe(BuildCosts.cost(id))


func _changed(state: Array) -> bool:
	if state == _shown:
		return false
	_shown = state
	return true


func _forget(_device: StringName = &"") -> void:
	_shown = []


func _show_zone(zone: BuildZone) -> void:
	_title.text = "MODE CONSTRUCCIÓ — %s" % zone.title
	var pieces_full := zone.piece_count() >= zone.piece_limit
	var lights_full := zone.light_count() >= zone.light_limit
	_set_line(_limits, "%sPeces %d / %d     %sLlums %d / %d" % [
		"✗ " if pieces_full else "", zone.piece_count(), zone.piece_limit,
		"✗ " if lights_full else "", zone.light_count(), zone.light_limit,
	], BuildScreen.BAD if pieces_full or lights_full else MenuStyle.TEXT)


func _set_line(label: Label, text: String, color: Color) -> void:
	label.text = text
	label.visible = not text.is_empty()
	BuildScreen.paint(label, color)


## Cada control és [acció, ..., text]. Una acció sense tecla no surt.
func _show_hints(controls: Array) -> void:
	var parts: Array[String] = []
	for control in controls:
		var glyphs: Array[String] = []
		for action in control.slice(0, -1):
			var glyph: String = ControlBindings.glyph_bracketed(action)
			if not glyph.is_empty():
				glyphs.append(glyph)
		if not glyphs.is_empty():
			parts.append("%s %s" % [" ".join(glyphs), control[-1]])
	_hints.text = "    ".join(parts)


# --- Construcció i lloc ----------------------------------------------------------

func _build_panel(preset: Control.LayoutPreset) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.set_anchors_and_offsets_preset(preset)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN if preset == Control.PRESET_CENTER_BOTTOM \
		else Control.GROW_DIRECTION_END
	panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(panel)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)
	return panel


static func _panel_style() -> StyleBoxFlat:
	var style := MenuStyle.panel_style(MenuStyle.GOLD_DIM)
	if not GameSettings.access[&"high_contrast"]:
		style.bg_color.a = 0.82
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style


func _add_line(box: Node, font_size: int, color: Color) -> Label:
	var label := MenuStyle.label("", font_size, color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_ignore(label))
	return label


func _ignore(control: Control) -> Control:
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return control


## La capçalera baixa si el seguiment de la missió del HUD ocupa més línies.
func _place_header() -> void:
	if _tracker == null:
		var hud := get_tree().get_first_node_in_group("hud")
		if hud != null:
			_tracker = hud.get_node_or_null(HUD_TRACKER)
	var top := TOP_MARGIN
	if _tracker != null and _tracker.is_visible_in_tree():
		for line in _tracker.get_children():
			if line is Label and line.visible and not line.text.is_empty():
				top = maxf(top, (line as Label).get_global_rect().end.y + TRACKER_GAP)
	if not is_equal_approx(_header.offset_top, top):
		_header.offset_top = top
		_header.offset_bottom = top


func _on_settings_changed() -> void:
	for panel: PanelContainer in [_header, _panel]:
		panel.add_theme_stylebox_override("panel", _panel_style())
	Accessibility.apply_contrast(self, GameSettings.access[&"high_contrast"])
	_forget()
