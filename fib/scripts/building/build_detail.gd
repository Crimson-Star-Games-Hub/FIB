extends VBoxContainer
## Detall de la peça triada al catàleg de construcció: vista que gira, què fa,
## què costa i el botó per col·locar-la. Es fa servir amb `preload`.

signal place_pressed

const Thumbnails := preload("res://scripts/building/build_thumbnails.gd")

const WIDTH := 304.0
const PREVIEW_HEIGHT := 270.0
const PLACES := {&"floor": "Va a terra", &"wall": "Va a la paret", &"ceiling": "Va al sostre"}
const FUNCTIONS := {&"bed": "Llit per dormir", &"crafting": "Banc de fabricació"}

var _preview: Thumbnails.Preview
var _name: Label
var _place: Label
var _uses: Label
var _stored: Label
var _cost_title: Label
var _cost: VBoxContainer
var _reason: Label
var _button: Button


func _init() -> void:
	custom_minimum_size.x = WIDTH
	add_theme_constant_override("separation", 6)
	var frame := PanelContainer.new()
	frame.custom_minimum_size.y = PREVIEW_HEIGHT
	var style := MenuStyle.button_normal()
	style.set_border_width_all(1)
	style.set_content_margin_all(2)
	frame.add_theme_stylebox_override("panel", style)
	add_child(frame)
	_preview = Thumbnails.Preview.new()
	frame.add_child(_preview)
	_name = _line(21, MenuStyle.GOLD)
	_place = _line(14, MenuStyle.TEXT)
	_uses = _line(15, MenuStyle.GOLD)
	add_child(MenuStyle.separator())
	_stored = _line(15, MenuStyle.TEXT)
	_cost_title = _line(13, MenuStyle.TEXT_MUTED)
	_cost = VBoxContainer.new()
	_cost.add_theme_constant_override("separation", 3)
	_cost.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(_cost)
	_reason = _line(16, BuildScreen.BAD)
	_reason.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_button = Button.new()
	# El caràcter invisible evita que la font enganxi «L·L» en un sol dibuix.
	_button.text = "COL\u200c·LOCAR"
	_button.focus_mode = Control.FOCUS_NONE
	_button.custom_minimum_size.y = 48
	MenuStyle.style_button(_button, 19)
	_button.add_theme_color_override("font_disabled_color", MenuStyle.TEXT_MUTED)
	_button.pressed.connect(place_pressed.emit)
	add_child(_button)


func _line(font_size: int, color: Color) -> Label:
	var label := MenuStyle.label("", font_size, color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(label)
	return label


func show_piece(zone: BuildZone, id: StringName) -> void:
	var info := BuildCatalog.entry(id)
	_preview.show_piece(id)
	for child in _cost.get_children():
		child.free()
	var known := not info.is_empty()
	for label: Label in [_place, _uses, _stored, _cost_title, _reason]:
		label.visible = known
	_button.disabled = true
	if not known:
		_name.text = ""
		return
	_name.text = info["name"]
	var measure := BuildShape.of(id).aabb.size
	_place.text = "%s   ·   %d × %d × %d cm" % [PLACES.get(info["mount"], ""),
		ceili(measure.x * 100.0), ceili(measure.z * 100.0), ceili(measure.y * 100.0)]
	_uses.text = "\n".join(uses(info).map(func(use: String) -> String: return "◆ " + use))
	_uses.visible = not _uses.text.is_empty()
	_show_cost(id, zone.stored_count(id))
	var blocker := zone.build_blocker(id)
	_reason.visible = not blocker.is_empty()
	_reason.text = "✗ " + blocker
	_button.disabled = _reason.visible


## Què fa una peça, a més de fer bonic.
static func uses(info: Dictionary) -> Array:
	var out: Array = []
	if not (info["light"] as Dictionary).is_empty():
		out.append("Fa llum")
	if FUNCTIONS.has(info["function"]):
		out.append(FUNCTIONS[info["function"]])
	if not LootPropCatalog.profile_for(info["kit"], info["asset"]).is_empty():
		out.append("Espai per desar coses")
	return out


func _show_cost(id: StringName, stored: int) -> void:
	_stored.visible = stored > 0
	_stored.text = "✓ Al magatzem: %d (gratis)" % stored
	BuildScreen.paint(_stored, BuildScreen.GOOD)
	if GameState.cheat_free_build:
		_cost_title.text = "COST"
		_cost.add_child(MenuStyle.label("✓ Gratis (trampa)", 15, BuildScreen.GOOD))
		return
	_cost_title.text = "COST DE FER-NE UNA ALTRA" if stored > 0 else "COST"
	var price := BuildCosts.cost(id)
	for item in price:
		_add_cost_row(item, int(price[item]))


func _add_cost_row(item: StringName, need: int) -> void:
	var have := GameState.inventory.count_of(item)
	var enough := have >= need
	var color := BuildScreen.GOOD if enough else BuildScreen.BAD
	var def := ItemDB.by_id(item)
	var row := HBoxContainer.new()
	var label := MenuStyle.label("%s %d %s" % ["✓" if enough else "✗", need,
		def.display_name if def != null else String(item)], 16, color)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	row.add_child(MenuStyle.label("en tens %d" % have, 14, MenuStyle.TEXT))
	_cost.add_child(row)
