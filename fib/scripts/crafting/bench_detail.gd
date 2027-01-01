class_name BenchDetail
extends VBoxContainer
## Fitxa de la dreta del banc: l'objecte en 3D tal com quedarà, què fa, com canvien
## les seves característiques i què costa.

const GOOD := Color(0.48, 0.82, 0.57)
const BAD := Color(0.94, 0.47, 0.38)
const PREVIEW_HEIGHT := 190.0
const STATS_RATIO := 1.15

var compare: Label
var _preview: ItemPreview
var _title: Label
var _tags: HFlowContainer
var _desc: Label
var _stats: BenchStats
var _facts: Label
var _needs: BenchNeeds
var _status: Label


func _init() -> void:
	add_theme_constant_override("separation", 8)
	var showcase := PanelContainer.new()
	showcase.custom_minimum_size = Vector2(0, PREVIEW_HEIGHT)
	showcase.size_flags_vertical = Control.SIZE_EXPAND_FILL
	showcase.add_theme_stylebox_override("panel", MenuStyle.box(
		Color(0.025, 0.024, 0.023, 0.92), MenuStyle.GOLD_DIM, 1, MenuStyle.PANEL_CUT, Vector2(6, 6)))
	add_child(showcase)
	_preview = ItemPreview.new()
	showcase.add_child(_preview)

	_title = MenuStyle.label("—", 26, MenuStyle.GOLD)
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_title)
	_tags = HFlowContainer.new()
	_tags.add_theme_constant_override("h_separation", 8)
	_tags.add_theme_constant_override("v_separation", 6)
	add_child(_tags)
	_desc = _text(16, MenuStyle.TEXT)
	add_child(_desc)
	add_child(MenuStyle.separator())

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 28)
	add_child(columns)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = STATS_RATIO
	columns.add_child(left)
	_stats = BenchStats.new()
	_stats.add_theme_constant_override("separation", 1)
	left.add_child(_stats)
	_facts = _text(16, MenuStyle.TEXT)
	left.add_child(_facts)
	compare = _text(15, MenuStyle.TEXT_MUTED)
	left.add_child(compare)
	_needs = BenchNeeds.new()
	_needs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(_needs)
	_status = _text(16, MenuStyle.TEXT_MUTED)
	add_child(_status)


func clear(title: String = "—", desc: String = "") -> void:
	_title.text = title
	_desc.text = desc
	_desc.visible = not desc.is_empty()
	_facts.text = ""
	_facts.visible = false
	compare.text = ""
	compare.visible = false
	_status.text = ""
	_stats.clear()
	_needs.clear()
	for tag in _tags.get_children():
		_tags.remove_child(tag)
		tag.queue_free()
	_tags.visible = false


func show_object(def: ItemDef) -> void:
	# Sense model s'amaga: el visor conservaria l'última imatge.
	_preview.visible = _preview.show_item(def)


func describe(text: String) -> void:
	_desc.text = text
	_desc.visible = not text.is_empty()


## Ensenya les característiques d'una arma i què canvia respecte de `before`.
func show_weapon(after: ItemDef, before: ItemDef = null) -> void:
	_stats.show_weapon(after, before)


## Dades soltes dels objectes que no són armes.
func facts(text: String) -> void:
	_facts.text = text
	_facts.visible = not text.is_empty()


func compare_with(text: String) -> void:
	compare.text = text
	compare.visible = not text.is_empty()


func show_needs(check: Dictionary) -> void:
	_needs.show_check(check)


func show_yields(check: Dictionary) -> void:
	_needs.show_yields(check)


func status(text: String, color: Color) -> void:
	_status.text = text
	_status.add_theme_color_override("font_color", color)


## Etiquetes curtes sota el nom: augments, visió nocturna, telèmetre...
func tag(text: String) -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", MenuStyle.box(
		Color(0.23, 0.18, 0.085, 1.0), MenuStyle.GOLD, 1, 5, Vector2(10, 3)))
	panel.add_child(MenuStyle.label(text.to_upper(), 14, MenuStyle.BRIGHT))
	_tags.add_child(panel)
	_tags.visible = true


func tag_optic(id: StringName) -> void:
	if not WeaponOptics.spec(id).is_empty():
		for text in WeaponOptics.features(id):
			tag(text)


static func _text(size_px: int, color: Color) -> Label:
	var label := MenuStyle.label("", size_px, color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label
