class_name RewardNotice
extends Control
## Avís emergent amb la llista del que el jugador acaba de rebre per un diàleg:
## objectes, Vaines, XP o curació.
##
## Viu al HUD amb un `z_index` alt perquè es vegi per damunt del modal de
## diàleg mentre la conversa encara és oberta. Els avisos seguits fan cua i es
## mostren d'un en un.

const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
const TEXT := Color(0.9, 0.85, 0.75)
const PANEL_WIDTH := 340.0
const RIGHT_MARGIN := 24.0
const TOP_MARGIN := 96.0
## Durada total de l'avís i temps d'entrada/sortida amb fosa.
const HOLD_TIME := 3.4
const FADE_IN_TIME := 0.18
const FADE_OUT_TIME := 0.55
## Límit d'avisos pendents perquè una ràfega de recompenses no s'encalli.
const MAX_QUEUE := 4

var _panel: PanelContainer
var _lines_box: VBoxContainer
var _current_texts: Array[String] = []
var _pending: Array = []
var _showing := false
var _tween: Tween


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 120
	_build()


func _build() -> void:
	if _panel != null:
		return
	_panel = PanelContainer.new()
	_panel.name = "PanellAvis"
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.custom_minimum_size = Vector2(PANEL_WIDTH, 0)
	_panel.anchor_left = 1.0
	_panel.anchor_top = 0.0
	_panel.anchor_right = 1.0
	_panel.anchor_bottom = 0.0
	_panel.offset_left = -RIGHT_MARGIN - PANEL_WIDTH
	_panel.offset_right = -RIGHT_MARGIN
	_panel.offset_top = TOP_MARGIN
	_panel.offset_bottom = TOP_MARGIN
	_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_panel.grow_vertical = Control.GROW_DIRECTION_END
	var style := MenuStyle.panel_style(GOLD)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 12
	style.content_margin_bottom = 14
	_panel.add_theme_stylebox_override("panel", style)
	_panel.visible = false
	add_child(_panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	_panel.add_child(box)

	var title := MenuStyle.label("HAS REBUT", 15, GOLD)
	box.add_child(title)

	var separator := ColorRect.new()
	separator.custom_minimum_size = Vector2(0, 1)
	separator.color = GOLD_DIM
	box.add_child(separator)

	_lines_box = VBoxContainer.new()
	_lines_box.add_theme_constant_override("separation", 4)
	box.add_child(_lines_box)


## Mostra un lot de recompenses. Cada entrada és un diccionari amb `kind`
## (`item`, `vaines`, `xp` o `heal`) i el valor corresponent.
func show_rewards(rewards: Array) -> void:
	_ensure_built()
	var lines: Array[String] = []
	for entry in rewards:
		if not (entry is Dictionary):
			continue
		var text := format_entry(entry as Dictionary)
		if text != "":
			lines.append(text)
	if lines.is_empty():
		return
	if _showing:
		if _pending.size() >= MAX_QUEUE:
			_pending.pop_front()
		_pending.append(lines)
		return
	_show_lines(lines)


## Text visible de cada línia de l'avís actual (per a les proves i el HUD).
func get_current_lines() -> Array[String]:
	var out: Array[String] = []
	out.assign(_current_texts)
	return out


## Cert mentre hi ha una fitxa visible (encara que s'estigui esvaint).
func is_showing() -> bool:
	return _showing


## Converteix una entrada de recompensa en la línia que veu el jugador.
static func format_entry(entry: Dictionary) -> String:
	match String(entry.get("kind", "")):
		"item":
			var item_name := String(entry.get("name", entry.get("id", "")))
			if item_name == "":
				return ""
			var count := int(entry.get("count", 1))
			if count > 1:
				return "%s ×%d" % [item_name, count]
			return item_name
		"vaines":
			var vaines := int(entry.get("amount", 0))
			return "+%d Vaines" % vaines if vaines > 0 else ""
		"xp":
			var xp := int(entry.get("amount", 0))
			return "+%d XP" % xp if xp > 0 else ""
		"heal":
			var hp := int(entry.get("amount", 0))
			return "+%d PV" % hp if hp > 0 else ""
	return ""


func _ensure_built() -> void:
	if _panel == null:
		_build()


func _show_lines(lines: Array[String]) -> void:
	_ensure_built()
	_showing = true
	_current_texts.assign(lines)
	for child in _lines_box.get_children():
		_lines_box.remove_child(child)
		child.queue_free()
	for text in lines:
		var line := MenuStyle.label("◆  " + text, 16, TEXT)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.custom_minimum_size = Vector2(PANEL_WIDTH - 32.0, 0)
		_lines_box.add_child(line)
	_panel.visible = true
	_panel.modulate.a = 0.0
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_panel, "modulate:a", 1.0, FADE_IN_TIME)
	_tween.tween_interval(HOLD_TIME)
	_tween.tween_property(_panel, "modulate:a", 0.0, FADE_OUT_TIME)
	_tween.tween_callback(_finish_current)


func _finish_current() -> void:
	_showing = false
	_current_texts = []
	if _panel != null:
		_panel.visible = false
	if _pending.is_empty():
		return
	var next_lines: Array[String] = []
	next_lines.assign(_pending.pop_front())
	_show_lines(next_lines)
