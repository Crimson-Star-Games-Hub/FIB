extends Control
## Visor de diàlegs en mode debug (art decó negre i daurat).
##
## S'obre des del menú de trampes (F1) i permet triar un NPC per llegir tots els
## seus nodes seguits, en l'ordre en què apareixen al fitxer JSON. És només una
## eina de consulta: llegeix `res://dialogues/*.json` directament i no passa
## pel `DialogueManager`, no avalua condicions, no executa efectes ni modifica
## cap flag ni cap estat de la partida.

signal closed

const DIALOGUE_DIR := "res://dialogues/"
const PANEL_SIZE := Vector2(1180, 720)
const LIST_WIDTH := 330.0
const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
const TEXT_SOFT := Color(0.9, 0.85, 0.75)
const NARRATION_TEXT := Color(0.78, 0.77, 0.72)
const NARRATION_LABEL := "NARRACIÓ"
const NARRATOR_SPEAKER := "narrador"

var _entries: Array = []
var _catalog_loaded := false
var _selected_npc_id := ""
var _dialogue: Dictionary = {}
var _node_ids: Array = []
var _node_index := 0

var _search: LineEdit
var _state_filter: OptionButton
var _review_filter := "all"
var _npc_count: Label
var _npc_list: VBoxContainer
var _npc_buttons: Array = []
var _placeholder: Label
var _viewer: VBoxContainer
var _header_name: Label
var _header_meta: Label
var _nav_label: Label
var _prev_button: Button
var _next_button: Button
var _details_check: CheckButton
var _scroll: ScrollContainer
var _content: RichTextLabel


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build_ui()
	_show_empty_viewer()


## Obre el visor i carrega el catàleg de diàlegs la primera vegada.
func open() -> void:
	if not _catalog_loaded:
		_load_catalog()
	visible = true
	_rebuild_npc_list()
	if _selected_npc_id != "" and not _dialogue.is_empty():
		_select_viewer_visible(true)
		_render_node()
	else:
		_show_empty_viewer()


## Tanca el visor i torna al menú de trampes.
func close_debug() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


## Retorna cert si la tecla ha estat gestionada pel visor.
func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if _handle_key_event(event as InputEventKey):
			get_viewport().set_input_as_handled()


func _handle_key_event(event: InputEventKey) -> bool:
	var key := event.keycode
	if key == KEY_ESCAPE:
		close_debug()
		return true
	if key == KEY_F1:
		return false
	# Mentre s'escriu al cercador, les fletxes mouen el cursor del text.
	var focus := get_viewport().gui_get_focus_owner()
	if focus is LineEdit:
		return false
	if _dialogue.is_empty() or _node_ids.is_empty():
		return false
	if key == KEY_LEFT or key == KEY_PAGEUP:
		step_node(-1)
		return true
	if key == KEY_RIGHT or key == KEY_PAGEDOWN:
		step_node(1)
		return true
	return false


# --- Catàleg d'NPCs ------------------------------------------------------------

## Carrega el llistat de fitxers de diàleg estàndard (amb `nodes` i sense
## `conversations` ni `cast`, que són les converses ambientals i l'acte públic).
func _load_catalog() -> void:
	_entries.clear()
	var dir := DirAccess.open(DIALOGUE_DIR)
	if dir != null:
		dir.list_dir_begin()
		var fname := dir.get_next()
		while fname != "":
			if not dir.current_is_dir() and fname.ends_with(".json"):
				var path := DIALOGUE_DIR + fname
				var dlg := _read_dialogue_file(path)
				if _is_viewable_dialogue(dlg):
					var id := fname.get_basename()
					var display := String(dlg.get("display_name", id))
					var rev: Dictionary = dlg.get("_review", {}) if dlg.get("_review") is Dictionary else {}
					_entries.append({
						"id": id,
						"display_name": display,
						"path": path,
						"node_count": (dlg.get("nodes", {}) as Dictionary).size(),
						"review_state": String(rev.get("state", "pending")),
						"review_zone": String(rev.get("zone", "")),
						"review_by": String(rev.get("by", "")),
						"review_date": String(rev.get("date", "")),
						"sort_key": MenuStyle.search_key(display) + " " + MenuStyle.search_key(id),
					})
			fname = dir.get_next()
		dir.list_dir_end()
	# Els noms repetits (p. ex. els sis «Propietari» de les cases) porten l'id
	# al costat perquè es puguin distingir a la llista.
	var name_counts := {}
	for raw in _entries:
		var entry: Dictionary = raw as Dictionary
		var key := MenuStyle.search_key(String(entry["display_name"]))
		name_counts[key] = int(name_counts.get(key, 0)) + 1
	for raw in _entries:
		var entry: Dictionary = raw as Dictionary
		var key := MenuStyle.search_key(String(entry["display_name"]))
		entry["label"] = String(entry["display_name"])
		if int(name_counts.get(key, 0)) > 1:
			entry["label"] = "%s · %s" % [String(entry["display_name"]), String(entry["id"])]
	_entries.sort_custom(func(a, b) -> bool:
		var ka := String((a as Dictionary).get("sort_key", ""))
		var kb := String((b as Dictionary).get("sort_key", ""))
		if ka == kb:
			return String((a as Dictionary).get("id", "")) < String((b as Dictionary).get("id", ""))
		return ka < kb
	)
	_catalog_loaded = true


func _is_viewable_dialogue(dlg: Dictionary) -> bool:
	if dlg.is_empty():
		return false
	if dlg.has("conversations") or dlg.has("cast"):
		return false
	var nodes: Variant = dlg.get("nodes", null)
	return nodes is Dictionary and not (nodes as Dictionary).is_empty()


func _read_dialogue_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var text := f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		return {}
	return parsed as Dictionary


func _find_entry(npc_id: String) -> Dictionary:
	for raw in _entries:
		var entry: Dictionary = raw as Dictionary
		if String(entry.get("id", "")) == npc_id:
			return entry
	return {}


## Retorna els ids dels nodes del diàleg en l'ordre del fitxer JSON.
func _ordered_node_ids(dlg: Dictionary) -> Array:
	var out: Array = []
	var nodes: Variant = dlg.get("nodes", {})
	if nodes is Dictionary:
		for key in (nodes as Dictionary).keys():
			out.append(String(key))
	return out


# --- Selecció i navegació ------------------------------------------------------

## Selecciona un NPC pel seu id de fitxer i mostra el primer node.
func select_npc(npc_id: String) -> bool:
	if not _catalog_loaded:
		_load_catalog()
	var entry := _find_entry(npc_id)
	if entry.is_empty():
		return false
	var dlg := _read_dialogue_file(String(entry.get("path", "")))
	if not _is_viewable_dialogue(dlg):
		return false
	var ids := _ordered_node_ids(dlg)
	if ids.is_empty():
		return false
	_selected_npc_id = npc_id
	_dialogue = dlg
	_node_ids = ids
	_node_index = 0
	if _search != null and _search.has_focus():
		_search.release_focus()
	if _npc_list != null:
		_refresh_selected_buttons()
	_select_viewer_visible(true)
	_render_node()
	return true


## Va al node anterior (-1) o següent (+1). Retorna cert si s'ha mogut.
func step_node(direction: int) -> bool:
	if _dialogue.is_empty() or _node_ids.is_empty():
		return false
	var target := clampi(_node_index + direction, 0, _node_ids.size() - 1)
	if target == _node_index:
		return false
	_node_index = target
	_render_node()
	return true


func current_node_id() -> String:
	if _node_ids.is_empty() or _node_index < 0 or _node_index >= _node_ids.size():
		return ""
	return String(_node_ids[_node_index])


func current_view_text() -> String:
	return _content.text if _content != null else ""


func _select_viewer_visible(viewer_visible: bool) -> void:
	if _viewer != null:
		_viewer.visible = viewer_visible
	if _placeholder != null:
		_placeholder.visible = not viewer_visible


func _show_empty_viewer() -> void:
	_select_viewer_visible(false)


func _refresh_selected_buttons() -> void:
	for raw in _npc_buttons:
		var btn: Button = raw as Button
		MenuStyle.style_choice_button(btn, 15, String(btn.get_meta("npc_id", "")) == _selected_npc_id)


func _on_npc_selected(npc_id: String) -> void:
	select_npc(npc_id)


func _on_prev_pressed() -> void:
	step_node(-1)


func _on_next_pressed() -> void:
	step_node(1)


func _on_search_changed(_text: String) -> void:
	_rebuild_npc_list()


func _on_search_submitted(_text: String) -> void:
	if _npc_buttons.is_empty():
		return
	var first: Button = _npc_buttons[0] as Button
	select_npc(String(first.get_meta("npc_id", "")))


func _on_details_toggled(_enabled: bool) -> void:
	if not _dialogue.is_empty():
		_render_node()


func _details_enabled() -> bool:
	return _details_check == null or _details_check.button_pressed


# --- Pintat del node -----------------------------------------------------------

func _render_node() -> void:
	if _dialogue.is_empty() or _node_ids.is_empty():
		_show_empty_viewer()
		return
	_node_index = clampi(_node_index, 0, _node_ids.size() - 1)
	var node_id := String(_node_ids[_node_index])
	var nodes: Dictionary = _dialogue.get("nodes", {})
	var node: Dictionary = nodes.get(node_id, {})
	if _header_name != null:
		_header_name.text = _npc_display_name().to_upper()
	if _header_meta != null:
		var start_node := String(_dialogue.get("start_node", ""))
		var cond_count := 0
		var raw_cond: Variant = _dialogue.get("condition_start", [])
		if raw_cond is Array:
			cond_count = (raw_cond as Array).size()
		var extra := (" · %d entrades condicionals" % cond_count) if cond_count > 0 else ""
		var rev: Dictionary = _dialogue.get("_review", {}) if _dialogue.get("_review") is Dictionary else {}
		var rev_state := String(rev.get("state", "pending"))
		var rev_extra := " · revisió: %s" % rev_state
		if String(rev.get("zone", "")) != "":
			rev_extra += " (%s)" % String(rev.get("zone", ""))
		if String(rev.get("by", "")) != "":
			rev_extra += " — %s %s" % [String(rev.get("by", "")), String(rev.get("date", ""))]
		_header_meta.text = "%s · %d nodes · inici: %s%s%s" % [
			_selected_npc_id, _node_ids.size(), start_node, extra, rev_extra,
		]
	if _nav_label != null:
		_nav_label.text = "%d / %d" % [_node_index + 1, _node_ids.size()]
	if _prev_button != null:
		_prev_button.disabled = _node_index <= 0
	if _next_button != null:
		_next_button.disabled = _node_index >= _node_ids.size() - 1
	if _content != null:
		_content.text = _build_node_bbcode(node_id, node)
	if _scroll != null:
		_scroll.scroll_vertical = 0


func _build_node_bbcode(node_id: String, node: Dictionary) -> String:
	var gold := _hex(GOLD)
	var gold_dim := _hex(GOLD_DIM)
	var soft := _hex(TEXT_SOFT)
	var parts := PackedStringArray()
	var tags := PackedStringArray()
	if node_id == String(_dialogue.get("start_node", "")):
		tags.append("INICI")
	if _has_condition_start_entry(node_id):
		tags.append("ENTRADA CONDICIONAL")
	if bool(node.get("no_drone_topic", false)):
		tags.append("SENSE TEMA DRON")
	var tag_text := ""
	if not tags.is_empty():
		tag_text = "   [color=%s]%s[/color]" % [gold, _esc(" · ".join(tags))]
	parts.append("[font_size=13][color=%s]NODE %d / %d · %s[/color][/font_size]%s" % [
		gold_dim, _node_index + 1, _node_ids.size(), _esc(node_id), tag_text,
	])
	if _details_enabled():
		for entry in _condition_start_entries(node_id):
			var cond_text := _describe_condition((entry as Dictionary).get("condition", null))
			if cond_text != "":
				parts.append("[font_size=13][color=%s]ENTRADA CONDICIONAL SI: %s[/color][/font_size]" % [
					gold_dim, _esc(cond_text),
				])
	var variants: Variant = node.get("text_variants", [])
	var has_variants: bool = variants is Array and not (variants as Array).is_empty()
	if has_variants:
		parts.append("[font_size=13][color=%s]TEXT BASE[/color][/font_size]" % gold_dim)
		parts.append(_text_block(node, String(node.get("text", ""))))
		for raw in (variants as Array):
			if not (raw is Dictionary):
				continue
			var variant: Dictionary = raw as Dictionary
			var cond_text := _describe_condition(variant.get("condition", null))
			var label := "VARIANT" + ((" SI: " + cond_text) if cond_text != "" else "")
			parts.append("[font_size=13][color=%s]%s[/color][/font_size]" % [gold_dim, _esc(label)])
			parts.append(_text_block(node, String(variant.get("text", ""))))
	else:
		parts.append(_text_block(node, String(node.get("text", ""))))

	var node_action := String(node.get("action", ""))
	if node_action != "":
		parts.append("[color=%s]ACCIÓ: %s[/color]" % [gold, _esc(_describe_action(node_action, node))])
	if _details_enabled():
		var node_effects := _describe_effects(node.get("effects", []))
		if node_effects != "":
			parts.append("[font_size=13][color=%s]EFECTES DEL NODE: %s[/color][/font_size]" % [
				gold_dim, _esc(node_effects),
			])

	var raw_choices: Variant = node.get("choices", [])
	var choices: Array = (raw_choices as Array) if raw_choices is Array else []
	if choices.is_empty():
		parts.append("[font_size=14][color=%s]→ FI DEL DIÀLEG[/color][/font_size]" % gold_dim)
	else:
		parts.append("[font_size=13][color=%s]RESPOSTES[/color][/font_size]" % gold_dim)
		for i in range(choices.size()):
			if choices[i] is Dictionary:
				parts.append(_choice_bbcode(i + 1, choices[i] as Dictionary, gold, gold_dim, soft))
	return "\n\n".join(parts)


func _text_block(node: Dictionary, text: String) -> String:
	var paragraphs := _split_paragraphs(text)
	if paragraphs.is_empty():
		return "[color=%s](sense text)[/color]" % _hex(GOLD_DIM)
	var default_speaker := String(node.get("speaker", _npc_display_name()))
	var overrides: Array = []
	var raw_overrides: Variant = node.get("paragraph_speakers", [])
	if raw_overrides is Array:
		overrides = raw_overrides as Array
	var gold := _hex(GOLD)
	var gold_dim := _hex(GOLD_DIM)
	var soft := _hex(TEXT_SOFT)
	var narration := _hex(NARRATION_TEXT)
	var blocks := PackedStringArray()
	for i in range(paragraphs.size()):
		var speaker := default_speaker
		if i < overrides.size() and overrides[i] != null:
			var override := String(overrides[i]).strip_edges()
			if override != "":
				speaker = override
		var paragraph := _esc(String(paragraphs[i]))
		if speaker == NARRATOR_SPEAKER:
			blocks.append("[color=%s]%s[/color]\n[color=%s]%s[/color]" % [
				gold_dim, NARRATION_LABEL, narration, paragraph,
			])
		else:
			blocks.append("[color=%s]%s[/color]\n[color=%s]%s[/color]" % [
				gold, _esc(speaker.to_upper()), soft, paragraph,
			])
	return "\n\n".join(blocks)


func _split_paragraphs(text: String) -> Array:
	var result: Array = []
	for raw in text.split("\n\n"):
		var trimmed := String(raw).strip_edges()
		if trimmed != "":
			result.append(trimmed)
	if result.is_empty() and text.strip_edges() != "":
		result.append(text.strip_edges())
	return result


func _choice_bbcode(number: int, choice: Dictionary, gold: String, gold_dim: String, soft: String) -> String:
	var label := String(choice.get("label", "…"))
	var line := "[color=%s]%d.[/color]  [color=%s]%s[/color]" % [gold, number, soft, _esc(label)]
	var check: Variant = choice.get("check", choice.get("skill_check", choice.get("skill", choice.get("test", null))))
	if check != null:
		var check_desc := _describe_condition(check)
		if check_desc == "":
			check_desc = JSON.stringify(check)
		line += "   [color=%s][CHECK: %s][/color]" % [gold, _esc(check_desc)]
		var next_ok: Variant = choice.get("next_success", choice.get("success_next", choice.get("next", null)))
		var next_ko: Variant = choice.get("next_fail", choice.get("next_failure", choice.get("fail_next", choice.get("next", null))))
		line += "\n     [color=%s]→ èxit: %s  ·  fracàs: %s[/color]" % [
			gold_dim, _esc(_dest_label(next_ok)), _esc(_dest_label(next_ko)),
		]
	else:
		var action := String(choice.get("action", ""))
		if action != "":
			line += "\n     [color=%s]→ %s[/color]" % [gold_dim, _esc(_describe_action(action, choice))]
		else:
			line += "\n     [color=%s]→ %s[/color]" % [gold_dim, _esc(_dest_label(choice.get("next", null)))]
	if not _details_enabled():
		return line
	var condition: Variant = choice.get("condition", null)
	if condition != null:
		line += "\n     [font_size=13][color=%s]SI: %s[/color][/font_size]" % [
			gold_dim, _esc(_describe_condition(condition)),
		]
	var effects := _describe_effects(choice.get("effects", choice.get("success_effects", choice.get("pass_effects", []))))
	if effects != "":
		line += "\n     [font_size=13][color=%s]EFECTES: %s[/color][/font_size]" % [gold_dim, _esc(effects)]
	var fail_effects := _describe_effects(choice.get("fail_effects", choice.get("failure_effects", choice.get("failEffects", []))))
	if fail_effects != "":
		line += "\n     [font_size=13][color=%s]EFECTES DE FRACÀS: %s[/color][/font_size]" % [
			gold_dim, _esc(fail_effects),
		]
	var raw_rules: Variant = choice.get("next_if", [])
	if raw_rules is Array and not (raw_rules as Array).is_empty():
		for raw_rule in (raw_rules as Array):
			if not (raw_rule is Dictionary):
				continue
			var rule: Dictionary = raw_rule as Dictionary
			line += "\n     [font_size=13][color=%s]SI %s → %s[/color][/font_size]" % [
				gold_dim,
				_esc(_describe_condition(rule.get("condition", null))),
				_esc(_dest_label(rule.get("next", null))),
			]
	return line


# --- Resums de condicions, efectes i accions per a la vista de debug -----------

func _describe_condition(cond: Variant) -> String:
	if cond == null:
		return ""
	if not (cond is Dictionary):
		return str(cond)
	var c: Dictionary = cond as Dictionary
	for key in ["any", "or"]:
		if c.has(key) and c[key] is Array:
			var subs := PackedStringArray()
			for sub in (c[key] as Array):
				subs.append(_describe_condition(sub))
			return "(" + " O ".join(subs) + ")"
	for key in ["all", "and"]:
		if c.has(key) and c[key] is Array:
			var subs := PackedStringArray()
			for sub in (c[key] as Array):
				subs.append(_describe_condition(sub))
			return "(" + " I ".join(subs) + ")"
	var parts := PackedStringArray()
	if c.has("attr"):
		var attr := StringName(String(c["attr"]))
		parts.append("%s ≥ %d" % [Attribute.display_name(attr), int(c.get("min", 0))])
	if c.has("item"):
		parts.append("%s ≥ %d" % [String(c["item"]), int(c.get("min", 1))])
	if c.has("vaines"):
		parts.append("Vaines ≥ %d" % int(c["vaines"]))
	if c.has("flag"):
		parts.append("flag %s = %s" % [String(c["flag"]), _format_value(c.get("value", true))])
	if c.has("night"):
		parts.append("nit" if bool(c["night"]) else "dia")
	if parts.is_empty():
		return JSON.stringify(c)
	return " · ".join(parts)


func _describe_effects(effects: Variant) -> String:
	if not (effects is Array):
		return ""
	var parts := PackedStringArray()
	for raw in (effects as Array):
		if not (raw is Dictionary):
			continue
		var e: Dictionary = raw as Dictionary
		if e.has("xp"):
			parts.append("%+d XP%s" % [int(e["xp"]), " (un sol cop)" if e.has("once") else ""])
		if e.has("vaines"):
			parts.append("%+d Vaines" % int(e["vaines"]))
		if e.has("spend_vaines"):
			parts.append("-%d Vaines" % int(e["spend_vaines"]))
		if e.has("heal"):
			parts.append("+%d PV" % roundi(float(e["heal"])))
		if e.has("item"):
			parts.append("objecte %s ×%d" % [String(e["item"]), int(e.get("count", 1))])
		if e.has("flag"):
			parts.append("flag %s = %s" % [String(e["flag"]), _format_value(e.get("value", true))])
		if e.has("start_quest"):
			parts.append("inicia missió %s" % String(e["start_quest"]))
		if e.has("complete_quest"):
			parts.append("completa missió %s" % String(e["complete_quest"]))
		if e.has("claim_quest_reward"):
			parts.append("cobra recompensa %s" % String(e["claim_quest_reward"]))
		if e.has("epilogue"):
			parts.append("epíleg %s" % String(e["epilogue"]))
		if e.has("set_time"):
			parts.append("hora = %s" % _format_value(e["set_time"]))
		if e.has("unequip_weapon"):
			parts.append("desequipa arma")
		if e.has("faction_relation"):
			var rel: Variant = e["faction_relation"]
			if rel is Dictionary:
				var reld: Dictionary = rel as Dictionary
				parts.append("relació %s %+d" % [String(reld.get("faction", "")), int(reld.get("delta", 0))])
	return " · ".join(parts)


func _describe_action(action: String, data: Dictionary) -> String:
	match action:
		"end":
			return "TANCAR EL DIÀLEG"
		"open_shop":
			var vendor := String(data.get("vendor", data.get("shop", "")))
			return "OBRIR BOTIGA" + ((" (%s)" % vendor) if vendor != "" else "")
		"combat":
			return "COMBAT"
		"leave_house":
			return "SORTIR DE LA CASA"
		"epilogue":
			var epilogue_id := String(data.get("epilogue", ""))
			return "EPÍLEG" + ((" (%s)" % epilogue_id) if epilogue_id != "" else "")
		_:
			return action


func _dest_label(next: Variant) -> String:
	if next == null or String(next).is_empty():
		return "fi del diàleg"
	return String(next)


func _condition_start_entries(node_id: String) -> Array:
	var out: Array = []
	var raw: Variant = _dialogue.get("condition_start", [])
	if raw is Array:
		for entry in (raw as Array):
			if entry is Dictionary and String((entry as Dictionary).get("node", "")) == node_id:
				out.append(entry)
	return out


func _has_condition_start_entry(node_id: String) -> bool:
	return not _condition_start_entries(node_id).is_empty()


func _npc_display_name() -> String:
	var entry := _find_entry(_selected_npc_id)
	if not entry.is_empty():
		return String(entry.get("display_name", _selected_npc_id))
	return String(_dialogue.get("display_name", _selected_npc_id))


func _format_value(value: Variant) -> String:
	if value is bool:
		return "sí" if bool(value) else "no"
	if value == null:
		return "null"
	return String(value)


func _hex(color: Color) -> String:
	return "#" + color.to_html(false)


func _esc(text: String) -> String:
	return text.replace("[", "[lb]")


# --- Interfície ----------------------------------------------------------------

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.0, 0.0, 0.0, 0.82)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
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
	var title := MenuStyle.label("DIÀLEGS · MODE DEBUG", 26, GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	header.add_child(MenuStyle.label("[←/→] node  ·  [Esc] tornar a les trampes  ·  [F1] tancar", 13, GOLD_DIM))

	root.add_child(MenuStyle.separator())

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 16)
	root.add_child(body)
	body.add_child(_build_npc_column())
	body.add_child(MenuStyle.vseparator())
	body.add_child(_build_viewer_column())

	root.add_child(MenuStyle.separator())
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	root.add_child(footer)
	var hint := MenuStyle.label(
		"Mode debug: llegeix els JSON directament, sense condicions, efectes ni flags de la partida.",
		13, GOLD_DIM)
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(hint)
	var back := Button.new()
	back.text = "TORNAR A LES TRAMPES"
	MenuStyle.style_button(back, 15)
	back.pressed.connect(close_debug)
	footer.add_child(back)


func _build_npc_column() -> VBoxContainer:
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(LIST_WIDTH, 0)
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 8)

	var head := HBoxContainer.new()
	var title := MenuStyle.label("NPCs", 18, GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	_npc_count = MenuStyle.label("", 13, GOLD_DIM)
	head.add_child(_npc_count)
	col.add_child(head)

	_search = LineEdit.new()
	_search.placeholder_text = "Cercar NPC (nom o id)…"
	_search.clear_button_enabled = true
	_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search.custom_minimum_size = Vector2(0, 36)
	_search.add_theme_font_size_override("font_size", 15)
	_search.add_theme_color_override("font_color", TEXT_SOFT)
	_search.add_theme_color_override("font_placeholder_color", GOLD_DIM)
	_search.add_theme_color_override("caret_color", GOLD)
	_search.text_changed.connect(_on_search_changed)
	_search.text_submitted.connect(_on_search_submitted)
	col.add_child(_search)

	_state_filter = OptionButton.new()
	_state_filter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_state_filter.custom_minimum_size = Vector2(0, 34)
	for label in ["Tots els estats", "Pendents", "En revisió", "Revisats", "Tancats"]:
		_state_filter.add_item(label)
	_state_filter.tooltip_text = "Filtra per l'estat de revisió del camp `_review` del JSON"
	_state_filter.item_selected.connect(_on_state_filter_selected)
	col.add_child(_state_filter)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	_npc_list = VBoxContainer.new()
	_npc_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_npc_list.add_theme_constant_override("separation", 4)
	scroll.add_child(_npc_list)
	return col


func _build_viewer_column() -> VBoxContainer:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 8)

	_placeholder = MenuStyle.label(
		"Tria un NPC de la llista per veure tots els seus nodes\nen l'ordre en què apareixen al fitxer de diàleg.",
		17, GOLD_DIM)
	_placeholder.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_placeholder.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_placeholder.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_placeholder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_placeholder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(_placeholder)

	_viewer = VBoxContainer.new()
	_viewer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_viewer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_viewer.add_theme_constant_override("separation", 8)
	col.add_child(_viewer)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	_header_name = MenuStyle.label("", 22, GOLD)
	_header_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_header_name)
	_header_meta = MenuStyle.label("", 13, GOLD_DIM)
	_header_meta.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(_header_meta)
	_viewer.add_child(head)

	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 8)
	_prev_button = Button.new()
	_prev_button.text = "◀ ANTERIOR"
	MenuStyle.style_button(_prev_button, 14)
	_prev_button.pressed.connect(_on_prev_pressed)
	nav.add_child(_prev_button)
	_nav_label = MenuStyle.label("", 15, GOLD)
	_nav_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_nav_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nav.add_child(_nav_label)
	_next_button = Button.new()
	_next_button.text = "SEGÜENT ▶"
	MenuStyle.style_button(_next_button, 14)
	_next_button.pressed.connect(_on_next_pressed)
	nav.add_child(_next_button)
	_details_check = CheckButton.new()
	_details_check.text = "Detalls del guió"
	_details_check.button_pressed = true
	_details_check.add_theme_font_size_override("font_size", 14)
	_details_check.add_theme_color_override("font_color", GOLD_DIM)
	_details_check.add_theme_color_override("font_hover_color", GOLD)
	_details_check.toggled.connect(_on_details_toggled)
	nav.add_child(_details_check)
	_viewer.add_child(nav)

	_viewer.add_child(MenuStyle.separator())

	_scroll = ScrollContainer.new()
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_viewer.add_child(_scroll)
	_content = RichTextLabel.new()
	_content.bbcode_enabled = true
	_content.fit_content = true
	_content.scroll_active = false
	_content.selection_enabled = true
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_font_size_override("normal_font_size", 18)
	_content.add_theme_color_override("default_color", TEXT_SOFT)
	_scroll.add_child(_content)
	return col


func _rebuild_npc_list() -> void:
	if _npc_list == null:
		return
	for child in _npc_list.get_children():
		_npc_list.remove_child(child)
		child.queue_free()
	_npc_buttons.clear()
	var query := ""
	if _search != null:
		query = MenuStyle.search_key(_search.text).strip_edges()
	var count := 0
	for raw in _entries:
		var entry: Dictionary = raw as Dictionary
		if query != "" and not String(entry.get("sort_key", "")).contains(query):
			continue
		if _review_filter != "all" and String(entry.get("review_state", "pending")) != _review_filter:
			continue
		count += 1
		_npc_list.add_child(_make_npc_button(entry))
	if count == 0:
		_npc_list.add_child(MenuStyle.label("Cap NPC coincideix amb la cerca.", 14, GOLD_DIM))
	if _npc_count != null:
		_npc_count.text = ("%d / %d NPCs" % [count, _entries.size()]) \
			if query != "" or _review_filter != "all" \
			else "%d NPCs" % _entries.size()


const STATE_FILTERS := ["all", "pending", "draft", "reviewed", "locked"]


## Filtra la llista per l'estat de revisió (`_review.state` del JSON):
## "all", "pending", "draft", "reviewed" o "locked".
func set_review_filter(state: String) -> void:
	_review_filter = state if state in STATE_FILTERS else "all"
	if _state_filter != null:
		_state_filter.select(STATE_FILTERS.find(_review_filter))
	_rebuild_npc_list()


func _on_state_filter_selected(index: int) -> void:
	if index < 0 or index >= STATE_FILTERS.size():
		return
	_review_filter = STATE_FILTERS[index]
	_rebuild_npc_list()


func _make_npc_button(entry: Dictionary) -> Button:
	var id := String(entry.get("id", ""))
	var btn := Button.new()
	btn.text = String(entry.get("label", entry.get("display_name", id)))
	btn.tooltip_text = "%s · %d nodes · revisió: %s\n%s" % [
		id, int(entry.get("node_count", 0)),
		String(entry.get("review_state", "pending")), String(entry.get("path", "")),
	]
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0, 34)
	MenuStyle.style_choice_button(btn, 15, id == _selected_npc_id)
	btn.set_meta("npc_id", id)
	btn.pressed.connect(_on_npc_selected.bind(id))
	_npc_buttons.append(btn)
	return btn
