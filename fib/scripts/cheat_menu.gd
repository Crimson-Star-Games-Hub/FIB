class_name CheatMenu
extends Control
## Menú de trampes de desenvolupament (art decó negre i daurat).
##
## S'obre amb **F1** des del HUD i deixa el joc en mode modal, igual que l'inventari. Va per pestanyes:
## **Esdeveniments** (`cheats/cheat_events.gd`, moments importants de la història), **Jugador** (interruptors i
## progrés, aquí mateix), **Llocs i temps** (`cheat_travel.gd` i `cheats/cheat_clock.gd`) i **Objectes**
## (`cheats/cheat_items.gd`). El botó de diàlegs obre el visor de `dialogue_debug_screen.gd`, que llegeix els JSON
## sense tocar la partida. Una trampa nova va a la pestanya que li toca, no a una de més.
##
## Les trampes són estat de `GameState` (es reinicien en crear un personatge nou) i cada sistema les consulta des
## d'allà: `player.gd`, `enemy.gd`, `npc_hostility.gd`...

signal closed

const DialogueDebugScreenScript := preload("res://scripts/dialogue_debug_screen.gd")

const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
const TEXT_SOFT := Color(0.9, 0.85, 0.75)

const PANEL_SIZE := Vector2(1100, 800)
const PLAYER_COLUMN_WIDTH := 500

## Pestanyes, en l'ordre del menú.
const TABS: Array[String] = ["ESDEVENIMENTS", "JUGADOR", "LLOCS I TEMPS", "OBJECTES"]
const XP_SMALL := 100
const XP_BIG := 1000
const VAINES_SMALL := 100
const VAINES_BIG := 1000
const VAINES_HUGE := 10000

var _invincible: CheckButton
var _super_speed: CheckButton
var _invisible: CheckButton
var _noclip: CheckButton
var _speech_checks: CheckButton
var _free_build: CheckButton
var _travel: CheatTravel
var _items: CheatItems
var _clock: CheatClock
var _events: CheatEvents
var _status: Label
## Quines trampes hi ha enceses, a la capçalera: es veu des de qualsevol pestanya.
var _active: Label
var _tabs: Array[Button] = []
var _pages: Array[Control] = []
## Última pestanya oberta: en tornar a prémer F1 (i en canviar d'escena) hi torna.
static var _last_tab := 0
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
	_refresh_active()


## Tota acció acaba dient alguna cosa, i és aquí on es torna a mirar què queda encès.
func _set_status(text: String) -> void:
	if _status != null:
		_status.text = text
	_refresh_active()


func _refresh_active() -> void:
	if _active == null:
		return
	var names := {"invencible": GameState.cheat_invincible, "super velocitat": GameState.cheat_super_speed,
		"invisible": GameState.cheat_invisible, "no clip": GameState.cheat_noclip,
		"speech checks": GameState.cheat_pass_speech_checks, "construcció gratuïta": GameState.cheat_free_build,
		"viatge lliure": GameState.cheat_free_travel, "esdeveniment (no es desa)": GameState.cheat_event != &""}
	var on := names.keys().filter(func(cheat: String) -> bool: return names[cheat])
	_active.text = "" if on.is_empty() else "Actiu: " + ", ".join(on)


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
	header.add_theme_constant_override("separation", 18)
	_active = MenuStyle.label("", 14, TEXT_SOFT)
	header.add_child(_active)
	header.add_child(MenuStyle.label("[F1] tancar", 13, GOLD_DIM))

	root.add_child(_build_tabs())
	root.add_child(MenuStyle.separator())
	root.add_child(_build_pages())
	_show_tab(_last_tab)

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


## Cada pestanya és una pàgina; els diàlegs no en tenen perquè el visor ja omple tota la pantalla.
func _build_tabs() -> Control:
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	for i in TABS.size():
		var tab := Button.new()
		tab.text = TABS[i]
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.pressed.connect(_show_tab.bind(i))
		bar.add_child(tab)
		_tabs.append(tab)
	var dialogues := _add_action(bar, "DIÀLEGS (DEBUG)", _on_open_dialogue_debug)
	dialogues.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dialogues.tooltip_text = "Veure tots els nodes dels diàlegs d'un NPC"
	return bar


func _build_pages() -> Control:
	var holder := MarginContainer.new()
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_events = CheatEvents.new()
	_events.said.connect(_set_status)
	_events.leaving.connect(_close)
	_items = CheatItems.new()
	_items.said.connect(_set_status)
	_pages = [_events, _build_player_page(), _build_places_page(), _items]
	for page in _pages:
		holder.add_child(page)
	return holder


func _show_tab(index: int) -> void:
	_last_tab = index
	for i in _pages.size():
		_pages[i].visible = i == index
		MenuStyle.style_choice_button(_tabs[i], 16, i == index)


func _build_player_page() -> Control:
	var page := HBoxContainer.new()
	page.add_theme_constant_override("separation", 18)

	var state := _column(page)
	state.add_child(MenuStyle.label("ESTAT DEL JUGADOR", 17, GOLD))
	_invincible = _add_check(state, "Invencible (cap mal)", _on_toggle_invincible)
	_super_speed = _add_check(state, "Super velocitat (24 m/s)", _on_toggle_super_speed)
	_invisible = _add_check(state, "Invisible per a enemics i NPCs", _on_toggle_invisible)
	_noclip = _add_check(state, "No clip (volar i travessar parets)", _on_toggle_noclip)
	_speech_checks = _add_check(state, "Superar tots els speech checks", _on_toggle_speech_checks)
	_free_build = _add_check(state, "Construcció gratuïta", _on_toggle_free_build)
	state.add_child(MenuStyle.spacer(8))
	_add_action(state, "DESACTIVAR TOTES LES TRAMPES", _on_reset_cheats)

	page.add_child(MenuStyle.vseparator())
	var progress := _column(page)
	progress.add_child(MenuStyle.label("PROGRÉS", 17, GOLD))
	_add_action(progress, "CURAR AL MÀXIM", _on_full_heal)
	_add_action(progress, "AGAFAR TOT EL BOTÍ DE LA ZONA", _on_take_zone_loot)
	_add_amounts(progress, "XP", [XP_SMALL, XP_BIG], _on_gain_xp)
	_add_amounts(progress, "VAINES", [VAINES_SMALL, VAINES_BIG, VAINES_HUGE], _on_gain_vaines)
	return page


func _build_places_page() -> Control:
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 12)
	_travel = CheatTravel.new()
	_travel.said.connect(_set_status)
	_travel.leaving.connect(_close)
	page.add_child(_travel)
	page.add_child(MenuStyle.separator())
	_clock = CheatClock.new()
	_clock.said.connect(_set_status)
	page.add_child(_clock)
	return page


func _column(parent: Control) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(PLAYER_COLUMN_WIDTH, 0)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 8)
	parent.add_child(col)
	return col


## Una fila de botons «+quantitat unitat».
func _add_amounts(parent: Control, unit: String, amounts: Array, callback: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	parent.add_child(row)
	for amount: int in amounts:
		var button := _add_action(row, "+%d %s" % [amount, unit], callback.bind(amount))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL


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
