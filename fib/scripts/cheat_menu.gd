class_name CheatMenu
extends Control
## Menú de trampes de desenvolupament (art decó negre i daurat).
##
## S'obre amb **F1** des del HUD i deixa el joc en mode modal, igual que
## l'inventari: el jugador no es mou i el ratolí queda lliure. Permet activar
## invencibilitat, super velocitat, invisibilitat i no clip (volar i travessar
## parets), agafar tot el botí de la zona actual, curar-se, guanyar XP i
## Vaines, superar tots els speech checks, construir sense gastar materials,
## avançar el rellotge de `DayNight`, viatjar de franc a qualsevol lloc
## (`cheat_travel.gd`) i obtenir qualsevol objecte de `ItemDB`
## ignorant el límit de pes, amb cercador i filtre per categories.
##
## Les trampes són estat persistent de `GameState` (es reinicien en crear un
## personatge nou) i cada sistema les consulta des d'allà: `player.gd` per a la
## velocitat i el no clip, `enemy.gd` i `npc.gd` per a la invisibilitat i
## `GameState` per a la invencibilitat. També obre el visor de diàlegs en mode
## debug (`dialogue_debug_screen.gd`), que llegeix els JSON sense tocar la
## lògica dels diàlegs.

signal closed

const DialogueDebugScreenScript := preload("res://scripts/dialogue_debug_screen.gd")

const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
const TEXT_SOFT := Color(0.9, 0.85, 0.75)

const PANEL_SIZE := Vector2(980, 640)
const LEFT_COLUMN_WIDTH := 300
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

const XP_SMALL := 100
const XP_BIG := 1000
const VAINES_SMALL := 100
const VAINES_BIG := 1000
const VAINES_HUGE := 10000

## Salts de temps predefinits (en hores del joc) del panell de rellotge.
const TIME_JUMP_HALF_HOUR := 0.5
const TIME_JUMP_HOUR := 1.0
const TIME_JUMP_HALF_DAY := 12.0
const TIME_JUMP_DAY := 24.0
## Salt personalitzat: de 0 a 720 hores més 0–59 minuts.
const TIME_CUSTOM_MIN := 0.0
const TIME_CUSTOM_MAX := 720.0
const TIME_CUSTOM_STEP := 1.0
const TIME_CUSTOM_DEFAULT := 6.0
const TIME_CUSTOM_MINUTES_MAX := 59

var _invincible: CheckButton
var _super_speed: CheckButton
var _invisible: CheckButton
var _noclip: CheckButton
var _speech_checks: CheckButton
var _free_build: CheckButton
var _travel: CheatTravel
var _quantity: SpinBox
var _time_hours: SpinBox
var _time_minutes: SpinBox
var _search: LineEdit
var _category_filter: OptionButton
var _items_list: VBoxContainer
var _items_count: Label
## Objectes que passen el filtre actual; Enter dona el primer.
var _filtered_defs: Array[ItemDef] = []
var _status: Label
var _dialogue_debug = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	# Ha de continuar responent encara que una altra pantalla congeli l'arbre.
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build_ui()
	visibility_changed.connect(_on_visibility_changed)


func _on_visibility_changed() -> void:
	if not visible and _dialogue_debug != null and _dialogue_debug.visible:
		_dialogue_debug.close_debug()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE and _dialogue_debug != null and _dialogue_debug.visible:
			_dialogue_debug.close_debug()
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_ESCAPE or event.keycode == KEY_F1:
			_close()
			get_viewport().set_input_as_handled()


## Obre el menú i sincronitza els interruptors amb l'estat de `GameState`.
func open() -> void:
	visible = true
	_sync_from_state()
	_set_status("")
	get_viewport().gui_release_focus()


func _close() -> void:
	if _dialogue_debug != null and _dialogue_debug.visible:
		_dialogue_debug.close_debug()
	visible = false
	closed.emit()


## Obre el visor de diàlegs debug (llegeix els JSON directament, sense passar
## pel DialogueManager ni modificar l'estat de la partida).
func _on_open_dialogue_debug() -> void:
	if _dialogue_debug == null:
		_dialogue_debug = DialogueDebugScreenScript.new()
		_dialogue_debug.name = "DialegsDebug"
		add_child(_dialogue_debug)
	_dialogue_debug.open()


# --- Accions ------------------------------------------------------------------

func _on_toggle_invincible(on: bool) -> void:
	GameState.cheat_invincible = on
	_set_status("Invencibilitat " + ("ACTIVADA" if on else "desactivada"))


func _on_toggle_super_speed(on: bool) -> void:
	GameState.cheat_super_speed = on
	_set_status("Super velocitat " + ("ACTIVADA" if on else "desactivada"))


func _on_toggle_invisible(on: bool) -> void:
	GameState.cheat_invisible = on
	_set_status("Invisibilitat " + ("ACTIVADA" if on else "desactivada"))


func _on_toggle_noclip(on: bool) -> void:
	GameState.cheat_noclip = on
	_set_status("No clip " + ("ACTIVAT" if on else "desactivat"))


## Agafa tot el botí dels contenidors i cadàvers de l'escena on és el jugador,
## ignorant el pes (com la resta de trampes). Els contenidors nous es tiren
## primer perquè també donin el seu botí aleatori.
func _on_take_zone_loot() -> void:
	var sources := _collect_zone_loot_sources()
	if sources.is_empty():
		_set_status("No hi ha cap contenidor ni cadàver en aquesta zona")
		return
	for source in sources:
		if source.has_method("prepare_for_loot"):
			source.call("prepare_for_loot")
	var before := _loot_unit_count(sources)
	var moved: int = LootTransfer.take_all(sources, true)
	var left := _loot_unit_count(sources)
	if moved > 0 and left == 0:
		_set_status("Botí de la zona: +%d unitats de %d fonts" % [moved, sources.size()])
	elif moved > 0:
		_set_status("Botí de la zona: +%d unitats · queden %d" % [moved, left])
	elif before == 0:
		_set_status("Botí de la zona: %d fonts sense res" % sources.size())
	else:
		_set_status("No s'ha pogut agafar el botí de la zona")


## Contenidors i cadàvers de l'escena actual (la zona on és el jugador).
func _collect_zone_loot_sources() -> Array:
	var root := _zone_root()
	var tree := get_tree()
	if root == null or tree == null or not is_instance_valid(root):
		return []
	var out: Array = []
	for node in tree.get_nodes_in_group("loot_sources"):
		if not (node is LootContainer):
			continue
		var loot := node as LootContainer
		if loot.is_queued_for_deletion() or not loot.can_loot():
			continue
		if root != loot and not root.is_ancestor_of(loot):
			continue
		out.append(loot)
	return out


## Node arrel de la zona del jugador (normalment `current_scene`).
func _zone_root() -> Node:
	var tree := get_tree()
	if tree == null:
		return null
	var player := tree.get_first_node_in_group("player")
	if player != null:
		var node: Node = player
		while node.get_parent() != null and node.get_parent() != tree.root:
			node = node.get_parent()
		return node
	if tree.current_scene != null and is_instance_valid(tree.current_scene):
		return tree.current_scene
	return tree.root


func _loot_unit_count(sources: Array) -> int:
	var total := 0
	for source in sources:
		if source == null or not is_instance_valid(source):
			continue
		var raw = source.call("loot_entries")
		if raw is Array:
			for entry in raw:
				if entry is Dictionary:
					total += int((entry as Dictionary).get("count", 0))
	return total


func _on_toggle_speech_checks(on: bool) -> void:
	GameState.cheat_pass_speech_checks = on
	_set_status("Speech checks sempre superats " + ("ACTIVAT" if on else "desactivat"))


func _on_toggle_free_build(on: bool) -> void:
	GameState.cheat_free_build = on
	_set_status("Construcció gratuïta " + ("ACTIVADA" if on else "desactivada"))


func _on_full_heal() -> void:
	var healed := GameState.cheat_full_heal()
	if healed <= 0.0:
		_set_status("Ja tenies la salut al màxim")
	else:
		_set_status("+%d PV (salut al màxim)" % roundi(healed))


func _on_gain_xp(amount: int) -> void:
	var levels := GameState.gain_xp(amount)
	var extra := ("  ·  +%d nivells" % levels) if levels > 0 else ""
	_set_status("+%d XP%s" % [amount, extra])


func _on_gain_vaines(amount: int) -> void:
	GameState.add_vaines(amount)
	_set_status("+%d Vaines" % amount)


func _on_advance_time(hours: float) -> void:
	var clock := get_node_or_null("/root/DayNight")
	if clock == null or not clock.has_method("advance_hours"):
		_set_status("El rellotge del món no està disponible")
		return
	clock.advance_hours(hours)
	_set_status("Temps avançat %s  ·  %s" % [_format_duration(hours), clock.clock_text()])


func _on_advance_custom_time() -> void:
	var hours := float(_time_hours.value) + float(_time_minutes.value) / 60.0
	if hours <= 0.0:
		_set_status("Indica quantes hores o minuts vols avançar")
		return
	_on_advance_time(hours)


func _format_duration(hours: float) -> String:
	if hours < 1.0:
		return "%d min" % roundi(hours * 60.0)
	if absf(hours - 1.0) < 0.01:
		return "1 hora"
	if absf(hours - roundf(hours)) < 0.01:
		return "%d hores" % roundi(hours)
	return "%.1f hores" % hours


func _on_give_item(def: ItemDef) -> void:
	var count := int(_quantity.value)
	if GameState.force_add_item(def, count):
		_set_status("+%d × %s" % [count, def.display_name])
	else:
		_set_status("No s'ha pogut afegir %s" % def.display_name)


func _on_item_search_changed(_text: String) -> void:
	_rebuild_item_buttons()


func _on_item_category_selected(_index: int) -> void:
	_rebuild_item_buttons()


## Enter al cercador: dona el primer objecte que coincideix amb el filtre.
func _on_item_search_submitted(text: String) -> void:
	if text.strip_edges().is_empty() or _filtered_defs.is_empty():
		return
	_on_give_item(_filtered_defs[0])


func _on_reset_cheats() -> void:
	GameState.cheat_invincible = false
	GameState.cheat_super_speed = false
	GameState.cheat_invisible = false
	GameState.cheat_noclip = false
	GameState.cheat_pass_speech_checks = false
	GameState.cheat_free_build = false
	GameState.cheat_free_travel = false
	_sync_from_state()
	_set_status("Totes les trampes desactivades")


func _sync_from_state() -> void:
	if _invincible != null:
		_invincible.set_pressed_no_signal(GameState.cheat_invincible)
	if _super_speed != null:
		_super_speed.set_pressed_no_signal(GameState.cheat_super_speed)
	if _invisible != null:
		_invisible.set_pressed_no_signal(GameState.cheat_invisible)
	if _noclip != null:
		_noclip.set_pressed_no_signal(GameState.cheat_noclip)
	if _speech_checks != null:
		_speech_checks.set_pressed_no_signal(GameState.cheat_pass_speech_checks)
	if _free_build != null:
		_free_build.set_pressed_no_signal(GameState.cheat_free_build)
	if _travel != null:
		_travel.sync()


func _set_status(text: String) -> void:
	if _status != null:
		_status.text = text


# --- Construcció de la interfície -------------------------------------------

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.name = "Backdrop"
	bg.color = Color(0.0, 0.0, 0.0, 0.72)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = PANEL_SIZE
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", MenuStyle.panel_style())
	center.add_child(panel)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	panel.add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)
	var title := MenuStyle.label("TRAMPES", 28, GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	header.add_child(MenuStyle.label("[F1] tancar", 13, GOLD_DIM))

	root.add_child(MenuStyle.separator())

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 18)
	root.add_child(body)

	body.add_child(_build_state_column())
	body.add_child(MenuStyle.vseparator())
	body.add_child(_build_items_column())

	root.add_child(MenuStyle.separator())
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	root.add_child(footer)
	_status = MenuStyle.label("", 15, TEXT_SOFT)
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(_status)
	var close := Button.new()
	close.text = "TORNAR AL JOC"
	MenuStyle.style_button(close, 16)
	close.pressed.connect(_close)
	footer.add_child(close)


func _build_state_column() -> VBoxContainer:
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(LEFT_COLUMN_WIDTH, 0)
	col.add_theme_constant_override("separation", 8)

	col.add_child(MenuStyle.label("ESTAT DEL JUGADOR", 17, GOLD))
	_invincible = _add_check(
		col, "Invencible (cap mal)", _on_toggle_invincible
	)
	_super_speed = _add_check(
		col, "Super velocitat (24 m/s)", _on_toggle_super_speed
	)
	_invisible = _add_check(
		col, "Invisible per a enemics i NPCs", _on_toggle_invisible
	)
	_noclip = _add_check(
		col, "No clip (volar i travessar parets)", _on_toggle_noclip
	)
	_speech_checks = _add_check(
		col, "Superar tots els speech checks", _on_toggle_speech_checks
	)
	_free_build = _add_check(
		col, "Construcció gratuïta", _on_toggle_free_build
	)

	col.add_child(MenuStyle.spacer(4))
	col.add_child(MenuStyle.label("PROGRÉS", 17, GOLD))
	_add_action(col, "AGAFAR TOT EL BOTÍ DE LA ZONA", _on_take_zone_loot)
	_add_action(col, "CURAR AL MÀXIM", _on_full_heal)
	_add_action(col, "+%d XP" % XP_SMALL, _on_gain_xp.bind(XP_SMALL))
	_add_action(col, "+%d XP" % XP_BIG, _on_gain_xp.bind(XP_BIG))
	_add_action(col, "+%d VAINES" % VAINES_SMALL, _on_gain_vaines.bind(VAINES_SMALL))
	_add_action(col, "+%d VAINES" % VAINES_BIG, _on_gain_vaines.bind(VAINES_BIG))
	_add_action(col, "+%d VAINES" % VAINES_HUGE, _on_gain_vaines.bind(VAINES_HUGE))

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(spacer)
	_add_action(col, "DESACTIVAR TOTES LES TRAMPES", _on_reset_cheats)
	return col


func _build_items_column() -> VBoxContainer:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 8)

	col.add_child(_build_time_section())
	col.add_child(MenuStyle.separator())

	_travel = CheatTravel.new()
	_travel.said.connect(_set_status)
	_travel.leaving.connect(_close)
	col.add_child(_travel)
	col.add_child(MenuStyle.separator())

	_add_action(col, "DIÀLEGS (DEBUG) · VEURE TOTS ELS NODES D'UN NPC", _on_open_dialogue_debug)
	col.add_child(MenuStyle.separator())

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	var title := MenuStyle.label("OBJECTES DEL JOC", 17, GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	_items_count = MenuStyle.label("", 13, GOLD_DIM)
	head.add_child(_items_count)
	head.add_child(MenuStyle.label("Quantitat", 14, GOLD_DIM))
	_quantity = SpinBox.new()
	_quantity.min_value = 1
	_quantity.max_value = 999
	_quantity.step = 1
	_quantity.value = 1
	_quantity.custom_minimum_size = Vector2(96, 0)
	head.add_child(_quantity)
	col.add_child(head)

	var filters := HBoxContainer.new()
	filters.add_theme_constant_override("separation", 8)
	_search = LineEdit.new()
	_search.placeholder_text = "Cercar objecte (nom, id o descripció)…"
	_search.clear_button_enabled = true
	_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search.custom_minimum_size = Vector2(0, 36)
	_search.tooltip_text = "Filtra la llista a l'instant. Enter per obtenir el primer resultat."
	_search.add_theme_font_size_override("font_size", 15)
	_search.add_theme_color_override("font_color", TEXT_SOFT)
	_search.add_theme_color_override("font_placeholder_color", GOLD_DIM)
	_search.add_theme_color_override("caret_color", GOLD)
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
	col.add_child(filters)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)

	_items_list = VBoxContainer.new()
	_items_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_items_list.add_theme_constant_override("separation", 4)
	scroll.add_child(_items_list)
	_rebuild_item_buttons()
	return col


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
			MenuStyle.label("Cap objecte coincideix amb el filtre.", 15, GOLD_DIM)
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


func _build_time_section() -> VBoxContainer:
	var section := VBoxContainer.new()
	section.add_theme_constant_override("separation", 6)

	section.add_child(MenuStyle.label("TEMPS DEL MÓN", 17, GOLD))

	var jumps := HBoxContainer.new()
	jumps.add_theme_constant_override("separation", 6)
	_add_action(jumps, "+30 MIN", _on_advance_time.bind(TIME_JUMP_HALF_HOUR))
	_add_action(jumps, "+1 HORA", _on_advance_time.bind(TIME_JUMP_HOUR))
	_add_action(jumps, "+12 HORES", _on_advance_time.bind(TIME_JUMP_HALF_DAY))
	_add_action(jumps, "+24 HORES", _on_advance_time.bind(TIME_JUMP_DAY))
	section.add_child(jumps)

	var custom := HBoxContainer.new()
	custom.add_theme_constant_override("separation", 8)
	custom.add_child(MenuStyle.label("Hores:", 15, GOLD_DIM))
	_time_hours = SpinBox.new()
	_time_hours.min_value = TIME_CUSTOM_MIN
	_time_hours.max_value = TIME_CUSTOM_MAX
	_time_hours.step = TIME_CUSTOM_STEP
	_time_hours.value = TIME_CUSTOM_DEFAULT
	_time_hours.custom_minimum_size = Vector2(90, 0)
	custom.add_child(_time_hours)
	custom.add_child(MenuStyle.label("Minuts:", 15, GOLD_DIM))
	_time_minutes = SpinBox.new()
	_time_minutes.min_value = 0
	_time_minutes.max_value = TIME_CUSTOM_MINUTES_MAX
	_time_minutes.step = 1
	_time_minutes.value = 0
	_time_minutes.custom_minimum_size = Vector2(76, 0)
	custom.add_child(_time_minutes)
	var go := _add_action(custom, "AVANÇAR", _on_advance_custom_time)
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	section.add_child(custom)

	return section


func _add_check(parent: Control, text: String, callback: Callable) -> CheckButton:
	var check := CheckButton.new()
	check.text = text
	check.add_theme_font_size_override("font_size", 16)
	check.add_theme_color_override("font_color", TEXT_SOFT)
	check.add_theme_color_override("font_hover_color", GOLD)
	check.toggled.connect(callback)
	parent.add_child(check)
	return check


func _add_action(parent: Control, text: String, callback: Callable) -> Button:
	var btn := Button.new()
	btn.text = text
	MenuStyle.style_button(btn, 15)
	btn.pressed.connect(callback)
	parent.add_child(btn)
	return btn


func _category_name(category: ItemDef.Category) -> String:
	match category:
		ItemDef.Category.WEAPON: return "arma"
		ItemDef.Category.ARMOR: return "armadura"
		ItemDef.Category.CONSUMABLE: return "consumible"
		ItemDef.Category.AMMO: return "munició"
		ItemDef.Category.JUNK: return "ferralla"
		_: return "varis"
