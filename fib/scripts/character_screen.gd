class_name CharacterScreen
extends Control
## Pantalla de personatge (modal art decó negre i daurat).
##
## S'obre amb la tecla **C** (la gestiona el HUD) i té dues pestanyes:
##   - **PERSONATGE** (la inicial): resum del personatge (nom, gènere, nivell,
##     PV i XP), els 11 atributs agrupats per perícia, combat i social amb un
##     botó **[+]** per assignar-hi punts, els **talents actius** (només els
##     apresos), i la relació amb les faccions de -100 a +100;
##   - **TALENTS**: la pestanya dedicada per triar talents nous, amb tots els
##     talents de `Talent.ALL` organitzats per l'habilitat a la qual pertanyen
##     (`TalentPanel`) i el botó APRENDRE.
##
## Es tanca amb C o Esc. Les relacions les guarda `GameState.relations`
## (`FactionRelations`) i les definicions són a `scripts/faction.gd`.

signal closed

const TalentPanelScript := preload("res://scripts/talent_panel.gd")

const TEXT_SOFT := Color(0.9, 0.85, 0.75)
const REL_NEGATIVE := Color(0.85, 0.35, 0.30)
const REL_POSITIVE := Color(0.45, 0.78, 0.52)
const REL_NEUTRAL := Color(0.55, 0.43, 0.16)

## Pestanyes de la pantalla: identificador i text del botó.
const TAB_CHARACTER := &"personatge"
const TAB_TALENTS := &"talents"
const TABS := [
	[TAB_CHARACTER, "PERSONATGE"],
	[TAB_TALENTS, "TALENTS"],
]

## Grups d'atributs amb el títol que es mostra a la columna esquerra.
const ATTRIBUTE_GROUPS := [
	["PERÍCIA", Attribute.SKILL_ATTRIBUTES],
	["COMBAT", Attribute.COMBAT_ATTRIBUTES],
	["SOCIAL", Attribute.SOCIAL_ATTRIBUTES],
]

var _title_label: Label
var _summary_label: Label
var _level_label: Label
var _protection_label: Label
var _xp_label: Label
var _xp_bar: ProgressBar
var _points_label: Label
var _talent_points_label: Label
var _tab_buttons: Dictionary = {}
var _tab_pages: Dictionary = {}
var _active_tab: StringName = TAB_CHARACTER
var _talents_panel
var _attr_values: Dictionary = {}
var _attr_buttons: Dictionary = {}
var _talent_buttons: Dictionary = {}
var _talent_name_labels: Dictionary = {}
var _talent_status_labels: Dictionary = {}
var _active_talent_rows: Dictionary = {}
var _active_talents_empty: Label
var _faction_labels: Dictionary = {}
var _faction_values: Dictionary = {}
var _faction_bars: Dictionary = {}
var _fill_negative: StyleBoxFlat
var _fill_neutral: StyleBoxFlat
var _fill_positive: StyleBoxFlat
var _preview: CharacterPreview
var _station_option: OptionButton
var _radio_station_option: OptionButton
var _emissora_option: OptionButton
var _station_selector: OptionButton
var _radio_station_ids: Array = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_fill_negative = _bar_fill(REL_NEGATIVE)
	_fill_neutral = _bar_fill(REL_NEUTRAL)
	_fill_positive = _bar_fill(REL_POSITIVE)
	_build_ui()
	GameState.points_changed.connect(_on_points_changed)
	GameState.talent_points_changed.connect(_on_talent_points_changed)
	GameState.talent_learned.connect(_on_talent_learned)
	GameState.attribute_changed.connect(_on_attribute_changed)
	GameState.level_up.connect(_on_level_up)
	GameState.xp_changed.connect(_on_xp_changed)
	GameState.health_changed.connect(_on_health_changed)
	GameState.faction_relation_changed.connect(_on_faction_relation_changed)
	GameState.equipment_changed.connect(_on_equipment_changed)
	var radio_node := get_node_or_null("/root/Radio")
	if radio_node != null and radio_node.has_signal("station_changed"):
		radio_node.station_changed.connect(_on_radio_station_changed)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_C or event.keycode == KEY_ESCAPE:
			close()
			get_viewport().set_input_as_handled()


## Obre la pantalla i n'actualitza l'estat. Sempre comença per la pestanya
## PERSONATGE, on es veuen els talents actius.
func open() -> void:
	visible = true
	set_tab(TAB_CHARACTER)
	_refresh()
	_sync_radio_station()
	get_viewport().gui_release_focus()


## Canvia de pestanya (PERSONATGE o TALENTS) i en marca el botó.
func set_tab(tab: StringName) -> void:
	if not _tab_pages.has(tab):
		tab = TAB_CHARACTER
	_active_tab = tab
	for page_id in _tab_pages.keys():
		(_tab_pages[page_id] as Control).visible = page_id == tab
	for tab_id in _tab_buttons.keys():
		var btn: Button = _tab_buttons[tab_id]
		MenuStyle.style_choice_button(btn, 16, tab_id == tab)
	if _title_label != null:
		_title_label.text = "TALENTS" if tab == TAB_TALENTS else "PERSONATGE"


## Tanca la pantalla i avisa el HUD perquè alliberi el ratolí i el mode modal.
func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


# --- Accions ------------------------------------------------------------------

## Assigna un punt a un atribut i refresca la pantalla. L'usa el botó [+].
func _on_allocate(attr: StringName) -> void:
	if GameState.allocate_point(attr):
		_refresh()


## Aprèn un talent i refresca la pantalla. L'usa el botó APRENDRE.
func _on_learn_talent(talent_id: StringName) -> void:
	if GameState.learn_talent(talent_id):
		_refresh()


# --- Actualització -----------------------------------------------------------

func _on_station_selected(index: int) -> void:
	_on_station_option_selected(index)


func _on_radio_station_selected(index: int) -> void:
	_on_station_option_selected(index)


func _on_emissora_selected(index: int) -> void:
	_on_station_option_selected(index)


func _on_station_option_selected(index: int) -> void:
	var radio_node := get_node_or_null("/root/Radio")
	if radio_node == null or _station_option == null:
		return
	if index < 0 or index >= _station_option.item_count:
		return
	var id_index := _station_option.get_item_id(index)
	if id_index < 0 or id_index >= _radio_station_ids.size():
		return
	radio_node.call("set_station", _radio_station_ids[id_index])


func _on_radio_station_changed(_id: Variant = null) -> void:
	_sync_radio_station()


func _sync_station() -> void:
	_sync_radio_station()


func _sync_emissora() -> void:
	_sync_radio_station()


func _sync_radio_station() -> void:
	var radio_node := get_node_or_null("/root/Radio")
	if radio_node == null or _station_option == null:
		return
	var current = radio_node.get("current_station")
	var target_index := -1
	for i in range(_radio_station_ids.size()):
		if _radio_station_ids[i] == current:
			target_index = i
			break
	if target_index < 0:
		return
	for i in range(_station_option.item_count):
		if _station_option.get_item_id(i) == target_index:
			_station_option.select(i)
			return


func _refresh() -> void:
	if GameState.stats == null or GameState.relations == null:
		return
	var stats: CharacterStats = GameState.stats
	var name := GameState.character_name
	if name.is_empty():
		name = GameState.DEFAULT_CHARACTER_NAME
	_summary_label.text = "%s · %s" % [name.to_upper(), GameState.gender_display().to_upper()]
	_level_label.text = "NIVELL %d   ·   PV %d / %d" % [
		stats.level,
		roundi(GameState.health.current_hp()),
		roundi(GameState.health.max_hp()),
	]
	_protection_label.text = "PROTECCIÓ  %s" % Armor.combined_protection_text(
		GameState.equipped_armor_defs()
	)
	var to_next := stats.xp_to_next_level()
	_xp_bar.max_value = maxi(1, to_next)
	_xp_bar.value = stats.xp
	_xp_label.text = "XP %d / %d" % [stats.xp, to_next]
	_points_label.text = "PUNTS DISPONIBLES: %d" % stats.unspent_points
	_points_label.add_theme_color_override("font_color", MenuStyle.GOLD if stats.unspent_points > 0 else MenuStyle.GOLD_DIM)
	_talent_points_label.text = "PUNTS DE TALENT: %d" % stats.talent_points
	_talent_points_label.add_theme_color_override("font_color", MenuStyle.GOLD if stats.talent_points > 0 else MenuStyle.GOLD_DIM)
	if _preview != null:
		_preview.refresh_from_state()

	for attr in Attribute.ALL:
		var value := GameState.get_attribute(attr)
		_attr_values[attr].text = str(value)
		var btn: Button = _attr_buttons[attr]
		btn.disabled = stats.unspent_points <= 0 or value >= Attribute.MAX_VALUE

	if _talents_panel != null:
		_talents_panel.call("refresh", stats)
	_refresh_active_talents()

	for faction in Faction.ALL:
		var relation := GameState.get_faction_relation(faction)
		var color := _relation_color(relation)
		var state_label: Label = _faction_labels[faction]
		state_label.text = Faction.relation_label(relation)
		state_label.add_theme_color_override("font_color", color)
		var value_label: Label = _faction_values[faction]
		value_label.text = _signed(relation)
		value_label.add_theme_color_override("font_color", color)
		var bar: ProgressBar = _faction_bars[faction]
		bar.value = relation - Faction.MIN_RELATION
		bar.add_theme_stylebox_override("fill", _fill_for(relation))


func _on_points_changed(_unspent: int) -> void:
	if visible:
		_refresh()


func _on_talent_points_changed(_points: int) -> void:
	if visible:
		_refresh()


func _on_talent_learned(_talent_id: StringName) -> void:
	if visible:
		_refresh()


func _on_attribute_changed(_attr: StringName, _new_value: int) -> void:
	if visible:
		_refresh()


func _on_level_up(_new_level: int, _points_gained: int) -> void:
	if visible:
		_refresh()


func _on_xp_changed(_xp: int, _to_next: int) -> void:
	if visible:
		_refresh()


func _on_health_changed(_current: float, _maximum: float) -> void:
	if visible:
		_refresh()


func _on_faction_relation_changed(_faction: StringName, _value: int) -> void:
	if visible:
		_refresh()


func _on_equipment_changed(_slot: StringName, _id: StringName) -> void:
	if visible:
		_refresh()


# --- Construcció de la interfície -------------------------------------------

func _build_ui() -> void:
	# Fons fosc a tota la pantalla (atrapa el clic per darrere).
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(1040, 0)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", MenuStyle.panel_style())
	center.add_child(panel)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	panel.add_child(root)

	# Capçalera: títol de la pestanya activa, punts de talent i tancament.
	var header := HBoxContainer.new()
	root.add_child(header)
	_title_label = MenuStyle.label("PERSONATGE", 26, MenuStyle.GOLD)
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title_label)
	_talent_points_label = MenuStyle.label("", 14, MenuStyle.GOLD)
	_talent_points_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	header.add_child(_talent_points_label)
	header.add_child(MenuStyle.label("   [C] tancar", 13, MenuStyle.GOLD_DIM))

	root.add_child(_separator())

	# Pestanyes: PERSONATGE (resum i talents actius) i TALENTS (tria de nous).
	var tabs := HBoxContainer.new()
	tabs.name = "Pestanyes"
	tabs.add_theme_constant_override("separation", 8)
	root.add_child(tabs)
	for spec in TABS:
		var tab_id := StringName(spec[0])
		var tab_btn := Button.new()
		tab_btn.name = "Pestanya_" + String(tab_id)
		tab_btn.text = String(spec[1])
		tab_btn.custom_minimum_size = Vector2(190, 36)
		tab_btn.pressed.connect(set_tab.bind(tab_id))
		tabs.add_child(tab_btn)
		_tab_buttons[tab_id] = tab_btn

	root.add_child(_separator())

	_tab_pages[TAB_CHARACTER] = _build_character_page()
	_tab_pages[TAB_TALENTS] = _build_talents_page()
	root.add_child(_tab_pages[TAB_CHARACTER])
	root.add_child(_tab_pages[TAB_TALENTS])
	set_tab(TAB_CHARACTER)


func _build_character_page() -> VBoxContainer:
	var page := VBoxContainer.new()
	page.name = "PaginaPersonatge"
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 10)

	# Resum: nom, gènere, nivell, PV i XP.
	var summary := HBoxContainer.new()
	summary.add_theme_constant_override("separation", 18)
	page.add_child(summary)
	var identity := VBoxContainer.new()
	identity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity.add_theme_constant_override("separation", 2)
	summary.add_child(identity)
	_summary_label = MenuStyle.label("", 20, MenuStyle.GOLD)
	identity.add_child(_summary_label)
	_level_label = MenuStyle.label("NIVELL 1", 15, MenuStyle.GOLD_DIM)
	identity.add_child(_level_label)
	_protection_label = MenuStyle.label("PROTECCIÓ: cap", 13, MenuStyle.GOLD_DIM)
	identity.add_child(_protection_label)
	var xp_box := VBoxContainer.new()
	xp_box.custom_minimum_size = Vector2(260, 0)
	xp_box.add_theme_constant_override("separation", 2)
	summary.add_child(xp_box)
	_xp_label = MenuStyle.label("XP 0 / 100", 13, MenuStyle.GOLD_DIM)
	_xp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	xp_box.add_child(_xp_label)
	_xp_bar = _make_bar(260, 10)
	xp_box.add_child(_xp_bar)
	# Previsualització 3D del personatge modular amb la roba equipada.
	_preview = CharacterPreview.new()
	_preview.name = "CharacterPreview"
	_preview.tooltip_text = "Aparença del personatge (roba de dalt i de baix equipada)"
	summary.add_child(_preview)

	page.add_child(_separator())

	# Cos: atributs a l'esquerra, faccions a la dreta.
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 24)
	page.add_child(body)
	body.add_child(_build_attributes_column())
	body.add_child(_vseparator())
	body.add_child(_build_factions_column())

	page.add_child(_separator())
	# Ràdio: tria d'emissora (Senyal Extranya, Anys Daurats, ...).
	var radio_row := HBoxContainer.new()
	radio_row.name = "FilaRadio"
	radio_row.add_theme_constant_override("separation", 10)
	page.add_child(radio_row)
	var radio_label := MenuStyle.label("RÀDIO", 16, MenuStyle.GOLD)
	radio_row.add_child(radio_label)
	_station_option = OptionButton.new()
	_station_option.name = "EmissoraRadio"
	_station_option.custom_minimum_size = Vector2(220, 0)
	_station_option.add_theme_font_size_override("font_size", 15)
	MenuStyle.style_button(_station_option, 15)
	radio_row.add_child(_station_option)
	_radio_station_option = _station_option
	_emissora_option = _station_option
	_station_selector = _station_option
	var radio_node := get_node_or_null("/root/Radio")
	_radio_station_ids = []
	if radio_node != null:
		for id in radio_node.call("station_ids"):
			_radio_station_ids.append(id)
			_station_option.add_item(String(radio_node.call("station_name", id)), _radio_station_ids.size() - 1)
	if radio_node != null:
		_station_option.item_selected.connect(_on_station_option_selected)
	page.add_child(_separator())
	page.add_child(_build_active_talents_section())
	page.add_child(_separator())
	page.add_child(MenuStyle.label("[Esc] sortir de la pantalla del personatge", 12, MenuStyle.GOLD_DIM))
	return page


func _build_talents_page() -> VBoxContainer:
	var page := VBoxContainer.new()
	page.name = "PaginaTalents"
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 10)

	_talents_panel = TalentPanelScript.new()
	_talents_panel.name = "PanellTalents"
	_talents_panel.learn_requested.connect(_on_learn_talent)
	page.add_child(_talents_panel)
	# Aliasos perquè la resta de la pantalla i les proves hi accedeixin igual.
	_talent_buttons = _talents_panel.talent_buttons
	_talent_name_labels = _talents_panel.talent_name_labels
	_talent_status_labels = _talents_panel.talent_status_labels

	page.add_child(_separator())
	page.add_child(MenuStyle.label("[Esc] sortir de la pantalla del personatge", 12, MenuStyle.GOLD_DIM))
	return page


func _build_attributes_column() -> VBoxContainer:
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(530, 0)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 3)

	var head := HBoxContainer.new()
	col.add_child(head)
	var title := MenuStyle.label("ATRIBUTS", 20, MenuStyle.GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	_points_label = MenuStyle.label("", 14, MenuStyle.GOLD)
	_points_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	head.add_child(_points_label)

	# Dues subcolumnes perquè les 11 files no facin la finestra massa alta:
	# a l'esquerra perícia i social, a la dreta combat.
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 14)
	col.add_child(columns)
	columns.add_child(_attribute_group_column([ATTRIBUTE_GROUPS[0], ATTRIBUTE_GROUPS[2]]))
	columns.add_child(_attribute_group_column([ATTRIBUTE_GROUPS[1]]))

	col.add_child(_spacer(6))
	var hint := MenuStyle.label("Fes clic a [+] per assignar un punt. Els punts s'obtenen pujant de nivell.", 11, MenuStyle.GOLD_DIM)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(hint)
	return col


## Columna d'un o més grups d'atributs (títol + files amb el botó [+]).
func _attribute_group_column(groups: Array) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 2)
	for group in groups:
		col.add_child(MenuStyle.label(String(group[0]), 12, MenuStyle.GOLD_DIM))
		for attr in group[1] as Array:
			col.add_child(_attribute_row(attr as StringName))
		col.add_child(_spacer(6))
	return col


func _attribute_row(attr: StringName) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)

	var name_label := MenuStyle.label(Attribute.display_name(attr), 15, TEXT_SOFT)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.tooltip_text = Attribute.description(attr)
	row.add_child(name_label)

	var value_label := MenuStyle.label("0", 16, MenuStyle.GOLD)
	value_label.custom_minimum_size = Vector2(32, 0)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value_label)
	_attr_values[attr] = value_label

	var plus := Button.new()
	plus.text = "+"
	plus.custom_minimum_size = Vector2(32, 24)
	plus.tooltip_text = "+1 punt a %s\n%s" % [Attribute.display_name(attr), Attribute.description(attr)]
	_style_plus_button(plus)
	plus.pressed.connect(_on_allocate.bind(attr))
	row.add_child(plus)
	_attr_buttons[attr] = plus
	return row


# --- Talents actius (pestanya PERSONATGE) ------------------------------------

func _build_active_talents_section() -> VBoxContainer:
	var section := VBoxContainer.new()
	section.name = "TalentsActius"
	section.add_theme_constant_override("separation", 4)

	var title := MenuStyle.label("TALENTS ACTIUS", 20, MenuStyle.GOLD)
	section.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.name = "LlistaTalentsActius"
	scroll.custom_minimum_size = Vector2(0, 78)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	section.add_child(scroll)

	var list := VBoxContainer.new()
	list.name = "FilaTalentsActius"
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 4)
	scroll.add_child(list)

	_active_talents_empty = MenuStyle.label(
		"Cap talent actiu. Obre la pestanya TALENTS per triar-ne un.",
		12,
		MenuStyle.GOLD_DIM
	)
	_active_talents_empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(_active_talents_empty)
	for talent_id in Talent.ALL:
		list.add_child(_active_talent_row(talent_id))

	var hint := MenuStyle.label(
		"Per aprendre talents nous, passa a la pestanya TALENTS.",
		11,
		MenuStyle.GOLD_DIM
	)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	section.add_child(hint)
	return section


func _active_talent_row(talent_id: StringName) -> VBoxContainer:
	var row := VBoxContainer.new()
	row.name = "Actiu_" + String(talent_id)
	row.add_theme_constant_override("separation", 0)
	row.tooltip_text = TalentPanelScript.talent_tooltip(talent_id)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	var name_label := MenuStyle.label(Talent.display_name(talent_id), 14, MenuStyle.GOLD)
	top.add_child(name_label)
	var ability_label := MenuStyle.label(
		"· %s" % Attribute.display_name(Talent.ability_of(talent_id)),
		11,
		MenuStyle.GOLD_DIM
	)
	top.add_child(ability_label)
	row.add_child(top)

	var desc_label := MenuStyle.label(Talent.description(talent_id), 11, TEXT_SOFT)
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(desc_label)

	row.visible = false
	_active_talent_rows[talent_id] = row
	return row


func _refresh_active_talents() -> void:
	var any_active := false
	for talent_id in Talent.ALL:
		var learned := GameState.has_talent(talent_id)
		if _active_talent_rows.has(talent_id):
			(_active_talent_rows[talent_id] as Control).visible = learned
		if learned:
			any_active = true
	if _active_talents_empty != null:
		_active_talents_empty.visible = not any_active


func _build_factions_column() -> VBoxContainer:
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(350, 0)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 2)
	col.add_child(MenuStyle.label("FACCIONS", 20, MenuStyle.GOLD))

	col.add_child(_spacer(4))
	col.add_child(MenuStyle.label("PRINCIPALS", 12, MenuStyle.GOLD_DIM))
	for faction in Faction.MAIN:
		col.add_child(_faction_row(faction))

	col.add_child(_spacer(8))
	col.add_child(MenuStyle.label("SECUNDÀRIES", 12, MenuStyle.GOLD_DIM))
	for faction in Faction.SECONDARY:
		col.add_child(_faction_row(faction))

	col.add_child(_spacer(8))
	var legend := MenuStyle.label("−100 · ENEMIC      0 · NEUTRAL      +100 · ALIAT", 11, MenuStyle.GOLD_DIM)
	legend.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(legend)
	return col


func _faction_row(faction: StringName) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 1)
	box.tooltip_text = Faction.description(faction)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	var name_label := MenuStyle.label(Faction.display_name(faction), 14, TEXT_SOFT)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.tooltip_text = Faction.description(faction)
	top.add_child(name_label)

	var state_label := MenuStyle.label("", 11, REL_NEUTRAL)
	state_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	state_label.custom_minimum_size = Vector2(100, 0)
	top.add_child(state_label)
	_faction_labels[faction] = state_label

	var value_label := MenuStyle.label("0", 14, MenuStyle.GOLD)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.custom_minimum_size = Vector2(36, 0)
	top.add_child(value_label)
	_faction_values[faction] = value_label
	box.add_child(top)

	var bar := _make_bar(0, 5)
	bar.max_value = Faction.MAX_RELATION - Faction.MIN_RELATION
	box.add_child(bar)
	_faction_bars[faction] = bar
	return box


# --- Utilitats ----------------------------------------------------------------

func _make_bar(width: int, height: int) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(width, height)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.show_percentage = false
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.02, 0.02, 0.02, 0.85)
	bg.border_color = MenuStyle.GOLD_DIM.darkened(0.35)
	bg.set_border_width_all(1)
	bg.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", _bar_fill(MenuStyle.GOLD))
	return bar


func _bar_fill(color: Color) -> StyleBoxFlat:
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	fill.border_color = color
	fill.set_corner_radius_all(2)
	return fill


func _fill_for(relation: int) -> StyleBoxFlat:
	if relation > 0:
		return _fill_positive
	if relation < 0:
		return _fill_negative
	return _fill_neutral


func _relation_color(relation: int) -> Color:
	if relation > 0:
		return REL_POSITIVE
	if relation < 0:
		return REL_NEGATIVE
	return REL_NEUTRAL


func _signed(value: int) -> String:
	return ("+%d" % value) if value > 0 else str(value)


func _style_plus_button(btn: Button) -> void:
	MenuStyle.style_compact_button(btn, 18)


func _separator() -> Control:
	var sep := HSeparator.new()
	sep.modulate = MenuStyle.GOLD_DIM
	return sep


func _vseparator() -> Control:
	var sep := VSeparator.new()
	sep.modulate = MenuStyle.GOLD_DIM
	return sep


func _spacer(height: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, height)
	return c
