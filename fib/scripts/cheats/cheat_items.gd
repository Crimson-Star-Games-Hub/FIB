class_name CheatItems
extends VBoxContainer
## Pestanya «Objectes» del menú de trampes: qualsevol objecte d'`ItemDB`, sense límit de pes, amb cercador i filtre
## per categories.

## Text per a la línia d'estat del menú.
signal said(text: String)

const ITEM_ICON_SIZE := 24
## Id del filtre «Totes les categories» (evita el 0, que és `MISC`).
const ITEM_FILTER_ALL := -100
## Categories de `ItemDef` que es poden filtrar al catàleg d'objectes.
const ITEM_CATEGORIES := [
	ItemDef.Category.WEAPON,
	ItemDef.Category.ARMOR,
	ItemDef.Category.CONSUMABLE,
	ItemDef.Category.AMMO,
	ItemDef.Category.JUNK,
	ItemDef.Category.MISC,
]
## Lletres accentuades que la cerca ha de tractar com la seva versió simple.
const ACCENT_MAP := {
	"à": "a", "á": "a", "â": "a", "ä": "a",
	"è": "e", "é": "e", "ê": "e", "ë": "e",
	"ì": "i", "í": "i", "î": "i", "ï": "i",
	"ò": "o", "ó": "o", "ô": "o", "ö": "o",
	"ù": "u", "ú": "u", "û": "u", "ü": "u",
	"ç": "c", "ñ": "n", "·": " ",
}

var _quantity: SpinBox
var _search: LineEdit
var _category_filter: OptionButton
var _items_list: VBoxContainer
var _items_count: Label
## Objectes que passen el filtre actual; Enter dona el primer.
var _filtered_defs: Array[ItemDef] = []


func _ready() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 8)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	var title := MenuStyle.label("OBJECTES DEL JOC", 17, MenuStyle.GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	_items_count = MenuStyle.label("", 13, MenuStyle.GOLD_DIM)
	head.add_child(_items_count)
	head.add_child(MenuStyle.label("Quantitat", 14, MenuStyle.GOLD_DIM))
	_quantity = SpinBox.new()
	_quantity.min_value = 1
	_quantity.max_value = 999
	_quantity.step = 1
	_quantity.value = 1
	_quantity.custom_minimum_size = Vector2(96, 0)
	head.add_child(_quantity)
	add_child(head)

	var filters := HBoxContainer.new()
	filters.add_theme_constant_override("separation", 8)
	_search = LineEdit.new()
	_search.placeholder_text = "Cercar objecte (nom, id o descripció)…"
	_search.clear_button_enabled = true
	_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search.custom_minimum_size = Vector2(0, 36)
	_search.tooltip_text = "Filtra la llista a l'instant. Enter per obtenir el primer resultat."
	_search.add_theme_font_size_override("font_size", 15)
	_search.add_theme_color_override("font_color", MenuStyle.TEXT)
	_search.add_theme_color_override("font_placeholder_color", MenuStyle.GOLD_DIM)
	_search.add_theme_color_override("caret_color", MenuStyle.GOLD)
	_search.text_changed.connect(_on_item_search_changed)
	_search.text_submitted.connect(_on_item_search_submitted)
	filters.add_child(_search)

	_category_filter = OptionButton.new()
	_category_filter.add_item("Totes les categories", ITEM_FILTER_ALL)
	for category in ITEM_CATEGORIES:
		_category_filter.add_item(_category_name(category).capitalize(), int(category))
	_category_filter.select(0)
	MenuStyle.style_button(_category_filter, 14)
	_category_filter.item_selected.connect(_on_item_category_selected)
	filters.add_child(_category_filter)
	add_child(filters)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	_items_list = VBoxContainer.new()
	_items_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_items_list.add_theme_constant_override("separation", 4)
	scroll.add_child(_items_list)
	_rebuild_item_buttons()


func _on_give_item(def: ItemDef) -> void:
	var count := int(_quantity.value)
	if GameState.force_add_item(def, count):
		said.emit("+%d × %s" % [count, def.display_name])
	else:
		said.emit("No s'ha pogut afegir %s" % def.display_name)


func _on_item_search_changed(_text: String) -> void:
	_rebuild_item_buttons()


func _on_item_category_selected(_index: int) -> void:
	_rebuild_item_buttons()


## Enter al cercador: dona el primer objecte que coincideix amb el filtre.
func _on_item_search_submitted(text: String) -> void:
	if text.strip_edges().is_empty() or _filtered_defs.is_empty():
		return
	_on_give_item(_filtered_defs[0])


## Reconstrueix la llista d'objectes segons la cerca i la categoria triada.
func _rebuild_item_buttons() -> void:
	if _items_list == null:
		return
	for child in _items_list.get_children():
		_items_list.remove_child(child)
		child.queue_free()
	_filtered_defs.clear()

	var query := _normalize_text(_search.text) if _search != null else ""
	var category_id := -1
	if _category_filter != null and _category_filter.selected >= 0:
		category_id = _category_filter.get_item_id(_category_filter.selected)

	for def in ItemDB.all():
		if category_id >= 0 and int(def.category) != category_id:
			continue
		if not query.is_empty() and not _matches_query(def, query):
			continue
		_filtered_defs.append(def)
		_items_list.add_child(_make_item_button(def))

	if _items_count != null:
		_items_count.text = "%d objectes" % _filtered_defs.size()
	if _filtered_defs.is_empty():
		_items_list.add_child(
			MenuStyle.label("Cap objecte coincideix amb el filtre.", 15, MenuStyle.GOLD_DIM)
		)


func _make_item_button(def: ItemDef) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 40)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.icon = def.icon
	btn.add_theme_constant_override("icon_max_width", ITEM_ICON_SIZE)
	btn.text = "  %s   ·   %s" % [def.display_name, _category_name(def.category)]
	btn.tooltip_text = def.description
	MenuStyle.style_button(btn, 15)
	btn.pressed.connect(_on_give_item.bind(def))
	return btn


## Cerca tolerant a majúscules i accents pel nom, l'id i la descripció.
func _matches_query(def: ItemDef, query: String) -> bool:
	return (
		_normalize_text(def.display_name).contains(query)
		or _normalize_text(String(def.id)).contains(query)
		or _normalize_text(def.description).contains(query)
	)


func _normalize_text(text: String) -> String:
	var normalized := text.to_lower()
	for accented in ACCENT_MAP:
		normalized = normalized.replace(accented, str(ACCENT_MAP[accented]))
	return normalized


func _category_name(category: ItemDef.Category) -> String:
	match category:
		ItemDef.Category.WEAPON: return "arma"
		ItemDef.Category.ARMOR: return "armadura"
		ItemDef.Category.CONSUMABLE: return "consumible"
		ItemDef.Category.AMMO: return "munició"
		ItemDef.Category.JUNK: return "ferralla"
		_: return "varis"
