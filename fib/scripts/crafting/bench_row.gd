class_name BenchRow
extends RefCounted
## Files i encapçalaments de la llista del banc de fabricació.

const HEIGHT := 60
const ICON_SIZE := 44
const PAD := Vector2(12, 7)


static func section(text: String, first: bool) -> Control:
	var box := MarginContainer.new()
	box.add_theme_constant_override("margin_top", 0 if first else 12)
	box.add_theme_constant_override("margin_bottom", 2)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	row.add_child(MenuStyle.label(text, 15, MenuStyle.GOLD))
	var line := MenuStyle.separator()
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(line)
	return box


static func make(entry: Dictionary, selected: bool) -> Button:
	var ok := bool(entry.get("ok", false))
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, HEIGHT)
	btn.clip_contents = true
	btn.focus_mode = Control.FOCUS_NONE
	var edge := MenuStyle.GOLD_DIM if ok else MenuStyle.GOLD_DIM.darkened(0.5)
	var normal := MenuStyle.box(Color(0.20, 0.16, 0.07, 0.95) if selected else Color(0.10, 0.095, 0.085, 0.9),
		MenuStyle.GOLD if selected else edge, 1, MenuStyle.BUTTON_CUT, PAD)
	if selected:
		# La triada es reconeix també per la forma: faixa gruixuda a l'esquerra.
		normal.border_width_left = 6
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.23, 0.18, 0.085, 1.0) if selected else Color(0.16, 0.14, 0.10, 0.95)
	hover.border_color = MenuStyle.GOLD
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)

	var pad := MarginContainer.new()
	pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "right"]:
		pad.add_theme_constant_override("margin_" + side, int(PAD.x))
	for side in ["top", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, int(PAD.y))
	btn.add_child(pad)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 12)
	pad.add_child(row)

	var icon := MenuStyle.icon_rect(entry.get("icon", null) as Texture2D, ICON_SIZE)
	icon.modulate.a = 1.0 if ok else 0.5
	row.add_child(icon)
	var texts := VBoxContainer.new()
	texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override("separation", -2)
	row.add_child(texts)
	var title_color := MenuStyle.BRIGHT if selected else (MenuStyle.TEXT if ok else MenuStyle.TEXT_MUTED)
	texts.add_child(_line(String(entry.get("name", "")), 18, title_color))
	texts.add_child(_line(String(entry.get("subtitle", "")), 14, MenuStyle.TEXT_MUTED))

	var status := MenuStyle.label(_trailing(entry, ok), 14,
		entry.get("trailing_color", BenchDetail.GOOD if ok else BenchDetail.BAD))
	status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status.size_flags_vertical = Control.SIZE_FILL
	row.add_child(status)
	return btn


## A la dreta: a punt, o què hi falta exactament.
static func _trailing(entry: Dictionary, ok: bool) -> String:
	if entry.has("trailing"):
		return String(entry["trailing"])
	if ok:
		return "A PUNT"
	var check: Dictionary = entry.get("check", {})
	if check.has("skill_ok") and not bool(check["skill_ok"]):
		return "FALTA HABILITAT"
	if check.has("materials_ok") and not bool(check["materials_ok"]):
		return "FALTA MATERIAL"
	return "NO ES POT"


static func _line(text: String, size: int, color: Color) -> Label:
	var label := MenuStyle.label(text, size, color)
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.clip_text = true
	return label
