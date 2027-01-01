extends HBoxContainer
## Barra de les nou ranures ràpides del HUD (1-9). Cada casella ensenya el
## número i la icona de l'objecte assignat; es ressalta la ranura de l'arma
## equipada i s'apaguen els objectes dels quals ja no en queda cap exemplar.

const SLOT_SIZE := Vector2(38, 36)
const ICON_SIZE := 26.0
const SEPARATION := 4

var _slots: Array[Dictionary] = []
var _style_empty: StyleBoxFlat
var _style_filled: StyleBoxFlat
var _style_active: StyleBoxFlat


func _init() -> void:
	name = "RanuresRapides"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", SEPARATION)
	_style_empty = MenuStyle.box(
		Color(0.02, 0.02, 0.02, 0.55), Color(MenuStyle.GOLD_DIM, 0.35), 1, 4, Vector2.ZERO)
	_style_filled = MenuStyle.box(
		Color(0.08, 0.07, 0.055, 0.82), Color(MenuStyle.GOLD_DIM, 0.85), 1, 4, Vector2.ZERO)
	_style_active = MenuStyle.box(
		Color(0.20, 0.16, 0.07, 0.92), MenuStyle.GOLD, 1, 4, Vector2.ZERO)
	for i in range(GameState.HOTBAR_SLOTS):
		var panel := Panel.new()
		panel.custom_minimum_size = SLOT_SIZE
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(panel)
		var icon := MenuStyle.icon_rect(null, ICON_SIZE)
		icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		icon.offset_left = 6.0
		icon.offset_top = 5.0
		icon.offset_right = -5.0
		icon.offset_bottom = -4.0
		panel.add_child(icon)
		var number := MenuStyle.label(str(i + 1), 10, MenuStyle.GOLD_DIM)
		number.add_theme_constant_override("outline_size", 2)
		number.mouse_filter = Control.MOUSE_FILTER_IGNORE
		number.set_anchors_preset(Control.PRESET_TOP_LEFT)
		number.offset_left = 4.0
		number.offset_top = 0.0
		panel.add_child(number)
		_slots.append({"panel": panel, "icon": icon, "number": number})


func _ready() -> void:
	refresh()


## Actualitza les nou caselles a partir de l'estat de `GameState`.
func refresh() -> void:
	for i in range(_slots.size()):
		var slot := i + 1
		var info: Dictionary = _slots[i]
		var panel := info.get("panel", null) as Panel
		var icon := info.get("icon", null) as TextureRect
		var number := info.get("number", null) as Label
		if panel == null or icon == null or number == null:
			continue
		var entry := GameState.hotbar_entry(slot)
		var def := GameState.hotbar_def(slot)
		var assigned := not entry.is_empty() and def != null
		var available := assigned and GameState.hotbar_available(slot)
		var active := assigned and _is_active_weapon(entry, def)
		icon.texture = def.icon if assigned else null
		icon.visible = assigned
		icon.modulate = Color(1, 1, 1, 1.0 if available else 0.3)
		number.add_theme_color_override(
			"font_color", MenuStyle.GOLD if active else (
				MenuStyle.TEXT_MUTED if assigned else Color(MenuStyle.GOLD_DIM, 0.55)))
		panel.add_theme_stylebox_override(
			"panel", _style_active if active else (_style_filled if assigned else _style_empty))


func _is_active_weapon(entry: Dictionary, def: ItemDef) -> bool:
	if def == null or not def.is_weapon():
		return false
	if GameState.equipped_id(GameState.SLOT_WEAPON) != def.id:
		return false
	var entry_uid := int(entry.get("uid", 0))
	if entry_uid <= 0 or not def.is_durable():
		return true
	var equipped_uid := GameState.equipped_weapon_uid()
	if equipped_uid == entry_uid:
		return true
	# Si l'exemplar assignat ja no és a l'inventari, la ranura cau a una altra
	# pila del mateix id: qualsevol arma equipada d'aquest id és la seva.
	return equipped_uid > 0 and GameState.inventory.index_of_uid(entry_uid) < 0
